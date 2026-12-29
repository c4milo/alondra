//! Runs instructions. Each operation has a handler, and a handler ends with a jump to the next one: a tail
//! call that LLVM must make a jump. So the state of the run stays in the registers of the CPU, and each
//! handler has a jump of its own, which the CPU learns to predict.
//!
//! Zig's own backend, which builds the Debug mode on x86-64 Linux, has no such calls. There a handler saves the
//! state and returns, and a loop starts the next one.
const std = @import("std");
const builtin = @import("builtin");
const dispatch_calls = @import("dispatch_calls.zig");
const dispatch_collections = @import("dispatch_collections.zig");
const dispatch_jumps = @import("dispatch_jumps.zig");
const dispatch_loops = @import("dispatch_loops.zig");
const dispatch_operators = @import("dispatch_operators.zig");
const dispatch_values = @import("dispatch_values.zig");
const evaluator_module = @import("evaluator.zig");
const instruction_module = @import("../compile/instruction.zig");
const value_module = @import("../value/value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Operation = instruction_module.Operation;
const Value = value_module.Value;

pub const Instruction = instruction_module.Instruction;

pub const Status = enum(u8) {
    /// The state is in the evaluator, and the run goes on.
    next,
    halted,
    failed,
};

/// The first four arguments of a function lie in registers of the CPU, so a handler has no more than four.
pub const Handler = *const fn (ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status;

const has_tail_calls = builtin.zig_backend == .stage2_llvm;

/// The table has a handler for each number that the bits of an operation can hold, so no lookup can leave it.
const handlers_len = 1 << @bitSizeOf(Operation);

const handlers: [handlers_len]Handler = blk: {
    var table: [handlers_len]Handler = @splat(&halt);
    for (.{ dispatch_values, dispatch_operators, dispatch_jumps, dispatch_loops, dispatch_collections, dispatch_calls }) |group| {
        for (@typeInfo(group.handlers).@"struct".decls) |declaration| {
            const operation = @field(Operation, declaration.name);
            table[@intFromEnum(operation)] = @field(group.handlers, declaration.name);
        }
    }
    break :blk table;
};

comptime {
    @setEvalBranchQuota(10_000);
    for (std.enums.values(Operation)) |operation| {
        if (operation != .halt and handlers[@intFromEnum(operation)] == &halt) @compileError("no handler for " ++ @tagName(operation));
    }
}

fn halt(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
    _ = .{ ip, registers, constants, evaluator };
    return .halted;
}

pub const halt_code = [_]Instruction{.{ .operation = .halt }};

/// Runs until the first call of this run returns.
pub fn run(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
    if (has_tail_calls) return handlers[@intFromEnum(ip[0].operation)](ip, registers, constants, evaluator);
    var status = save(ip, registers, constants, evaluator);
    while (status == .next) {
        const at = evaluator.ip;
        status = handlers[@intFromEnum(at[0].operation)](at, evaluator.registers, evaluator.constants, evaluator);
    }
    return status;
}

fn save(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
    evaluator.ip = ip;
    evaluator.registers = registers;
    evaluator.constants = constants;
    return .next;
}

/// Goes on with the instruction at `ip`.
pub inline fn go(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
    if (!has_tail_calls) return save(ip, registers, constants, evaluator);
    return @call(.always_tail, handlers[@intFromEnum(ip[0].operation)], .{ ip, registers, constants, evaluator });
}

/// Leaves the rest of an instruction to another handler, which its common case does not need.
pub inline fn leave_to(comptime handler: Handler, ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
    if (!has_tail_calls) return handler(ip, registers, constants, evaluator);
    const Slot = struct {
        // A variable, although nothing writes to it, because Zig would read a constant when it compiles.
        var pointer: Handler = handler;
    };
    // The volatile read hides which handler it is. If LLVM knew, it would put that code back into this
    // handler, and the common case would save registers for it.
    const hidden = @as(*const volatile Handler, &Slot.pointer).*;
    return @call(.always_tail, hidden, .{ ip, registers, constants, evaluator });
}

/// Ends the run with a failure of the instruction at `ip`.
pub noinline fn fail(err: Error, ip: [*]const Instruction, registers: [*]Value, evaluator: *Evaluator) Status {
    @branchHint(.cold);
    evaluator.explain(err) catch {};
    evaluator.ip = ip;
    evaluator.registers = registers;
    return .failed;
}

/// Puts the result in register `a` and goes on, or ends the run.
pub inline fn finish(result: Error!Value, ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
    registers[ip[0].a] = result catch |err| return fail(err, ip, registers, evaluator);
    // Some operations on long texts count no steps. Without this check, many of them in a row would delay a cancel.
    if (evaluator.is_cancelled.load(.monotonic)) return fail(evaluator.fail_steps(), ip, registers, evaluator);
    return go(ip + 1, registers, constants, evaluator);
}
