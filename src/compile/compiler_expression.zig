//! Compiles the expressions. `compile` gives the register that holds the value, and `compile_to` puts the
//! value in a given one.
//!
//! An instruction writes the register of its result last, after it has read its operands. So the result can
//! go straight to a variable that the expression reads. An expression that writes its result in several
//! steps, such as a dict, asks `own_register` for one that nothing else reads.
const std = @import("std");
const ast = @import("../syntax/ast.zig");
const compiler_call = @import("compiler_call.zig");
const compiler_condition = @import("compiler_condition.zig");
const compiler_function = @import("compiler_function.zig");
const compiler_loop = @import("compiler_loop.zig");
const compiler_module = @import("compiler.zig");
const evaluator_module = @import("../run/evaluator.zig");
const instruction_module = @import("instruction.zig");
const value_module = @import("../value/value.zig");

const Compiler = compiler_module.Compiler;
const Error = evaluator_module.Error;
const Expression = ast.Expression;
const Jumps = compiler_module.Jumps;
const Operation = instruction_module.Operation;
const Value = value_module.Value;

/// The register that holds the value: that of a variable, or else a new one.
pub fn compile(compiler: *Compiler, expression: *const Expression) Error!u16 {
    if (expression.data == .identifier) {
        const binding = expression.data.identifier.binding.?;
        if (is_register(compiler, binding)) {
            try check_assigned(compiler, expression.position, binding);
            return @intCast(binding.index);
        }
    }
    const register = try compiler.reserve(expression.position, 1);
    try compile_to(compiler, expression, register);
    return register;
}

/// Puts the value in `target`, and frees each register that it needed besides.
pub fn compile_to(compiler: *Compiler, expression: *const Expression, target: u16) Error!void {
    const position = expression.position;
    const mark = compiler.top;
    defer compiler.release(mark);
    if (constant_value(expression)) |value| return compiler.emit_constant(position, target, value);
    switch (expression.data) {
        .identifier => |identifier| try load_variable(compiler, position, identifier.binding.?, target),
        .constant => |value| try compiler.emit_constant(position, target, value),
        .list => |items| try compile_items(compiler, position, items, .make_list, target),
        .tuple => |items| try compile_tuple(compiler, position, items, target),
        .dict => |entries| try compile_dict(compiler, position, entries, target),
        .comprehension => |comprehension| try compiler_loop.compile_comprehension(compiler, position, comprehension, target),
        .conditional => |conditional| try compile_conditional(compiler, position, conditional, target),
        .unary => |unary| try compile_unary(compiler, position, unary, target),
        .binary => |binary| try compile_binary(compiler, position, binary, target),
        .logical => |logical| try compile_logical(compiler, position, logical, target),
        .call => |call| try compiler_call.compile_call(compiler, position, call, target),
        .dot => |dot| {
            const object = try compile(compiler, dot.object);
            const name = try compiler.constant(position, .from_object(dot.symbol.name));
            try compiler.emit(position, .{ .operation = .attribute, .a = target, .b = object, .c = name });
        },
        .index => |index| try compile_index(compiler, position, index, target),
        .slice => |slice| try compile_slice(compiler, position, slice, target),
        .lambda => |function| try compiler_function.compile_nested(compiler, function, target),
    }
}

/// The value of an expression that is always the same and that no code can change, or null.
pub fn constant_value(expression: *const Expression) ?Value {
    switch (expression.data) {
        .constant => |value| return value,
        .identifier => |identifier| {
            const binding = identifier.binding orelse return null;
            return if (binding.kind == .predeclared) binding.value else null;
        },
        .unary => |unary| {
            if (unary.operator != .minus or unary.operand.data != .constant) return null;
            const operand = unary.operand.data.constant;
            if (!operand.is_small() or operand.small() == Value.small_min) return null;
            return .from_small(-operand.small());
        },
        else => return null,
    }
}

// Variables.

/// Whether the variable is a register of the function that is compiled, and no cell.
pub fn is_register(compiler: *const Compiler, binding: *const ast.Binding) bool {
    return binding.owner == compiler.function and !binding.is_captured;
}

