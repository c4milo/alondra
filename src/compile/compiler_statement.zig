//! Compiles the statements.
const std = @import("std");
const ast = @import("../syntax/ast.zig");
const compiler_condition = @import("compiler_condition.zig");
const compiler_expression = @import("compiler_expression.zig");
const compiler_function = @import("compiler_function.zig");
const compiler_loop = @import("compiler_loop.zig");
const compiler_module = @import("compiler.zig");
const evaluator_module = @import("../run/evaluator.zig");

const Compiler = compiler_module.Compiler;
const Error = evaluator_module.Error;
const Expression = ast.Expression;
const Jumps = compiler_module.Jumps;

pub fn compile_statements(compiler: *Compiler, statements: []const *ast.Statement) Error!void {
    for (statements) |statement| try compile_statement(compiler, statement);
}

fn compile_statement(compiler: *Compiler, statement: *const ast.Statement) Error!void {
    const position = statement.position;
    const mark = compiler.top;
    defer compiler.release(mark);
    switch (statement.data) {
        // The value of a constant statement, such as the text that describes a function, has no use.
        .expression => |expression| if (compiler_expression.constant_value(expression) == null) {
            _ = try compiler_expression.compile(compiler, expression);
        },
        .assign => |assignment| try compile_assignment(compiler, assignment),
        .augment => |augment| try compile_augment(compiler, position, augment),
        .def => |function| {
            const register = try target_register(compiler, position, function.binding.?);
            try compiler_function.compile_nested(compiler, function, register);
            try store_variable(compiler, position, function.binding.?, register);
        },
        .@"return" => |value| try compile_return(compiler, position, value),
        .@"if" => |branch| try compile_if(compiler, position, branch),
        .@"for" => |loop| try compiler_loop.compile_for(compiler, position, loop),
        .@"break" => {
            try compiler.emit_jump(position, .{ .operation = .jump }, &compiler.loop.?.breaks);
            compiler.is_reachable = false;
        },
        .@"continue" => {
            try compiler.emit_jump(position, .{ .operation = .jump }, &compiler.loop.?.continues);
            compiler.is_reachable = false;
        },
        // The globals that a file loads have their values before it runs.
        .load => |load| for (load.names) |name| compiler.mark_assigned(name.binding.?.index),
        .pass => {},
    }
}

fn compile_return(compiler: *Compiler, position: u32, value: ?*Expression) Error!void {
    const register = if (value) |expression| try compiler_expression.compile(compiler, expression) else null;
    var around = compiler.loop;
    while (around) |loop| : (around = loop.outer) {
        if (loop.held) |state| try compiler.emit(position, .{ .operation = .loop_end, .a = state });
    }
    if (register) |known| {
        try compiler.emit(position, .{ .operation = .@"return", .a = known });
    } else {
        try compiler.emit(position, .{ .operation = .return_none });
    }
    compiler.is_reachable = false;
}

fn compile_if(compiler: *Compiler, position: u32, branch: ast.If) Error!void {
    var to_otherwise: Jumps = .{};
    var to_end: Jumps = .{};
    try compiler_condition.compile_jump(compiler, branch.condition, false, &to_otherwise);
    const before = try compiler.save_flow();
    try compile_statements(compiler, branch.then);
    if (branch.otherwise.len == 0) {
        compiler.land(to_otherwise);
        return compiler.merge_flow(before);
    }
    if (compiler.is_reachable) try compiler.emit_jump(position, .{ .operation = .jump }, &to_end);
    const after_then = try compiler.save_flow();
    compiler.land(to_otherwise);
    compiler.restore_flow(before);
    try compile_statements(compiler, branch.otherwise);
    compiler.merge_flow(after_then);
    compiler.land(to_end);
}

// Assignments.

fn compile_assignment(compiler: *Compiler, assignment: ast.Assign) Error!void {
    const target = assignment.target;
    const value = assignment.value;
    if (target.data == .identifier) {
        const binding = target.data.identifier.binding.?;
        const register = try target_register(compiler, target.position, binding);
        try compiler_expression.compile_to(compiler, value, register);
        return store_variable(compiler, target.position, binding, register);
    }
    if (pair_items(target, value)) |pair| return assign_pairwise(compiler, value.position, pair);
    try assign(compiler, target, try compiler_expression.compile(compiler, value));
}

