//! Compiles an expression whose value only decides where the run goes on. `and`, `or`, `not` and the
//! comparisons become jumps, and no value of them is made.
const std = @import("std");
const ast = @import("../syntax/ast.zig");
const compiler_expression = @import("compiler_expression.zig");
const compiler_module = @import("compiler.zig");
const evaluator_module = @import("../run/evaluator.zig");
const instruction_module = @import("instruction.zig");

const Compiler = compiler_module.Compiler;
const Error = evaluator_module.Error;
const Jumps = compiler_module.Jumps;
const Operation = instruction_module.Operation;

/// Jumps when the truth of the expression is `wanted`, and otherwise goes on.
pub fn compile_jump(compiler: *Compiler, expression: *const ast.Expression, wanted: bool, jumps: *Jumps) Error!void {
    const mark = compiler.top;
    defer compiler.release(mark);
    switch (expression.data) {
        .unary => |unary| if (unary.operator == .keyword_not) return compile_jump(compiler, unary.operand, !wanted, jumps),
        .logical => |logical| return compile_logical(compiler, logical, wanted, jumps),
        .binary => |binary| if (jump_unless(binary.operator)) |operation| return compile_comparison(compiler, expression.position, binary, operation, wanted, jumps),
        .constant => |value| {
            if (value.is_truthy() == wanted) try compiler.emit_jump(expression.position, .{ .operation = .jump }, jumps);
            return;
        },
        else => {},
    }
    const register = try compiler_expression.compile(compiler, expression);
    try compiler.emit_jump(expression.position, .{ .operation = if (wanted) .jump_if else .jump_unless, .a = register }, jumps);
}

fn compile_logical(compiler: *Compiler, logical: ast.Logical, wanted: bool, jumps: *Jumps) Error!void {
    // `a and b` is false as soon as a is, and `a or b` is true as soon as a is.
    if (logical.is_and != wanted) {
        try compile_jump(compiler, logical.left, wanted, jumps);
        const flow = try compiler.save_flow();
        try compile_jump(compiler, logical.right, wanted, jumps);
        return compiler.merge_flow(flow);
    }
    var skips: Jumps = .{};
    try compile_jump(compiler, logical.left, !wanted, &skips);
    const flow = try compiler.save_flow();
    try compile_jump(compiler, logical.right, wanted, jumps);
    compiler.merge_flow(flow);
    compiler.land(skips);
}

fn jump_unless(operator: ast.Operator) ?Operation {
    return switch (operator) {
        .equal => .jump_unless_equal,
        .not_equal => .jump_unless_not_equal,
        .less => .jump_unless_less,
        .less_or_equal => .jump_unless_less_or_equal,
        .greater => .jump_unless_greater,
        .greater_or_equal => .jump_unless_greater_or_equal,
        else => null,
    };
}

fn compile_comparison(compiler: *Compiler, position: u32, binary: ast.Binary, plain: Operation, wanted: bool, jumps: *Jumps) Error!void {
    var operation = plain;
    // To jump when `a == b` is true is to jump unless `a != b`. An order such as `a < b` is not inverted,
    // because its failure names the operator that the file has.
    const is_inverted = wanted and (operation == .jump_unless_equal or operation == .jump_unless_not_equal);
    if (is_inverted) operation = if (operation == .jump_unless_equal) .jump_unless_not_equal else .jump_unless_equal;
    const left = try compiler_expression.compile(compiler, binary.left);
    var instruction: instruction_module.Instruction = .{ .operation = operation, .a = left };
    if (try short_constant(compiler, position, binary.right)) |constant| {
        instruction.operation = with_constant(operation);
        instruction.b = constant;
    } else {
        instruction.b = try compiler_expression.compile(compiler, binary.right);
    }
    if (!wanted or is_inverted) return compiler.emit_jump(position, instruction, jumps);
    var skips: Jumps = .{};
    try compiler.emit_jump(position, instruction, &skips);
    try compiler.emit_jump(position, .{ .operation = .jump }, jumps);
    compiler.land(skips);
}

/// The number of the constant, when the expression is one and its number fits in the operand of a jump.
fn short_constant(compiler: *Compiler, position: u32, expression: *const ast.Expression) Error!?u16 {
    const value = compiler_expression.constant_value(expression) orelse return null;
    return std.math.cast(u16, try compiler.constant(position, value));
}

fn with_constant(operation: Operation) Operation {
    return switch (operation) {
        .jump_unless_equal => .jump_unless_equal_constant,
        .jump_unless_not_equal => .jump_unless_not_equal_constant,
        .jump_unless_less => .jump_unless_less_constant,
        .jump_unless_less_or_equal => .jump_unless_less_or_equal_constant,
        .jump_unless_greater => .jump_unless_greater_constant,
        .jump_unless_greater_or_equal => .jump_unless_greater_or_equal_constant,
        else => unreachable,
    };
}