fn check_assigned(compiler: *Compiler, position: u32, binding: *const ast.Binding) Error!void {
    if (compiler.is_assigned(binding.index)) return;
    try compiler.emit(position, .{ .operation = .check_local, .a = @intCast(binding.index) });
    compiler.clear_at_start(binding.index);
    compiler.mark_assigned(binding.index);
}

fn load_variable(compiler: *Compiler, position: u32, binding: *ast.Binding, target: u16) Error!void {
    if (binding.kind == .global and binding.owner != compiler.function) {
        return compiler.emit(position, .{ .operation = .load_global, .a = target, .b = @intCast(binding.index) });
    }
    if (binding.owner != compiler.function) {
        return compiler.emit(position, .{ .operation = .load_captured, .a = target, .b = captured_index(compiler, binding) });
    }
    const register: u16 = @intCast(binding.index);
    if (binding.is_captured) return compiler.emit(position, .{ .operation = .load_cell, .a = target, .b = register });
    try check_assigned(compiler, position, binding);
    if (register != target) try compiler.emit(position, .{ .operation = .move, .a = target, .b = register });
}

/// The place of the variable among those that the function shares with the ones around it.
pub fn captured_index(compiler: *const Compiler, binding: *ast.Binding) u16 {
    const captured = compiler.function.captured;
    return @intCast(std.mem.findScalar(*ast.Binding, captured.items[0..captured.len], binding).?);
}

/// The target, or a new register when the target is a variable, which the expression could still read.
pub fn own_register(compiler: *Compiler, position: u32, target: u16) Error!u16 {
    if (target >= compiler.function.locals_len) return target;
    return compiler.reserve(position, 1);
}

pub fn emit_move(compiler: *Compiler, position: u32, target: u16, source: u16) Error!void {
    if (target != source) try compiler.emit(position, .{ .operation = .move, .a = target, .b = source });
}

// Collections.

fn compile_items(compiler: *Compiler, position: u32, items: []const *Expression, operation: Operation, target: u16) Error!void {
    const first = try compiler.reserve(position, items.len);
    for (items, first..) |item, register| try compile_to(compiler, item, @intCast(register));
    try compiler.emit(position, .{ .operation = operation, .a = target, .b = first, .c = @intCast(items.len) });
}

/// A tuple of constants is a constant, because nothing can change it.
fn compile_tuple(compiler: *Compiler, position: u32, items: []const *Expression, target: u16) Error!void {
    for (items) |item| {
        if (constant_value(item) == null) return compile_items(compiler, position, items, .make_tuple, target);
    }
    const tuple = try compiler.evaluator.heap.new_tuple_buffer(items.len);
    for (tuple.slice(), items) |*slot, item| slot.* = constant_value(item).?;
    try compiler.emit_constant(position, target, .from_object(tuple));
}

fn compile_dict(compiler: *Compiler, position: u32, entries: []const ast.Entry, target: u16) Error!void {
    const dict = try own_register(compiler, position, target);
    try compiler.emit(position, .{ .operation = .make_dict, .a = dict, .b = @intCast(@min(entries.len, std.math.maxInt(u16))) });
    for (entries) |entry| {
        const mark = compiler.top;
        defer compiler.release(mark);
        const key = try compile(compiler, entry.key);
        const value = try compile(compiler, entry.value);
        try compiler.emit(entry.position, .{ .operation = .insert_new, .a = dict, .b = key, .c = value });
    }
    try emit_move(compiler, position, target, dict);
}

// Operators.

fn compile_conditional(compiler: *Compiler, position: u32, conditional: *const ast.Conditional, target: u16) Error!void {
    var to_false: Jumps = .{};
    var to_end: Jumps = .{};
    try compiler_condition.compile_jump(compiler, conditional.condition, false, &to_false);
    const flow = try compiler.save_flow();
    try compile_to(compiler, conditional.if_true, target);
    try compiler.emit_jump(position, .{ .operation = .jump }, &to_end);
    compiler.land(to_false);
    compiler.restore_flow(flow);
    try compile_to(compiler, conditional.if_false, target);
    compiler.restore_flow(flow);
    compiler.land(to_end);
}

