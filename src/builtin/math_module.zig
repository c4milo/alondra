//! `math`: a struct with the functions and the constants of starlark-go's module of that name. The specification has no
//! such name, so a host gives it to its files with `evaluator.define("math", try alondra.create_math(&evaluator))`.
const std = @import("std");
const arguments_module = @import("../run/arguments.zig");
const circular = @import("../math/circular.zig");
const evaluator_module = @import("../run/evaluator.zig");
const exponential = @import("../math/exponential.zig");
const gamma_module = @import("../math/gamma.zig");
const heap_module = @import("../value/heap.zig");
const integer = @import("../value/integer.zig");
const interpolation = @import("interpolation.zig");
const message = @import("../run/message.zig");
const object = @import("../value/object.zig");
const operators = @import("../run/operators.zig");
const remainder_module = @import("../math/remainder.zig");
const signatures = @import("signatures.zig");
const structures = @import("structures.zig");
const value_module = @import("../value/value.zig");

const Arguments = arguments_module.Arguments;
const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Heap = heap_module.Heap;
const Value = value_module.Value;

const constants = [_]struct { []const u8, f64 }{ .{ "e", std.math.e }, .{ "pi", std.math.pi } };

const functions = struct {
    pub const acos = unary(circular.acos);
    pub const acosh = unary(exponential.acosh);
    pub const asin = unary(circular.asin);
    pub const asinh = unary(exponential.asinh);
    pub const atan = unary(circular.atan);
    pub const atan2 = binary(circular.atan2);
    pub const atanh = unary(exponential.atanh);
    pub const ceil = to_integer(round_up);
    pub const copysign = binary(copy_sign);
    pub const cos = unary(circular.cos);
    pub const cosh = unary(exponential.cosh);
    pub const degrees = unary(circular.to_degrees);
    pub const exp = unary(exponential.exp);
    pub const fabs = unary(magnitude);
    pub const floor = to_integer(round_down);
    pub const gamma = unary(gamma_module.gamma);
    pub const hypot = binary(exponential.hypot);
    pub const mod = binary(remainder_module.truncated);
    pub const pow = binary(exponential.pow);
    pub const radians = unary(circular.to_radians);
    pub const remainder = binary(remainder_module.nearest);
    pub const round = unary(round_half_away);
    pub const sin = unary(circular.sin);
    pub const sinh = unary(exponential.sinh);
    pub const sqrt = unary(square_root);
    pub const tan = unary(circular.tan);
    pub const tanh = unary(exponential.tanh);

    pub fn log(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 2);
        const x = try read_number(evaluator, arguments, 0);
        if (arguments.positional.len == 1) return evaluator.heap.new_float(exponential.log(x));
        const base = try read_number(evaluator, arguments, 1);
        if (base == 1) return evaluator.fail("{f}: division by zero", .{message.function("log")});
        return evaluator.heap.new_float(exponential.log_of_base(x, base));
    }
};

const objects = object.Builtin.init_all(functions, signatures.math);

pub fn create(evaluator: *Evaluator) Heap.Error!Value {
    var fields: [objects.len + constants.len]Value = undefined;
    var values: [objects.len + constants.len]Value = undefined;
    for (fields[0..objects.len], values[0..objects.len], &objects) |*field, *value, *builtin| {
        field.* = .from_object(try evaluator.intern(builtin.name()));
        value.* = .from_object(builtin);
    }
    for (fields[objects.len..], values[objects.len..], constants) |*field, *value, constant| {
        field.* = .from_object(try evaluator.intern(constant[0]));
        value.* = try evaluator.heap.new_float(constant[1]);
    }
    return structures.create(&evaluator.heap, &fields, &values);
}

fn unary(comptime function: fn (f64) f64) object.Builtin.Call {
    return struct {
        fn call(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
            try arguments.expect(evaluator, 1, 1);
            return evaluator.heap.new_float(function(try read_number(evaluator, arguments, 0)));
        }
    }.call;
}

fn binary(comptime function: fn (f64, f64) f64) object.Builtin.Call {
    return struct {
        fn call(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
            try arguments.expect(evaluator, 2, 2);
            const x = try read_number(evaluator, arguments, 0);
            const y = try read_number(evaluator, arguments, 1);
            return evaluator.heap.new_float(function(x, y));
        }
    }.call;
}

/// A function that rounds a float to an integer. It returns an integer argument unchanged.
fn to_integer(comptime round: fn (f64) f64) object.Builtin.Call {
    return struct {
        fn call(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
            try arguments.expect(evaluator, 1, 1);
            const argument = arguments.positional[0];
            if (argument.kind() == .integer) return argument;
            const number = try read_number(evaluator, arguments, 0);
            if (!std.math.isFinite(number)) {
                return evaluator.fail("{f}: cannot convert float {s} to integer", .{ message.function(arguments.name()), interpolation.name_of(number) });
            }
            return integer.from_f64_truncated(evaluator, round(number));
        }
    }.call;
}

fn read_number(evaluator: *Evaluator, arguments: *const Arguments, index: usize) Error!f64 {
    const argument = arguments.positional[index];
    if (argument.kind() != .integer and !argument.is_kind(.float)) return arguments.refuse_type(evaluator, index, "float or int");
    return operators.to_f64(evaluator, argument);
}

fn round_up(x: f64) f64 {
    return @ceil(x);
}

fn round_down(x: f64) f64 {
    return @floor(x);
}

/// The nearest integer, as a float. Of two that are as near, it is the one farther from zero.
fn round_half_away(x: f64) f64 {
    return @round(x);
}

fn magnitude(x: f64) f64 {
    return @abs(x);
}

fn square_root(x: f64) f64 {
    return @sqrt(x);
}

fn copy_sign(x: f64, sign: f64) f64 {
    // CPUs differ in the sign of the NaN that an operation such as `inf - inf` makes.
    return if (std.math.isNan(sign)) @abs(x) else std.math.copysign(x, sign);
}
