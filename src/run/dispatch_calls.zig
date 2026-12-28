//! The handlers of the calls and of the returns.
//!
//! The function lies in a register and its arguments follow it. A Starlark function finds its parameters
//! there, so a call with just the positional arguments that it wants copies nothing.
const std = @import("std");
const attributes = @import("attributes.zig");
const arguments_module = @import("arguments.zig");
const code_module = @import("../compile/code.zig");
const dispatch = @import("dispatch.zig");
const evaluator_module = @import("evaluator.zig");
const function_call = @import("function_call.zig");
const instruction_module = @import("../compile/instruction.zig");
const integer = @import("../value/integer.zig");
const iteration = @import("../value/iteration.zig");
const methods = @import("../builtin/methods.zig");
const object = @import("../value/object.zig");
const value_module = @import("../value/value.zig");

const Arguments = arguments_module.Arguments;
const CallShape = instruction_module.CallShape;
const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Instruction = dispatch.Instruction;
const MethodName = instruction_module.MethodName;
const Status = dispatch.Status;
const Value = value_module.Value;

pub const handlers = struct {
    pub fn call(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const base = registers + ip[0].b + 1;
        const function = (base - 1)[0].as(object.Function) orelse return dispatch.leave_to(call_builtin, ip, registers, constants, evaluator);
        const code = function.code;
        if (!code.is_simple or ip[0].c != code.parameters_len) return dispatch.leave_to(call_other, ip, registers, constants, evaluator);
        if (!function_call.can_enter(evaluator, code, base)) return dispatch.leave_to(refuse_entry, ip, registers, constants, evaluator);
        function_call.enter(evaluator, code, .{
            .code = code,
            .ip = ip + 1,
            .registers = registers,
            .constants = constants,
            .globals = evaluator.globals,
            .destination = &registers[ip[0].a],
        });
        clear_variables(code, base);
        return dispatch.go(code.instructions.ptr, base, code.constants.ptr, evaluator);
    }

    pub fn call_shape(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const shape: CallShape = @bitCast(ip[1]);
        return call_general(registers[ip[0].b], shape, 2, ip, registers, constants, evaluator);
    }

    pub fn call_method(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const receiver = registers + ip[0].b;
        const name: MethodName = @bitCast(ip[1]);
        const method = methods.find(receiver[0].kind(), name.method) orelse return dispatch.leave_to(call_attribute, ip, registers, constants, evaluator);
        evaluator.stack_top = free_registers(evaluator, registers);
        const arguments: Arguments = .{ .function = method, .receiver = receiver[0], .positional = receiver[1..][0..ip[0].c] };
        registers[ip[0].a] = method.call(evaluator, &arguments) catch |err| return dispatch.fail(err, ip, registers, evaluator);
        return dispatch.go(ip + 2, registers, constants, evaluator);
    }

    pub fn call_method_shape(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const name: MethodName = @bitCast(ip[1]);
        const shape: CallShape = @bitCast(ip[2]);
        const receiver = registers[ip[0].b];
        const method = methods.find(receiver.kind(), name.method) orelse {
            const function = get_attribute(ip, registers, constants[name.name], evaluator) catch |err| return dispatch.fail(err, ip, registers, evaluator);
            return call_general(function, shape, 3, ip, registers, constants, evaluator);
        };
        registers[ip[0].a] = call_known(evaluator, method, shape, ip, registers, constants) catch |err| return dispatch.fail(err, ip, registers, evaluator);
        return dispatch.go(ip + 3, registers, constants, evaluator);
    }

    pub fn length(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const value = registers[ip[0].b];
        const count = iteration.count(value) orelse
            return dispatch.fail(evaluator.fail("len: value of type {s} has no len", .{value.type_name()}), ip, registers, evaluator);
        // The length of a range can have more than 62 bits.
        registers[ip[0].a] = integer.from_u64(&evaluator.heap, count) catch |err| return dispatch.fail(err, ip, registers, evaluator);
        return dispatch.go(ip + 1, registers, constants, evaluator);
    }

    pub fn make_function(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const code = evaluator.frame[0].code.children[ip[0].c];
        return dispatch.finish(function_call.create(evaluator, code, registers + ip[0].b), ip, registers, constants, evaluator);
    }

    pub fn @"return"(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        _ = constants;
        const frame = &evaluator.frame[0];
        frame.destination.* = registers[ip[0].a];
        function_call.leave(evaluator, frame);
        return dispatch.go(frame.ip, frame.registers, frame.constants, evaluator);
    }

    pub fn return_none(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        _ = .{ ip, registers, constants };
        const frame = &evaluator.frame[0];
        frame.destination.* = .none;
        function_call.leave(evaluator, frame);
        return dispatch.go(frame.ip, frame.registers, frame.constants, evaluator);
    }
};