fn compile_unary(compiler: *Compiler, position: u32, unary: ast.Unary, target: u16) Error!void {
    const operand = try compile(compiler, unary.operand);
    const operation: Operation = switch (unary.operator) {
        .minus => .negate,
        .plus => .plus,
        .tilde => .invert,
        .keyword_not => .not,
        else => unreachable,
    };
    try compiler.emit(position, .{ .operation = operation, .a = target, .b = operand });
}

fn compile_binary(compiler: *Compiler, position: u32, binary: ast.Binary, target: u16) Error!void {
    const left = try compile(compiler, binary.left);
    try compile_operator(compiler, position, binary.operator, false, left, binary.right, target);
}

/// target = left ∘ right. `is_in_place` is for `left ∘= right`.
pub fn compile_operator(compiler: *Compiler, position: u32, operator: ast.Operator, is_in_place: bool, left: u16, right: *const Expression, target: u16) Error!void {
    if (constant_value(right)) |value| {
        if (value.is_small()) if (operation_with_constant(operator)) |operation| {
            return compiler.emit(position, .{ .operation = operation, .a = target, .b = left, .c = try compiler.constant(position, value) });
        };
    }
    const operand = try compile(compiler, right);
    const operation = if (is_in_place) operation_in_place(operator) else operation_of(operator);
    try compiler.emit(position, .{ .operation = operation, .a = target, .b = left, .c = operand });
}

fn operation_with_constant(operator: ast.Operator) ?Operation {
    return switch (operator) {
        .add => .add_constant,
        .subtract => .subtract_constant,
        .multiply => .multiply_constant,
        .floor_divide => .floor_divide_constant,
        .modulo => .modulo_constant,
        else => null,
    };
}

fn operation_in_place(operator: ast.Operator) Operation {
    return switch (operator) {
        .add => .add_in_place,
        .subtract => .subtract_in_place,
        .bit_or => .bit_or_in_place,
        .bit_and => .bit_and_in_place,
        .bit_xor => .bit_xor_in_place,
        else => operation_of(operator),
    };
}

fn operation_of(operator: ast.Operator) Operation {
    return switch (operator) {
        inline else => |known| @field(Operation, @tagName(known)),
    };
}

fn compile_logical(compiler: *Compiler, position: u32, logical: ast.Logical, target: u16) Error!void {
    const result = try own_register(compiler, position, target);
    var to_end: Jumps = .{};
    try compile_to(compiler, logical.left, result);
    try compiler.emit_jump(position, .{ .operation = if (logical.is_and) .jump_unless else .jump_if, .a = result }, &to_end);
    const flow = try compiler.save_flow();
    try compile_to(compiler, logical.right, result);
    compiler.restore_flow(flow);
    compiler.land(to_end);
    try emit_move(compiler, position, target, result);
}

// Parts of a value.

fn compile_index(compiler: *Compiler, position: u32, index: ast.Index, target: u16) Error!void {
    const object = try compile(compiler, index.object);
    if (constant_value(index.index)) |value| {
        return compiler.emit(position, .{ .operation = .index_constant, .a = target, .b = object, .c = try compiler.constant(position, value) });
    }
    const at = try compile(compiler, index.index);
    try compiler.emit(position, .{ .operation = .index, .a = target, .b = object, .c = at });
}

fn compile_slice(compiler: *Compiler, position: u32, slice: *const ast.Slice, target: u16) Error!void {
    const first = try compiler.reserve(position, 4);
    try compile_to(compiler, slice.object, first);
    for ([_]?*Expression{ slice.start, slice.stop, slice.step }, first + 1..) |bound, register| {
        if (bound) |expression| {
            try compile_to(compiler, expression, @intCast(register));
        } else {
            try compiler.emit_constant(position, @intCast(register), .none);
        }
    }
    try compiler.emit(position, .{ .operation = .slice, .a = target, .b = first });
}
