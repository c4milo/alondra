//! Compiles files and runs them, with the modules that they load.
const std = @import("std");
const ast = @import("../syntax/ast.zig");
const checker = @import("../check/checker.zig");
const code_module = @import("../compile/code.zig");
const compiler_function = @import("../compile/compiler_function.zig");
const evaluator_module = @import("evaluator.zig");
const failing = @import("failing.zig");
const failure_module = @import("failure.zig");
const function_call = @import("function_call.zig");
const keys = @import("../value/keys.zig");
const limits = @import("../limits.zig");
const message = @import("message.zig");
const object = @import("../value/object.zig");
const parser = @import("../syntax/parser.zig");
const resolver = @import("../compile/resolver.zig");
const tokenizer = @import("../syntax/tokenizer.zig");
const value_module = @import("../value/value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Module = code_module.Module;
const Value = value_module.Value;

/// Runs a file, after the modules that it loads. Every file is compiled and checked before the first one runs. The
/// values of a file are frozen when it ends.
pub fn run(evaluator: *Evaluator, name: []const u8, source: []const u8) Error!*Module {
    const module = try compile_all(evaluator, name, source);
    try run_module(evaluator, module);
    return module;
}

/// Compiles and checks a file and the modules that it loads. `run_module` runs them.
pub fn compile_all(evaluator: *Evaluator, name: []const u8, source: []const u8) Error!*Module {
    // The end of a file freezes every value, so another file must not run meanwhile.
    if (evaluator.load_depth != 0 or evaluator.frame != evaluator.frames.ptr) {
        return evaluator.fail("cannot evaluate {s} while a file runs: use load", .{name});
    }
    evaluator.type_errors.clear();
    const compiled = compile(evaluator, name, source);
    if (evaluator.type_errors.count() > 0) {
        remove_refused(evaluator);
        if (!has_other_failure(evaluator, compiled)) return failing.fail_types(evaluator, .type);
    }
    return compiled;
}

/// Removes the modules with type errors, because the host can give corrected sources to the next run.
fn remove_refused(evaluator: *Evaluator) void {
    for (evaluator.modules.all(), 0..) |entry, position| {
        if (entry.key == .unbound) continue;
        const module: *const Module = @ptrFromInt(entry.value.bits());
        if (module.is_refused) evaluator.modules.remove(@intCast(position));
    }
}

/// Whether the compilation failed for a reason that the run reports in place of the type errors. A syntax error and a
/// cancelled run are such reasons. A check that ends at a limit does not hide the type errors before it.
fn has_other_failure(evaluator: *const Evaluator, compiled: Error!*Module) bool {
    _ = compiled catch return switch (evaluator.failure.kind) {
        .heap_full, .step_limit => false,
        .syntax, .type, .arguments, .evaluation, .cancelled => true,
    };
    return false;
}

pub fn run_module(evaluator: *Evaluator, module: *Module) Error!void {
    errdefer module.state = .failed;
    // The modules that it loads run first. So no value of this file exists when one of them freezes the heap.
    for (module.loads) |import| {
        if (import.module.state == .compiled) try run_module(evaluator, import.module);
        if (import.module.state == .failed) return refuse_failed(evaluator, module, import.position, import.module.name);
    }
    module.state = .running;
    run_code(evaluator, module) catch |err| return fail_in(evaluator, module.name, err);
    module.state = .done;
    evaluator.heap.freeze();
}

/// Adds the name of the file to a failure without one, such as when the heap fills while a file is compiled.
pub fn fail_in(evaluator: *Evaluator, name: []const u8, err: Error) error{Failed} {
    const failed = evaluator.explain(err);
    if (evaluator.failure.position.file.len == 0) evaluator.failure.position.file = name;
    return failed;
}

/// Calls `analyze_source` for a file that does not run, such as to lint it. The result can be on the heap. The scratch
/// memory that the call takes is free again when it returns.
pub fn analyze(evaluator: *Evaluator, name: []const u8, source: []const u8, comptime Result: type, comptime analyze_source: fn (*Evaluator, []const u8) Error!Result) error{Failed}!Result {
    const outer = evaluator.compiled;
    evaluator.compiled = .{ .name = name, .source = source };
    defer evaluator.compiled = outer;
    const mark = evaluator.heap.scratch_start;
    defer evaluator.heap.release_scratch(mark);
    return analyze_source(evaluator, source) catch |err| return fail_in(evaluator, name, err);
}

fn find_module(evaluator: *const Evaluator, name: *object.String) ?*Module {
    const position = evaluator.modules.find_text(keys.hash_string(name), name.text()) orelse return null;
    return @ptrFromInt(evaluator.modules.entries[position].value.bits());
}

/// Compiles a file, after the modules that it loads. The source must stay valid until `reset` or `deinit`.
fn compile(evaluator: *Evaluator, name: []const u8, source: []const u8) Error!*Module {
    if (evaluator.load_depth == limits.load_depth_max) {
        return fail_in(evaluator, name, refuse_depth(evaluator));
    }
    evaluator.load_depth += 1;
    defer evaluator.load_depth -= 1;
    const module = add_module(evaluator, name, source) catch |err| return fail_in(evaluator, name, err);
    // The host can give a corrected source to the next run.
    errdefer evaluator.modules.remove(evaluator.modules.find_text(keys.hash_text(name), name).?);
    const outer = evaluator.compiled;
    evaluator.compiled = .{ .name = module.name, .source = module.source };
    defer evaluator.compiled = outer;
    const mark = evaluator.heap.scratch_start;
    defer evaluator.heap.release_scratch(mark);
    compile_tree(evaluator, module) catch |err| return fail_in(evaluator, name, err);
    module.state = .compiled;
    return module;
}

fn refuse_depth(evaluator: *Evaluator) Error {
    return evaluator.fail("the modules load each other more than {d} deep", .{limits.load_depth_max});
}

fn add_module(evaluator: *Evaluator, name: []const u8, source: []const u8) Error!*Module {
    const heap = &evaluator.heap;
    const module: *Module = @ptrCast(try heap.allocate(@sizeOf(Module)));
    const text = try evaluator.intern(name);
    module.* = .{
        .name = text.text(),
        .source = source,
        .globals = undefined,
        .global_names = &.{},
        .is_exported = &.{},
        .code = undefined,
    };
    try evaluator.modules.put_string(heap, text, .from_object(module));
    return module;
}

/// The syntax tree lies in the scratch memory, and the trees of the modules that the file loads lie above it.
fn compile_tree(evaluator: *Evaluator, module: *Module) Error!void {
    const file = try parser.parse(evaluator, module.source);
    try resolver.resolve(evaluator, file);
    const loaded = try evaluator.heap.allocate_scratch(*Module, file.loads.len);
    for (loaded, file.loads) |*slot, statement| {
        slot.* = try find_or_compile(evaluator, module, statement);
        module.height = @max(module.height, slot.*.height + 1);
        module.is_refused = module.is_refused or slot.*.is_refused;
    }
    // An earlier evaluation can have compiled some of them.
    if (module.height >= limits.load_depth_max) return refuse_depth(evaluator);
    if (evaluator.options.dialect.types != .none) {
        const errors_before = evaluator.type_errors.count();
        module.global_types = try checker.check(evaluator, loaded, file);
        module.is_refused = module.is_refused or evaluator.type_errors.count() > errors_before;
    }
    module.global_names = try compiler_function.list_names(evaluator, file.function, file.function.globals_len);
    // The code of a refused file never runs. The files that load it still need its names, to find their own errors.
    if (!module.is_refused) module.code = try compiler_function.compile_file(evaluator, module, file.function);
    module.loads = try list_imports(evaluator, file, loaded);
    module.is_exported = try list_exported(evaluator, module);
}

fn list_imports(evaluator: *Evaluator, file: ast.File, loaded: []const *Module) Error![]const code_module.Import {
    var len: usize = 0;
    for (file.loads) |statement| len += statement.names.len;
    const imports = try evaluator.heap.allocate_array(code_module.Import, len);
    var next: usize = 0;
    for (file.loads, loaded) |statement, module| {
        for (statement.names) |name| {
            imports[next] = .{ .module = module, .original = name.original, .position = name.position, .index = name.binding.?.index };
            next += 1;
        }
    }
    std.debug.assert(next == imports.len);
    return imports;
}

fn list_exported(evaluator: *Evaluator, module: *const Module) Error![]const bool {
    const is_exported = try evaluator.heap.allocate_array(bool, module.global_names.len);
    for (is_exported, module.global_names) |*slot, name| slot.* = name.text()[0] != '_';
    for (module.loads) |import| is_exported[import.index] = false;
    return is_exported;
}

/// The module of a `load`, which has each name that the statement takes from it.
fn find_or_compile(evaluator: *Evaluator, importer: *const Module, statement: *const ast.Load) Error!*Module {
    const position = statement.names[0].position;
    const module = find_module(evaluator, statement.module) orelse try compile_module(evaluator, importer, position, statement.module.text());
    switch (module.state) {
        .compiled, .done => {},
        .failed => return refuse_failed(evaluator, importer, position, module.name),
        .compiling, .running => return fail_at(evaluator, importer, position, "cannot load {s}: cycle in load graph", .{module.name}),
    }
    for (statement.names) |name| {
        const index = module.find(name.original.text());
        if (index == null or !module.is_exported[index.?]) return refuse_name(evaluator, importer, name.position, name.original.text(), module);
    }
    return module;
}

fn compile_module(evaluator: *Evaluator, importer: *const Module, position: u32, name: []const u8) Error!*Module {
    const loader = evaluator.options.loader orelse
        return fail_at(evaluator, importer, position, "load not implemented by this application", .{});
    const source = loader.find(loader.context, name) orelse
        return fail_at(evaluator, importer, position, "cannot load {s}: no such module", .{name});
    return compile(evaluator, name, source);
}

fn refuse_failed(evaluator: *Evaluator, importer: *const Module, position: u32, name: []const u8) Error {
    return fail_at(evaluator, importer, position, "cannot load {s}: it failed before", .{name});
}

/// The value of a global of a module that has run. The module can end without setting it.
fn read_import(evaluator: *Evaluator, importer: *const Module, import: code_module.Import) Error!Value {
    const name = import.original.text();
    return import.module.get(name) orelse refuse_name(evaluator, importer, import.position, name, import.module);
}

fn refuse_name(evaluator: *Evaluator, importer: *const Module, position: u32, wanted: []const u8, module: *const Module) Error {
    var near: evaluator_module.Nearest = .init(wanted);
    for (module.global_names, module.is_exported) |name, is_exported| {
        if (is_exported) near.consider(name.text());
    }
    if (near.found) |found| {
        return fail_at(evaluator, importer, position, "{f}: name {s} not found in module {s} (did you mean {f}?)", .{ message.function("load"), wanted, module.name, message.suggestion(found) });
    }
    return fail_at(evaluator, importer, position, "{f}: name {s} not found in module {s}", .{ message.function("load"), wanted, module.name });
}

fn fail_at(evaluator: *Evaluator, module: *const Module, position: u32, comptime format: []const u8, arguments: anytype) Error {
    const err = evaluator.fail(format, arguments);
    evaluator.failure.position = .find(module.name, module.source, position);
    evaluator.failure.range = tokenizer.find_range(module.source, position);
    return err;
}

fn run_code(evaluator: *Evaluator, module: *Module) Error!void {
    std.debug.assert(module.state == .running);
    // A refused module has no code.
    std.debug.assert(!module.is_refused);
    const code = module.code;
    const function = (try function_call.create(evaluator, code, &.{})).cast(object.Function);
    const stack_top = evaluator.stack_top;
    // The built-in functions that the file calls move `stack_top`.
    defer evaluator.stack_top = stack_top;
    const base = stack_top + 1;
    try function_call.prepare(evaluator, function, .{ .positional = &.{} }, base);
    // The globals are the first registers while the file runs, and go to the heap at its end.
    module.globals = base;
    const globals = base[0..module.global_names.len];
    for (module.loads) |import| base[import.index] = try read_import(evaluator, module, import);
    const kept = try evaluator.heap.allocate_array(Value, globals.len);
    // This runs after a failure too, because a function of the file can outlive the failed run.
    defer {
        @memcpy(kept, globals);
        module.globals = kept.ptr;
    }
    _ = try function_call.run(evaluator, code, base);
}
