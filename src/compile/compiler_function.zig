//! Compiles a whole function, and the code that makes one.
const std = @import("std");
const ast = @import("../syntax/ast.zig");
const code_module = @import("code.zig");
const compiler_expression = @import("compiler_expression.zig");
const compiler_module = @import("compiler.zig");
const compiler_statement = @import("compiler_statement.zig");
const evaluator_module = @import("../run/evaluator.zig");
const instruction_module = @import("instruction.zig");
const limits = @import("../limits.zig");
const object = @import("../value/object.zig");
const value_module = @import("../value/value.zig");

const Code = code_module.Code;
const Compiler = compiler_module.Compiler;
const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Value = value_module.Value;

/// Compiles the code of a file, whose names are resolved.
pub fn compile_file(evaluator: *Evaluator, module: *code_module.Module, function: *const ast.Function) Error!*Code {
    var compiler: Compiler = try .init(evaluator, module, function);
    try compiler_statement.compile_statements(&compiler, function.body.statements);
    try compiler.emit(function.position, .{ .operation = .return_none });
    // Any function can read a global that the file has not set yet.
    compiler.cleared_start = 0;
    compiler.cleared_end = function.locals_len;
    return finish(&compiler);
}

fn compile_function(outer: *Compiler, function: *const ast.Function) Error!*Code {
    var compiler: Compiler = try .init(outer.evaluator, outer.module, function);
    for (function.parameters) |parameter| {
        const binding = parameter.binding orelse continue;
        compiler.mark_assigned(binding.index);
    }
    try make_cells(&compiler);
    switch (function.body) {
        .statements => |statements| {
            try compiler_statement.compile_statements(&compiler, statements);
            if (compiler.is_reachable) try compiler.emit(function.position, .{ .operation = .return_none });
        },
        .expression => |expression| {
            const register = try compiler_expression.compile(&compiler, expression);
            try compiler.emit(expression.position, .{ .operation = .@"return", .a = register });
        },
    }
    return finish(&compiler);
}

/// Each variable of the function that a nested one uses gets its cell first. Those of a comprehension get
/// theirs where it starts.
fn make_cells(compiler: *Compiler) Error!void {
    const function = compiler.function;
    for (function.parameters) |parameter| {
        const binding = parameter.binding orelse continue;
        if (binding.is_captured) try compiler.emit(binding.position, .{ .operation = .make_cell, .a = @intCast(binding.index) });
    }
    if (function.body == .statements) try make_cells_of(compiler, function.body.statements);
}

/// The cells of the variables that the statements bind. A variable that several statements bind gets one.
fn make_cells_of(compiler: *Compiler, statements: []const *ast.Statement) Error!void {
    for (statements) |statement| switch (statement.data) {
        .assign => |assign| try make_target_cells(compiler, assign.target),
        .augment => |augment| try make_target_cells(compiler, augment.target),
        .def => |function| try make_cell(compiler, function.binding.?),
        .@"for" => |loop| {
            try make_target_cells(compiler, loop.target);
            try make_cells_of(compiler, loop.body);
        },
        .@"if" => |branch| {
            try make_cells_of(compiler, branch.then);
            try make_cells_of(compiler, branch.otherwise);
        },
        else => {},
    };
}

fn make_target_cells(compiler: *Compiler, target: *const ast.Expression) Error!void {
    switch (target.data) {
        .identifier => |identifier| try make_cell(compiler, identifier.binding.?),
        .tuple, .list => |items| for (items) |item| try make_target_cells(compiler, item),
        else => {},
    }
}

fn make_cell(compiler: *Compiler, binding: *const ast.Binding) Error!void {
    // An assigned register is one that has its cell: that of a parameter, or of an earlier statement.
    if (!binding.is_captured or compiler.is_assigned(binding.index)) return;
    compiler.mark_assigned(binding.index);
    compiler.clear_at_start(binding.index);
    try compiler.emit(binding.position, .{ .operation = .make_cell, .a = @intCast(binding.index) });
}

