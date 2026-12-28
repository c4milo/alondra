//! The handlers of the loops. A loop keeps its state in three registers: for a collection the value and a
//! position, and for `range` the next number, the count of numbers left and the step.
const dispatch = @import("dispatch.zig");
const dispatch_jumps = @import("dispatch_jumps.zig");
const evaluator_module = @import("evaluator.zig");
const iteration = @import("../value/iteration.zig");
const object = @import("../value/object.zig");
const range_module = @import("../value/range.zig");
const value_module = @import("../value/value.zig");

const Evaluator = evaluator_module.Evaluator;
const Instruction = dispatch.Instruction;
const Status = dispatch.Status;
const Value = value_module.Value;

pub const handlers = struct {
    pub fn loop_begin(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const collection = registers[ip[0].b];
        if (!iteration.is_iterable(collection)) return dispatch.leave_to(refuse_iterable, ip, registers, constants, evaluator);
        iteration.lock(collection);
        registers[ip[0].a] = collection;
        registers[ip[0].a + 1] = @enumFromInt(0);
        return dispatch.go(dispatch_jumps.after(ip, true), registers, constants, evaluator);
    }

    pub fn loop_next(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const list = registers[ip[0].a].as(object.List) orelse return dispatch.leave_to(next_other, ip, registers, constants, evaluator);
        const position = registers[ip[0].a + 1].bits();
        if (position >= list.len) return dispatch.go(ip + 1, registers, constants, evaluator);
        if (evaluator.steps_left == 0) return dispatch.leave_to(refuse_step, ip, registers, constants, evaluator);
        evaluator.steps_left -= 1;
        registers[ip[0].a + 1] = @enumFromInt(position + 1);
        registers[ip[0].b] = list.items[position];
        return dispatch.go(dispatch_jumps.after(ip, true), registers, constants, evaluator);
    }

    pub fn loop_end(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        iteration.unlock(registers[ip[0].a]);
        return dispatch.go(ip + 1, registers, constants, evaluator);
    }

    pub fn range_begin(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const state = registers + ip[0].a;
        const range = range_module.from_arguments(evaluator, state[0..ip[0].b]) catch |err| return dispatch.fail(err, ip, registers, evaluator);
        // A number beyond 63 bits is an object, which `range_next` does not make.
        const is_small = range.len == 0 or (is_small_integer(range.start) and is_small_integer(range.at(range.len - 1)));
        if (!is_small) return dispatch.fail(evaluator.fail("range: a number has more than 63 bits", .{}), ip, registers, evaluator);
        state[0] = if (range.len == 0) .none else .from_small(range.start);
        state[1] = @enumFromInt(@as(u64, @intCast(range.len)));
        // The word of a small integer n is 2n + 1, so the word of the next number is 2 * step more.
        state[2] = @enumFromInt(@as(u64, @bitCast(range.step)) << 1);
        return dispatch.go(dispatch_jumps.after(ip, true), registers, constants, evaluator);
    }

    pub fn range_next(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const state = registers + ip[0].a;
        const left = state[1].bits();
        if (left == 0) return dispatch.go(ip + 1, registers, constants, evaluator);
        if (evaluator.steps_left == 0) return dispatch.leave_to(refuse_step, ip, registers, constants, evaluator);
        evaluator.steps_left -= 1;
        const number = state[0];
        state[1] = @enumFromInt(left - 1);
        // After the last number this can leave the range of small integers, and then nothing reads it.
        state[0] = @enumFromInt(number.bits() +% state[2].bits());
        registers[ip[0].b] = number;
        return dispatch.go(dispatch_jumps.after(ip, true), registers, constants, evaluator);
    }
};

fn is_small_integer(number: i64) bool {
    return number >= Value.small_min and number <= Value.small_max;
}

fn next_other(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
    var position = registers[ip[0].a + 1].bits();
    const element = iteration.next(&evaluator.heap, registers[ip[0].a], &position) catch |err| return dispatch.fail(err, ip, registers, evaluator);
    registers[ip[0].a + 1] = @enumFromInt(position);
    const found = element orelse return dispatch.go(ip + 1, registers, constants, evaluator);
    if (evaluator.steps_left == 0) return dispatch.leave_to(refuse_step, ip, registers, constants, evaluator);
    evaluator.steps_left -= 1;
    registers[ip[0].b] = found;
    return dispatch.go(dispatch_jumps.after(ip, true), registers, constants, evaluator);
}

fn refuse_iterable(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
    _ = constants;
    return dispatch.fail(evaluator.fail("{s} value is not iterable", .{registers[ip[0].b].type_name()}), ip, registers, evaluator);
}

/// The run has used all the steps that the host allows.
pub fn refuse_step(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
    _ = constants;
    return dispatch.fail(evaluator.fail_steps(), ip, registers, evaluator);
}
