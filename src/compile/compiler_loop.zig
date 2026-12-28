//! Compiles the loops: the `for` statement and the comprehensions. The instruction that takes the next
//! element lies after the body and jumps back to it, so a turn of a loop costs one jump.
const std = @import("std");
const ast = @import("../syntax/ast.zig");
const compiler_call = @import("compiler_call.zig");
const compiler_condition = @import("compiler_condition.zig");
const compiler_expression = @import("compiler_expression.zig");
const compiler_module = @import("compiler.zig");
const compiler_statement = @import("compiler_statement.zig");
const evaluator_module = @import("../run/evaluator.zig");
const instruction_module = @import("instruction.zig");

const Compiler = compiler_module.Compiler;
const Error = evaluator_module.Error;
const Jumps = compiler_module.Jumps;
const Loop = compiler_module.Loop;

/// What `begin` knows and `end` needs.
const Frame = struct {
    position: u32,
    state: u16,
    element: u16,
    is_range: bool,
    /// The jump from the start to the instruction that takes the first element.
    entry: Jumps,
    body: u24,
    /// The first instruction after the start.
    start: u24 = 0,
};

/// Emits the start of a loop, up to its body. The first instructions of the body give the element to the target.
fn begin(compiler: *Compiler, position: u32, target: *const ast.Expression, iterable: *const ast.Expression) Error!Frame {
    const state = try compiler.reserve(position, instruction_module.loop_registers);
    var frame: Frame = .{
        .position = position,
        .state = state,
        .element = undefined,
        .is_range = is_range_call(iterable),
        .entry = .{},
        .body = undefined,
    };
    if (frame.is_range) {
        const arguments = iterable.data.call.positional;
        for (arguments, state..) |argument, register| try compiler_expression.compile_to(compiler, argument, @intCast(register));
        try compiler.emit_jump(iterable.position, .{ .operation = .range_begin, .a = state, .b = @intCast(arguments.len) }, &frame.entry);
    } else {
        const collection = try compiler_expression.compile(compiler, iterable);
        try compiler.emit_jump(iterable.position, .{ .operation = .loop_begin, .a = state, .b = collection }, &frame.entry);
        frame.start = compiler.here();
    }
    if (direct_register(compiler, target)) |register| {
        frame.element = register;
        frame.body = compiler.here();
        compiler.mark_assigned(register);
    } else {
        frame.element = try compiler.reserve(position, 1);
        frame.body = compiler.here();
        try compiler_statement.assign(compiler, target, frame.element);
    }
    return frame;
}

fn is_range_call(iterable: *const ast.Expression) bool {
    if (iterable.data != .call) return false;
    const call = iterable.data.call;
    return compiler_call.is_call_of(call, "range") and call.positional.len >= 1 and call.positional.len <= 3;
}

/// The register of the target, when it is a variable that needs nothing but the value.
fn direct_register(compiler: *const Compiler, target: *const ast.Expression) ?u16 {
    if (target.data != .identifier) return null;
    const binding = target.data.identifier.binding.?;
    return if (compiler_expression.is_register(compiler, binding)) @intCast(binding.index) else null;
}

fn end(compiler: *Compiler, frame: Frame) Error!void {
    compiler.land(frame.entry);
    try compiler.emit_jump_back(frame.position, .{
        .operation = if (frame.is_range) .range_next else .loop_next,
        .a = frame.state,
        .b = frame.element,
    }, frame.body);
}

fn release_collection(compiler: *Compiler, frame: Frame) Error!void {
    try compiler.held_loops.push(&compiler.evaluator.heap, .{ .start = frame.start, .end = compiler.here(), .state = frame.state });
    try compiler.emit(frame.position, .{ .operation = .loop_end, .a = frame.state });
}

pub fn compile_for(compiler: *Compiler, position: u32, statement: *const ast.For) Error!void {
    const mark = compiler.top;
    defer compiler.release(mark);
    // The body may not run at all, so a variable that only the body sets may have no value after the loop.
    const flow = try compiler.save_flow();
    const frame = try begin(compiler, position, statement.target, statement.iterable);
    var loop: Loop = .{ .outer = compiler.loop, .held = if (frame.is_range) null else frame.state };
    compiler.loop = &loop;
    try compiler_statement.compile_statements(compiler, statement.body);
    compiler.loop = loop.outer;
    compiler.land(loop.continues);
    try end(compiler, frame);
    compiler.land(loop.breaks);
    if (!frame.is_range) try release_collection(compiler, frame);
    compiler.restore_flow(flow);
}

pub fn compile_comprehension(compiler: *Compiler, position: u32, comprehension: *const ast.Comprehension, target: u16) Error!void {
    const result = try compiler_expression.own_register(compiler, position, target);
    try compiler.emit(position, .{ .operation = if (comprehension.key == null) .make_list else .make_dict, .a = result });
    const flow = try compiler.save_flow();
    try prepare_variables(compiler, position, comprehension);
    try compile_clauses(compiler, position, comprehension, 0, result);
    compiler.restore_flow(flow);
    try compiler_expression.emit_move(compiler, position, target, result);
}

/// The variables start without a value each time, and a shared one gets a new cell.
fn prepare_variables(compiler: *Compiler, position: u32, comprehension: *const ast.Comprehension) Error!void {
    const bindings = comprehension.bindings;
    const is_simple = comprehension.clauses[0].loop.target.data == .identifier and count_loops(comprehension) == 1;
    if (bindings.len > 0 and !(is_simple and !bindings[0].is_captured)) {
        try compiler.emit(position, .{ .operation = .clear, .a = @intCast(bindings[0].index), .b = @intCast(bindings.len) });
    }
    for (bindings) |binding| {
        compiler.mark_unassigned(binding.index);
        if (binding.is_captured) try compiler.emit(position, .{ .operation = .make_cell, .a = @intCast(binding.index) });
    }
}

fn count_loops(comprehension: *const ast.Comprehension) usize {
    var count: usize = 0;
    for (comprehension.clauses) |clause| count += @intFromBool(clause == .loop);
    return count;
}

/// Compiles the clauses from `at` on, each one inside the one before, and then the element.
fn compile_clauses(compiler: *Compiler, position: u32, comprehension: *const ast.Comprehension, at: usize, result: u16) Error!void {
    if (at == comprehension.clauses.len) return add_element(compiler, position, comprehension, result);
    const mark = compiler.top;
    defer compiler.release(mark);
    switch (comprehension.clauses[at]) {
        .condition => |condition| {
            var skips: Jumps = .{};
            try compiler_condition.compile_jump(compiler, condition, false, &skips);
            try compile_clauses(compiler, position, comprehension, at + 1, result);
            compiler.land(skips);
        },
        .loop => |loop| {
            const frame = try begin(compiler, loop.position, loop.target, loop.iterable);
            try compile_clauses(compiler, position, comprehension, at + 1, result);
            try end(compiler, frame);
            if (!frame.is_range) try release_collection(compiler, frame);
        },
    }
}

fn add_element(compiler: *Compiler, position: u32, comprehension: *const ast.Comprehension, result: u16) Error!void {
    const mark = compiler.top;
    defer compiler.release(mark);
    if (comprehension.key) |key_expression| {
        const key = try compiler_expression.compile(compiler, key_expression);
        const value = try compiler_expression.compile(compiler, comprehension.value);
        return compiler.emit(position, .{ .operation = .insert, .a = result, .b = key, .c = value });
    }
    const value = try compiler_expression.compile(compiler, comprehension.value);
    try compiler.emit(position, .{ .operation = .append, .a = result, .b = value });
}
