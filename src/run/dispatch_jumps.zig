//! The handlers of the jumps, including those that compare two values first.
const std = @import("std");
const comparison = @import("../value/comparison.zig");
const dispatch = @import("dispatch.zig");
const evaluator_module = @import("evaluator.zig");
const value_module = @import("../value/value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Handler = dispatch.Handler;
const Instruction = dispatch.Instruction;
const Status = dispatch.Status;
const Value = value_module.Value;

/// The instruction after the jump, or its target.
pub inline fn after(ip: [*]const Instruction, is_taken: bool) [*]const Instruction {
    const offset: isize = if (is_taken) ip[0].jump_offset() else 0;
    return if (offset >= 0) ip + 1 + @as(usize, @intCast(offset)) else ip + 1 - @as(usize, @intCast(-offset));
}

fn jump_on(comptime wanted: bool) Handler {
    return &struct {
        fn handle(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
            const value = registers[ip[0].a];
            const is_true = if (value.is_bool()) value == .true else value.is_truthy();
            return dispatch.go(after(ip, is_true == wanted), registers, constants, evaluator);
        }
    }.handle;
}

const Comparison = union(enum) { equality: bool, order: comparison.Operator };
const Operand = enum { register, constant };

inline fn right_of(comptime operand: Operand, ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value) Value {
    return if (operand == .register) registers[ip[0].b] else constants[ip[0].b];
}

/// Two words of small integers have the order of the integers.
inline fn compare_small(comptime wanted: Comparison, left: Value, right: Value) bool {
    const a: i64 = @bitCast(left.bits());
    const b: i64 = @bitCast(right.bits());
    return switch (wanted) {
        .equality => |is_equal| (a == b) == is_equal,
        .order => |operator| switch (operator) {
            .less => a < b,
            .less_or_equal => a <= b,
            .greater => a > b,
            .greater_or_equal => a >= b,
        },
    };
}

fn compare_other(comptime wanted: Comparison, evaluator: *Evaluator, left: Value, right: Value) Error!bool {
    return switch (wanted) {
        .equality => |is_equal| try comparison.is_equal(evaluator, left, right) == is_equal,
        .order => |operator| comparison.compare(evaluator, operator, left, right),
    };
}

fn jump_unless_holds(comptime wanted: Comparison, comptime operand: Operand) Handler {
    return &struct {
        fn handle(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
            const left = registers[ip[0].a];
            const right = right_of(operand, ip, registers, constants);
            if (!Value.are_small(left, right)) return dispatch.leave_to(handle_other, ip, registers, constants, evaluator);
            return dispatch.go(after(ip, !compare_small(wanted, left, right)), registers, constants, evaluator);
        }

        fn handle_other(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
            const holds = compare_other(wanted, evaluator, registers[ip[0].a], right_of(operand, ip, registers, constants)) catch |err|
                return dispatch.fail(err, ip, registers, evaluator);
            return dispatch.go(after(ip, !holds), registers, constants, evaluator);
        }
    }.handle;
}

pub const handlers = struct {
    pub fn jump(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        return dispatch.go(after(ip, true), registers, constants, evaluator);
    }

    pub const jump_if = jump_on(true);
    pub const jump_unless = jump_on(false);

    pub const jump_unless_equal = jump_unless_holds(.{ .equality = true }, .register);
    pub const jump_unless_not_equal = jump_unless_holds(.{ .equality = false }, .register);
    pub const jump_unless_less = jump_unless_holds(.{ .order = .less }, .register);
    pub const jump_unless_less_or_equal = jump_unless_holds(.{ .order = .less_or_equal }, .register);
    pub const jump_unless_greater = jump_unless_holds(.{ .order = .greater }, .register);
    pub const jump_unless_greater_or_equal = jump_unless_holds(.{ .order = .greater_or_equal }, .register);
    pub const jump_unless_equal_constant = jump_unless_holds(.{ .equality = true }, .constant);
    pub const jump_unless_not_equal_constant = jump_unless_holds(.{ .equality = false }, .constant);
    pub const jump_unless_less_constant = jump_unless_holds(.{ .order = .less }, .constant);
    pub const jump_unless_less_or_equal_constant = jump_unless_holds(.{ .order = .less_or_equal }, .constant);
    pub const jump_unless_greater_constant = jump_unless_holds(.{ .order = .greater }, .constant);
    pub const jump_unless_greater_or_equal_constant = jump_unless_holds(.{ .order = .greater_or_equal }, .constant);
};
