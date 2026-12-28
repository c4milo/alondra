//! The handlers of the operators. Each one does two small integers itself, and leaves other values to
//! `operators.zig`.
const std = @import("std");
const comparison = @import("../value/comparison.zig");
const dispatch = @import("dispatch.zig");
const evaluator_module = @import("evaluator.zig");
const instruction_module = @import("../compile/instruction.zig");
const operators = @import("operators.zig");
const value_module = @import("../value/value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Handler = dispatch.Handler;
const Instruction = dispatch.Instruction;
const Operation = instruction_module.Operation;
const Status = dispatch.Status;
const Value = value_module.Value;

const Operand = enum { register, constant };

inline fn right_of(comptime operand: Operand, ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value) Value {
    return if (operand == .register) registers[ip[0].c] else constants[ip[0].c];
}

/// The handler of an operator that works on the words of two small integers. `fast` gives null when the
/// result is not small.
fn Arithmetic(comptime operator: operators.Operator, comptime operand: Operand, comptime fast: fn (Value, Value) callconv(.@"inline") ?Value) type {
    return struct {
        fn handle(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
            const left = registers[ip[0].b];
            const right = right_of(operand, ip, registers, constants);
            if (Value.are_small(left, right)) if (fast(left, right)) |result| {
                registers[ip[0].a] = result;
                return dispatch.go(ip + 1, registers, constants, evaluator);
            };
            return dispatch.leave_to(handle_other, ip, registers, constants, evaluator);
        }

        fn handle_other(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
            const result = operators.calculate(evaluator, operator, registers[ip[0].b], right_of(operand, ip, registers, constants));
            return dispatch.finish(result, ip, registers, constants, evaluator);
        }
    };
}

// The word of a small integer n is 2n + 1. The sum of 2a + 1 and 2b is the word of a + b.

/// Whether the sum of two words has the sign of neither. It costs less than the flag of `@addWithOverflow`,
/// which Zig keeps in memory.
inline fn has_overflow(left: u64, right: u64, result: u64) bool {
    return @as(i64, @bitCast((left ^ result) & (right ^ result))) < 0;
}

inline fn add_small(left: Value, right: Value) ?Value {
    const addend = right.bits() - 1;
    const sum = left.bits() +% addend;
    return if (has_overflow(left.bits(), addend, sum)) null else @enumFromInt(sum);
}

inline fn subtract_small(left: Value, right: Value) ?Value {
    const subtrahend = right.bits() - 1;
    const difference = left.bits() -% subtrahend;
    const changed: i64 = @bitCast((left.bits() ^ subtrahend) & (left.bits() ^ difference));
    return if (changed < 0) null else @enumFromInt(difference);
}

inline fn multiply_small(left: Value, right: Value) ?Value {
    const product, const overflow = @mulWithOverflow(@as(i64, @bitCast(left.bits() - 1)), right.small());
    return if (overflow != 0) null else @enumFromInt(@as(u64, @bitCast(product)) | 1);
}

/// Whether the numbers divide as positive ones do. Then no result needs a correction.
inline fn is_plain_division(left: Value, right: Value) bool {
    return left.small() >= 0 and right.small() > 0;
}

inline fn floor_divide_small(left: Value, right: Value) ?Value {
    if (!is_plain_division(left, right)) return null;
    return .from_small(@intCast(@as(u64, @intCast(left.small())) / @as(u64, @intCast(right.small()))));
}

inline fn modulo_small(left: Value, right: Value) ?Value {
    if (!is_plain_division(left, right)) return null;
    return .from_small(@intCast(@as(u64, @intCast(left.small())) % @as(u64, @intCast(right.small()))));
}

inline fn bit_and_small(left: Value, right: Value) ?Value {
    return @enumFromInt(left.bits() & right.bits());
}

inline fn bit_or_small(left: Value, right: Value) ?Value {
    return @enumFromInt(left.bits() | right.bits());
}

inline fn bit_xor_small(left: Value, right: Value) ?Value {
    return @enumFromInt((left.bits() ^ right.bits()) | 1);
}

/// The handler of an operator whose operands are mostly other values.
fn Other(comptime function: fn (evaluator: *Evaluator, left: Value, right: Value) Error!Value) type {
    return struct {
        fn handle(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
            return dispatch.finish(function(evaluator, registers[ip[0].b], registers[ip[0].c]), ip, registers, constants, evaluator);
        }
    };
}

fn calculate(comptime operator: operators.Operator) Handler {
    return &Other(struct {
        fn apply(evaluator: *Evaluator, left: Value, right: Value) Error!Value {
            return operators.calculate(evaluator, operator, left, right);
        }
    }.apply).handle;
}

/// `left ∘= right`, which changes a collection in place.
fn change(comptime operator: operators.Operator) Handler {
    return &Other(struct {
        fn apply(evaluator: *Evaluator, left: Value, right: Value) Error!Value {
            return operators.change(evaluator, operator, left, right);
        }
    }.apply).handle;
}

fn Unary(comptime function: fn (evaluator: *Evaluator, value: Value) Error!Value) type {
    return struct {
        fn handle(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
            return dispatch.finish(function(evaluator, registers[ip[0].b]), ip, registers, constants, evaluator);
        }
    };
}

fn not_value(evaluator: *Evaluator, value: Value) Error!Value {
    _ = evaluator;
    return .from_bool(!value.is_truthy());
}

fn equality(comptime wanted: bool) type {
    return Other(struct {
        fn apply(evaluator: *Evaluator, left: Value, right: Value) Error!Value {
            return .from_bool(try comparison.is_equal(evaluator, left, right) == wanted);
        }
    }.apply);
}

fn order(comptime operator: comparison.Operator) type {
    return Other(struct {
        fn apply(evaluator: *Evaluator, left: Value, right: Value) Error!Value {
            return .from_bool(try comparison.compare(evaluator, operator, left, right));
        }
    }.apply);
}

fn membership(comptime wanted: bool) type {
    return Other(struct {
        fn apply(evaluator: *Evaluator, left: Value, right: Value) Error!Value {
            return .from_bool(try comparison.contains(evaluator, right, left) == wanted);
        }
    }.apply);
}

pub const handlers = struct {
    pub const add: Handler = &Arithmetic(.add, .register, add_small).handle;
    pub const subtract: Handler = &Arithmetic(.subtract, .register, subtract_small).handle;
    pub const multiply: Handler = &Arithmetic(.multiply, .register, multiply_small).handle;
    pub const floor_divide: Handler = &Arithmetic(.floor_divide, .register, floor_divide_small).handle;
    pub const modulo: Handler = &Arithmetic(.modulo, .register, modulo_small).handle;
    pub const bit_and: Handler = &Arithmetic(.bit_and, .register, bit_and_small).handle;
    pub const bit_or: Handler = &Arithmetic(.bit_or, .register, bit_or_small).handle;
    pub const bit_xor: Handler = &Arithmetic(.bit_xor, .register, bit_xor_small).handle;
    pub const add_constant: Handler = &Arithmetic(.add, .constant, add_small).handle;
    pub const subtract_constant: Handler = &Arithmetic(.subtract, .constant, subtract_small).handle;
    pub const multiply_constant: Handler = &Arithmetic(.multiply, .constant, multiply_small).handle;
    pub const floor_divide_constant: Handler = &Arithmetic(.floor_divide, .constant, floor_divide_small).handle;
    pub const modulo_constant: Handler = &Arithmetic(.modulo, .constant, modulo_small).handle;

    pub const divide = calculate(.divide);
    pub const shift_left = calculate(.shift_left);
    pub const shift_right = calculate(.shift_right);

    pub fn add_in_place(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const left = registers[ip[0].b];
        const right = registers[ip[0].c];
        if (Value.are_small(left, right)) if (add_small(left, right)) |sum| {
            registers[ip[0].a] = sum;
            return dispatch.go(ip + 1, registers, constants, evaluator);
        };
        return dispatch.leave_to(add_other_in_place, ip, registers, constants, evaluator);
    }
    pub const subtract_in_place = change(.subtract);
    pub const bit_and_in_place = change(.bit_and);
    pub const bit_or_in_place = change(.bit_or);
    pub const bit_xor_in_place = change(.bit_xor);

    pub const negate: Handler = &Unary(operators.negate).handle;
    pub const plus: Handler = &Unary(operators.plus).handle;
    pub const invert: Handler = &Unary(operators.invert).handle;
    pub const not: Handler = &Unary(not_value).handle;

    pub const equal: Handler = &equality(true).handle;
    pub const not_equal: Handler = &equality(false).handle;
    pub const less: Handler = &order(.less).handle;
    pub const less_or_equal: Handler = &order(.less_or_equal).handle;
    pub const greater: Handler = &order(.greater).handle;
    pub const greater_or_equal: Handler = &order(.greater_or_equal).handle;
    pub const in: Handler = &membership(true).handle;
    pub const not_in: Handler = &membership(false).handle;
};

fn add_other_in_place(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
    return dispatch.finish(operators.change(evaluator, .add, registers[ip[0].b], registers[ip[0].c]), ip, registers, constants, evaluator);
}