/// Moves what the compiler made from the scratch memory to objects that last.
fn finish(compiler: *Compiler) Error!*Code {
    const heap = &compiler.evaluator.heap;
    const function = compiler.function;
    const instructions = try heap.allocate_array(instruction_module.Instruction, compiler.instructions.len);
    @memcpy(instructions, compiler.instructions.items[0..instructions.len]);
    const positions = try heap.allocate_array(u32, instructions.len);
    @memcpy(positions, compiler.positions.items[0..positions.len]);
    const constants = try heap.allocate_array(Value, compiler.constants.len);
    @memcpy(constants, compiler.constants.items[0..constants.len]);
    const children = try heap.allocate_array(*Code, compiler.children.len);
    @memcpy(children, compiler.children.items[0..children.len]);
    const captured = try heap.allocate_array(*object.String, function.captured.len);
    for (captured, function.captured.items[0..captured.len]) |*name, binding| name.* = binding.symbol.name;
    const held_loops = try heap.allocate_array(Code.HeldLoop, compiler.held_loops.len);
    @memcpy(held_loops, compiler.held_loops.items[0..held_loops.len]);

    const shape = count_parameters(function);
    const has_default = try heap.allocate_array(bool, shape.plain);
    fill_defaults(function, has_default);
    const has_cleared = compiler.cleared_end > compiler.cleared_start;
    const code: *Code = @ptrCast(try heap.allocate(@sizeOf(Code)));
    code.* = .{
        .name = if (function.symbol) |symbol| symbol.name else try compiler.evaluator.intern(if (compiler.is_file()) "<toplevel>" else "lambda"),
        .module = compiler.module,
        .instructions = instructions,
        .positions = positions,
        .constants = constants,
        .children = children,
        .parameters_len = shape.plain,
        .positional_len = shape.positional,
        .required_len = shape.required,
        .has_rest = shape.has_rest,
        .has_options = shape.has_options,
        .is_simple = shape.plain == shape.positional and !shape.has_rest and !shape.has_options,
        .cleared_start = if (has_cleared) compiler.cleared_start else 0,
        .cleared_end = if (has_cleared) compiler.cleared_end else 0,
        .registers_len = compiler.registers_len,
        .local_names = try name_locals(compiler),
        .has_default = has_default,
        .captured_names = captured,
        .held_loops = held_loops,
    };
    return code;
}

const Shape = struct { plain: u32 = 0, positional: u32 = 0, required: u32 = 0, has_rest: bool = false, has_options: bool = false };

fn count_parameters(function: *const ast.Function) Shape {
    var shape: Shape = .{};
    var is_keyword_only = false;
    for (function.parameters) |parameter| switch (parameter.kind) {
        .plain => {
            shape.plain += 1;
            if (is_keyword_only) continue;
            shape.positional += 1;
            if (parameter.default == null) shape.required += 1;
        },
        .rest => {
            is_keyword_only = true;
            shape.has_rest = parameter.symbol != null;
        },
        .options => shape.has_options = true,
    };
    return shape;
}

fn fill_defaults(function: *const ast.Function, has_default: []bool) void {
    var index: usize = 0;
    for (function.parameters) |parameter| {
        if (parameter.kind != .plain) continue;
        has_default[index] = parameter.default != null;
        index += 1;
    }
}

/// The name of each variable by register, for the failure of a read before the first write.
fn name_locals(compiler: *Compiler) Error![]const *object.String {
    const names = try compiler.evaluator.heap.allocate_array(*object.String, compiler.function.locals_len);
    for (names, compiler.function.names.items[0..names.len]) |*name, symbol| name.* = symbol.name;
    return names;
}

/// Compiles a nested function, and emits what makes its object in `target`.
pub fn compile_nested(compiler: *Compiler, function: *const ast.Function, target: u16) Error!void {
    const position = function.position;
    const mark = compiler.top;
    defer compiler.release(mark);
    var count: usize = function.captured.len;
    for (function.parameters) |parameter| count += @intFromBool(parameter.default != null);
    const first = try compiler.reserve(position, count);
    var next = first;
    for (function.parameters) |parameter| {
        const default = parameter.default orelse continue;
        try compiler_expression.compile_to(compiler, default, next);
        next += 1;
    }
    for (function.captured.items[0..function.captured.len]) |binding| {
        try load_cell_itself(compiler, position, binding, next);
        next += 1;
    }
    if (compiler.children.len == limits.constants_max) return compiler.fail(position, "too many nested functions", .{});
    const child = try compile_function(compiler, function);
    try compiler.children.push(&compiler.evaluator.heap, child);
    try compiler.emit(position, .{ .operation = .make_function, .a = target, .b = first, .c = @intCast(compiler.children.len - 1) });
}

fn load_cell_itself(compiler: *Compiler, position: u32, binding: *ast.Binding, target: u16) Error!void {
    if (binding.owner == compiler.function) {
        return compiler.emit(position, .{ .operation = .move, .a = target, .b = @intCast(binding.index) });
    }
    try compiler.emit(position, .{ .operation = .load_captured_cell, .a = target, .b = compiler_expression.captured_index(compiler, binding) });
}