/// The registers above those of the running function. `stack_top` must be there before code outside the
/// loop runs, because that code can call a function.
pub inline fn free_registers(evaluator: *const Evaluator, registers: [*]Value) [*]Value {
    return registers + evaluator.frame[0].code.registers_len;
}

pub inline fn clear_variables(code: *const code_module.Code, base: [*]Value) void {
    for (base[code.cleared_start..code.cleared_end]) |*register| register.* = .unbound;
}

fn refuse_entry(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
    _ = constants;
    const code = registers[ip[0].b].cast(object.Function).code;
    return dispatch.fail(function_call.refuse_entry(evaluator, code), ip, registers, evaluator);
}

/// A call of a built-in function with only positional arguments.
fn call_builtin(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
    const function = registers + ip[0].b;
    const builtin = function[0].as(object.Builtin) orelse return dispatch.leave_to(call_other, ip, registers, constants, evaluator);
    evaluator.stack_top = free_registers(evaluator, registers);
    const arguments: Arguments = .{ .function = builtin, .positional = function[1..][0..ip[0].c] };
    return dispatch.finish(builtin.call(evaluator, &arguments), ip, registers, constants, evaluator);
}

const no_shape: CallShape = .{ .names = 0, .named_len = 0, .has_rest = false, .has_options = false };

fn call_other(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
    return call_general(registers[ip[0].b], no_shape, 1, ip, registers, constants, evaluator);
}

/// A method call whose receiver has no such built-in method, but perhaps an attribute with a function.
fn call_attribute(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
    const name: MethodName = @bitCast(ip[1]);
    const function = get_attribute(ip, registers, constants[name.name], evaluator) catch |err| return dispatch.fail(err, ip, registers, evaluator);
    return call_general(function, no_shape, 2, ip, registers, constants, evaluator);
}

/// The attribute of the receiver in register b. The host can compute it, and call functions meanwhile.
fn get_attribute(ip: [*]const Instruction, registers: [*]Value, name: Value, evaluator: *Evaluator) Error!Value {
    evaluator.stack_top = free_registers(evaluator, registers);
    return attributes.get(evaluator, registers[ip[0].b], name.cast(object.String));
}

/// Calls the method of a built-in type with more than positional arguments.
fn call_known(evaluator: *Evaluator, method: *const object.Builtin, shape: CallShape, ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value) Error!Value {
    evaluator.stack_top = free_registers(evaluator, registers);
    const given = try function_call.gather(evaluator, registers + ip[0].b + 1, ip[0].c, shape, constants);
    return method.call(evaluator, &.{
        .function = method,
        .receiver = registers[ip[0].b],
        .positional = given.positional,
        .names = given.names,
        .named = given.named,
    });
}

/// Every call that has no handler of its own. `len` is the number of the words of the instruction.
inline fn call_general(function: Value, shape: CallShape, len: usize, ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
    const entered = begin_general(evaluator, function, shape, len, ip, registers, constants) catch |err| return dispatch.fail(err, ip, registers, evaluator);
    const code = entered orelse return dispatch.go(ip + len, registers, constants, evaluator);
    return dispatch.go(code.instructions.ptr, evaluator.stack_top, code.constants.ptr, evaluator);
}

/// Runs a built-in function and returns null, or enters a Starlark one, whose registers start at `stack_top`.
fn begin_general(evaluator: *Evaluator, function: Value, shape: CallShape, len: usize, ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value) Error!?*code_module.Code {
    evaluator.stack_top = free_registers(evaluator, registers);
    const given = try function_call.gather(evaluator, registers + ip[0].b + 1, ip[0].c, shape, constants);
    const starlark = function.as(object.Function) orelse {
        registers[ip[0].a] = try function_call.call_value(evaluator, function, given);
        return null;
    };
    const base = evaluator.stack_top + 1;
    try function_call.prepare(evaluator, starlark, given, base);
    function_call.enter(evaluator, starlark.code, .{
        .code = starlark.code,
        .ip = ip + len,
        .registers = registers,
        .constants = constants,
        .globals = evaluator.globals,
        .destination = &registers[ip[0].a],
    });
    evaluator.stack_top = base;
    return starlark.code;
}
