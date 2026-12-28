//! Compiles the calls. The function and its arguments lie in registers in a row, where the function that is
//! called finds its parameters.
const std = @import("std");
const ast = @import("../syntax/ast.zig");
const compiler_expression = @import("compiler_expression.zig");
const compiler_module = @import("compiler.zig");
const evaluator_module = @import("../run/evaluator.zig");
const instruction_module = @import("instruction.zig");
const limits = @import("../limits.zig");
const methods = @import("../builtin/methods.zig");
const universal = @import("../builtin/universal.zig");

const CallShape = instruction_module.CallShape;
const Compiler = compiler_module.Compiler;
const Error = evaluator_module.Error;
const MethodName = instruction_module.MethodName;
const Operation = instruction_module.Operation;

pub fn compile_call(compiler: *Compiler, position: u32, call: *const ast.Call, target: u16) Error!void {
    if (is_call_of(call, "len") and call.positional.len == 1) {
        const operand = try compiler_expression.compile(compiler, call.positional[0]);
        return compiler.emit(position, .{ .operation = .length, .a = target, .b = operand });
    }
    const count = call.positional.len + call.named.len + @intFromBool(call.rest != null) + @intFromBool(call.options != null);
    if (count > limits.parameters_max) return compiler.fail(position, "the call has more than {d} arguments", .{limits.parameters_max});
    const function = try compiler.reserve(position, 1 + count);
    const is_method = call.function.data == .dot;
    // For a method the first register holds the receiver.
    try compiler_expression.compile_to(compiler, if (is_method) call.function.data.dot.object else call.function, function);
    try compile_arguments(compiler, call, function + 1);
    const shape = if (count == call.positional.len) null else try shape_of(compiler, position, call);
    const plain: Operation = if (is_method) .call_method else .call;
    const shaped: Operation = if (is_method) .call_method_shape else .call_shape;
    try compiler.emit(position, .{
        .operation = if (shape == null) plain else shaped,
        .a = target,
        .b = function,
        .c = @intCast(call.positional.len),
    });
    if (is_method) try compiler.emit(position, .from_word(try method_name(compiler, position, call.function.data.dot)));
    if (shape) |known| try compiler.emit(position, .from_word(known));
}

fn shape_of(compiler: *Compiler, position: u32, call: *const ast.Call) Error!CallShape {
    return .{
        .names = try names_constant(compiler, position, call),
        .named_len = @intCast(call.named.len),
        .has_rest = call.rest != null,
        .has_options = call.options != null,
    };
}

/// Whether the call has only positional arguments, and its function is the built-in one of this name.
pub fn is_call_of(call: *const ast.Call, comptime name: []const u8) bool {
    if (call.named.len != 0 or call.rest != null or call.options != null) return false;
    if (call.function.data != .identifier) return false;
    const binding = call.function.data.identifier.binding.?;
    return binding.kind == .predeclared and binding.value == universal.find(name).?;
}

fn compile_arguments(compiler: *Compiler, call: *const ast.Call, first: u16) Error!void {
    var next = first;
    for (call.positional) |argument| {
        try compiler_expression.compile_to(compiler, argument, next);
        next += 1;
    }
    for (call.named) |argument| {
        try compiler_expression.compile_to(compiler, argument.value, next);
        next += 1;
    }
    for ([_]?*ast.Expression{ call.rest, call.options }) |argument| {
        try compiler_expression.compile_to(compiler, argument orelse continue, next);
        next += 1;
    }
}

fn names_constant(compiler: *Compiler, position: u32, call: *const ast.Call) Error!u24 {
    const names = try compiler.evaluator.heap.new_tuple_buffer(call.named.len);
    for (names.slice(), call.named) |*slot, argument| slot.* = .from_object(argument.symbol.name);
    return compiler.constant(position, .from_object(names));
}

fn method_name(compiler: *Compiler, position: u32, dot: ast.Dot) Error!MethodName {
    return .{
        .name = try compiler.constant(position, .from_object(dot.symbol.name)),
        .method = methods.number_of(dot.symbol.text()) orelse instruction_module.unknown_method,
    };
}
