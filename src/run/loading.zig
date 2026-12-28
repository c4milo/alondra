//! Compiles files and runs them, with the modules that they load.
const std = @import("std");
const ast = @import("../syntax/ast.zig");
const code_module = @import("../compile/code.zig");
const compiler_function = @import("../compile/compiler_function.zig");
const evaluator_module = @import("evaluator.zig");
const failure_module = @import("failure.zig");
const function_call = @import("function_call.zig");
const keys = @import("../value/keys.zig");
const limits = @import("../limits.zig");
const object = @import("../value/object.zig");
const parser = @import("../syntax/parser.zig");
const resolver = @import("../compile/resolver.zig");
const value_module = @import("../value/value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Module = code_module.Module;
const Value = value_module.Value;

/// Runs a file, after the modules that it loads. Its values are frozen when it ends.
pub fn run(evaluator: *Evaluator, name: []const u8, source: []const u8) Error!*Module {
    if (evaluator.load_depth == limits.load_depth_max) return evaluator.fail("the modules load each other more than {d} deep", .{limits.load_depth_max});
    evaluator.load_depth += 1;
    defer evaluator.load_depth -= 1;
    const module = try compile(evaluator, name, source);
    try add_module(evaluator, module);
    errdefer module.state = .failed;
    // Everything runs before this file does, so no value of it exists while another module freezes.
    for (module.loads) |import| _ = try load(evaluator, module, import);
    module.state = .running;
    try run_code(evaluator, module);
    module.state = .done;
    evaluator.heap.freeze();
    return module;
}

fn add_module(evaluator: *Evaluator, module: *Module) Error!void {
    const name = try evaluator.intern(module.name);
    if (evaluator.modules.find_text(name.hash, module.name)) |position| {
        evaluator.modules.entries[position].value = @enumFromInt(@intFromPtr(module));
        return;
    }
    try evaluator.modules.append(&evaluator.heap, name.hash, .from_object(name), @enumFromInt(@intFromPtr(module)));
}

fn find_module(evaluator: *const Evaluator, name: *object.String) ?*Module {
    const position = evaluator.modules.find_text(keys.hash_string(name), name.text()) orelse return null;
    return @ptrFromInt(evaluator.modules.entries[position].value.bits());
}

/// The source of the file must live as long as the evaluator.
fn compile(evaluator: *Evaluator, name: []const u8, source: []const u8) Error!*Module {
    const heap = &evaluator.heap;
    const module: *Module = @ptrCast(try heap.allocate(@sizeOf(Module)));
    module.* = .{
        .name = (try evaluator.intern(name)).text(),
        .source = source,
        .globals = undefined,
        .global_names = &.{},
        .is_exported = &.{},
        .code = undefined,
    };
    const outer = evaluator.compiled;
    evaluator.compiled = module;
    defer evaluator.compiled = outer;
    const mark = heap.scratch_start;
    defer heap.release_scratch(mark);
    const file = try parser.parse(evaluator, source);
    try resolver.resolve(evaluator, file);
    module.code = try compiler_function.compile_file(evaluator, module, file.function);
    module.global_names = module.code.local_names[0..file.function.globals_len];
    module.loads = try list_imports(evaluator, file);
    module.is_exported = try list_exported(evaluator, module);
    return module;
}

fn list_imports(evaluator: *Evaluator, file: ast.File) Error![]const code_module.Import {
    var len: usize = 0;
    for (file.loads) |statement| len += statement.names.len;
    const imports = try evaluator.heap.allocate_array(code_module.Import, len);
    var next: usize = 0;
    for (file.loads) |statement| {
        for (statement.names) |name| {
            imports[next] = .{ .module = statement.module, .original = name.original, .position = name.position, .index = name.binding.?.index };
            next += 1;
        }
    }
    return imports;
}

fn list_exported(evaluator: *Evaluator, module: *const Module) Error![]const bool {
    const is_exported = try evaluator.heap.allocate_array(bool, module.global_names.len);
    for (is_exported, module.global_names) |*slot, name| slot.* = name.text()[0] != '_';
    for (module.loads) |import| is_exported[import.index] = false;
    return is_exported;
}

/// The value that a `load` names, from a module that has run or that runs now.
fn load(evaluator: *Evaluator, importer: *const Module, import: code_module.Import) Error!Value {
    const module = try find_or_run(evaluator, importer, import);
    const index = module.find(import.original.text());
    if (index) |known| {
        const value = module.globals[known];
        if (module.is_exported[known] and value != .unbound) return value;
    }
    return refuse_name(evaluator, importer, import, module);
}

fn find_or_run(evaluator: *Evaluator, importer: *const Module, import: code_module.Import) Error!*Module {
    const name = import.module.text();
    if (find_module(evaluator, import.module)) |module| {
        if (module.state == .done) return module;
        return fail_at(evaluator, importer, import.position, "cannot load {s}: {s}", .{ name, if (module.state == .failed) "it failed before" else "cycle in load graph" });
    }
    const loader = evaluator.options.loader orelse
        return fail_at(evaluator, importer, import.position, "load not implemented by this application", .{});
    const source = loader.find(loader.context, name) orelse
        return fail_at(evaluator, importer, import.position, "cannot load {s}: no such module", .{name});
    return run(evaluator, name, source);
}

fn refuse_name(evaluator: *Evaluator, importer: *const Module, import: code_module.Import, module: *const Module) Error {
    const wanted = import.original.text();
    var near: evaluator_module.Nearest = .init(wanted);
    for (module.global_names, module.is_exported) |name, is_exported| {
        if (is_exported) near.consider(name.text());
    }
    if (near.found) |found| {
        return fail_at(evaluator, importer, import.position, "load: name {s} not found in module {s} (did you mean {s}?)", .{ wanted, module.name, found });
    }
    return fail_at(evaluator, importer, import.position, "load: name {s} not found in module {s}", .{ wanted, module.name });
}

fn fail_at(evaluator: *Evaluator, module: *const Module, position: u32, comptime format: []const u8, arguments: anytype) Error {
    const err = evaluator.fail(format, arguments);
    evaluator.failure.position = .find(module.name, module.source, position);
    return err;
}

fn run_code(evaluator: *Evaluator, module: *Module) Error!void {
    const code = module.code;
    const function = try evaluator.heap.create(object.Function, 0, .{ .defaults_len = 0, .code = code });
    const stack_top = evaluator.stack_top;
    // The built-in functions that the file calls move it.
    defer evaluator.stack_top = stack_top;
    const base = stack_top + 1;
    if (!function_call.can_enter(evaluator, code, base)) return function_call.refuse_entry(evaluator, code);
    (base - 1)[0] = .from_object(function);
    // The globals are the first registers while the file runs, and go to the heap at its end.
    module.globals = base;
    const globals = base[0..module.global_names.len];
    for (base[code.cleared_start..code.cleared_end]) |*register| register.* = .unbound;
    for (module.loads) |import| base[import.index] = try load(evaluator, module, import);
    const kept = try evaluator.heap.allocate_array(Value, globals.len);
    // Also after a failure, because a function of the file can outlive it.
    defer {
        @memcpy(kept, globals);
        module.globals = kept.ptr;
    }
    _ = try function_call.run(evaluator, code, base);
}