/// The register where the value of the variable is made: its own one, or a new one when it lives in a cell.
fn target_register(compiler: *Compiler, position: u32, binding: *const ast.Binding) Error!u16 {
    return if (compiler_expression.is_register(compiler, binding)) @intCast(binding.index) else compiler.reserve(position, 1);
}

fn store_variable(compiler: *Compiler, position: u32, binding: *const ast.Binding, register: u16) Error!void {
    std.debug.assert(binding.owner == compiler.function);
    const own: u16 = @intCast(binding.index);
    if (binding.is_captured) return compiler.emit(position, .{ .operation = .store_cell, .a = own, .b = register });
    try compiler_expression.emit_move(compiler, position, own, register);
    compiler.mark_assigned(own);
}

const Pair = struct { targets: []const *Expression, values: []const *Expression };

/// The parts of `a, b = c, d`, which needs no tuple.
fn pair_items(target: *const Expression, value: *const Expression) ?Pair {
    const targets = sequence_items(target) orelse return null;
    const values = sequence_items(value) orelse return null;
    return if (targets.len == values.len) .{ .targets = targets, .values = values } else null;
}

fn sequence_items(expression: *const Expression) ?[]const *Expression {
    return switch (expression.data) {
        .tuple, .list => |items| items,
        else => null,
    };
}

fn assign_pairwise(compiler: *Compiler, position: u32, pair: Pair) Error!void {
    const first = try compiler.reserve(position, pair.values.len);
    for (pair.values, first..) |value, register| try compiler_expression.compile_to(compiler, value, @intCast(register));
    for (pair.targets, first..) |target, register| try assign(compiler, target, @intCast(register));
}

/// Gives the value in `register` to the target of an assignment or of a loop.
pub fn assign(compiler: *Compiler, target: *const Expression, register: u16) Error!void {
    const position = target.position;
    const mark = compiler.top;
    defer compiler.release(mark);
    switch (target.data) {
        .identifier => |identifier| try store_variable(compiler, position, identifier.binding.?, register),
        .tuple, .list => |items| {
            const first = try compiler.reserve(position, items.len);
            try compiler.emit(position, .{ .operation = .unpack, .a = register, .b = first, .c = @intCast(items.len) });
            for (items, first..) |item, part| try assign(compiler, item, @intCast(part));
        },
        .index => |index| {
            const object = try compiler_expression.compile(compiler, index.object);
            const at = try compiler_expression.compile(compiler, index.index);
            try compiler.emit(position, .{ .operation = .store_index, .a = object, .b = at, .c = register });
        },
        .dot => |dot| {
            const object = try compiler_expression.compile(compiler, dot.object);
            const name = try compiler.constant(position, .from_object(dot.symbol.name));
            try compiler.emit(position, .{ .operation = .store_attribute, .a = object, .b = register, .c = name });
        },
        else => unreachable,
    }
}

/// `target ∘= value`. The parts of the target are read once.
fn compile_augment(compiler: *Compiler, position: u32, augment: ast.Augment) Error!void {
    const target = augment.target;
    switch (target.data) {
        .identifier => |identifier| {
            const binding = identifier.binding.?;
            const left = try compiler_expression.compile(compiler, target);
            const register = try target_register(compiler, position, binding);
            try compiler_expression.compile_operator(compiler, position, augment.operator, true, left, augment.value, register);
            try store_variable(compiler, position, binding, register);
        },
        .index => |index| {
            const object = try compiler_expression.compile(compiler, index.object);
            const at = try compiler_expression.compile(compiler, index.index);
            const result = try compiler.reserve(position, 1);
            try compiler.emit(target.position, .{ .operation = .index, .a = result, .b = object, .c = at });
            try compiler_expression.compile_operator(compiler, position, augment.operator, true, result, augment.value, result);
            try compiler.emit(position, .{ .operation = .store_index, .a = object, .b = at, .c = result });
        },
        .dot => |dot| {
            const object = try compiler_expression.compile(compiler, dot.object);
            const name = try compiler.constant(position, .from_object(dot.symbol.name));
            const result = try compiler.reserve(position, 1);
            try compiler.emit(target.position, .{ .operation = .attribute, .a = result, .b = object, .c = name });
            try compiler_expression.compile_operator(compiler, position, augment.operator, true, result, augment.value, result);
            try compiler.emit(position, .{ .operation = .store_attribute, .a = object, .b = result, .c = name });
        },
        else => unreachable,
    }
}
