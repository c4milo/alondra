//! The handlers of the operators. Each one does two small integers itself, and leaves other values to
//! `operators.zig`.
const std = @import("std");
const comparison = @import("../value/comparison.zig");
const dispatch = @import("dispatch.zig");
const evaluator_module = @import("evaluator.zig");
const instruction_module = @import("../compile/instruction.zig");
const operators = @import("operators.zig");
const small_integers = @import("small_integers.zig");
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
    pub const add: Handler = &Arithmetic(.add, .register, small_integers.add).handle;
    pub const subtract: Handler = &Arithmetic(.subtract, .register, small_integers.subtract).handle;
    pub const multiply: Handler = &Arithmetic(.multiply, .register, small_integers.multiply).handle;
    pub const floor_divide: Handler = &Arithmetic(.floor_divide, .register, small_integers.floor_divide).handle;
    pub const modulo: Handler = &Arithmetic(.modulo, .register, small_integers.modulo).handle;
    pub const bit_and: Handler = &Arithmetic(.bit_and, .register, small_integers.bit_and).handle;
    pub const bit_or: Handler = &Arithmetic(.bit_or, .register, small_integers.bit_or).handle;
    pub const bit_xor: Handler = &Arithmetic(.bit_xor, .register, small_integers.bit_xor).handle;
    pub const add_constant: Handler = &Arithmetic(.add, .constant, small_integers.add).handle;
    pub const subtract_constant: Handler = &Arithmetic(.subtract, .constant, small_integers.subtract).handle;
    pub const multiply_constant: Handler = &Arithmetic(.multiply, .constant, small_integers.multiply).handle;
    pub const floor_divide_constant: Handler = &Arithmetic(.floor_divide, .constant, small_integers.floor_divide).handle;
    pub const modulo_constant: Handler = &Arithmetic(.modulo, .constant, small_integers.modulo).handle;

    pub const divide = calculate(.divide);
    pub const shift_left = calculate(.shift_left);
    pub const shift_right = calculate(.shift_right);

    pub fn add_in_place(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const left = registers[ip[0].b];
        const right = registers[ip[0].c];
        if (Value.are_small(left, right)) if (small_integers.add(left, right)) |sum| {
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
