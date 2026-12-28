//! The handlers of the jumps, including those that compare two values first.
const std = @import("std");
const comparison = @import("../value/comparison.zig");
const dispatch = @import("dispatch.zig");
const evaluator_module = @import("evaluator.zig");
const instruction_module = @import("../compile/instruction.zig");
const small_integers = @import("small_integers.zig");
const value_module = @import("../value/value.zig");

const Comparison = small_integers.Comparison;
const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Handler = dispatch.Handler;
const Instruction = dispatch.Instruction;
const Status = dispatch.Status;
const Value = value_module.Value;

pub const after = instruction_module.after;

fn jump_on(comptime wanted: bool) Handler {
    return &struct {
        fn handle(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
            const value = registers[ip[0].a];
            const is_true = if (value.is_bool()) value == .true else value.is_truthy();
            return dispatch.go(after(ip, is_true == wanted), registers, constants, evaluator);
        }
    }.handle;
}

const Operand = enum { register, constant };

inline fn right_of(comptime operand: Operand, ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value) Value {
    return if (operand == .register) registers[ip[0].b] else constants[ip[0].b];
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
            return dispatch.go(after(ip, !small_integers.compare(wanted, left, right)), registers, constants, evaluator);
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
