//! Integers of any size. An integer of up to 63 bits is in the value itself, and only a longer one is an object.
//!
//! The fast paths for two small integers are in `run/`. The functions here take every integer.
const std = @import("std");
const evaluator_module = @import("../run/evaluator.zig");
const heap_module = @import("heap.zig");
const limits = @import("../limits.zig");
const object = @import("object.zig");
const value_module = @import("value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Const = std.math.big.int.Const;
const Limb = std.math.big.Limb;
const Mutable = std.math.big.int.Mutable;
const Value = value_module.Value;

const limb_bits = @bitSizeOf(Limb);
const limbs_max = limits.integer_bits_max / limb_bits;
/// The limbs, or the pairs of limbs, that count as one step.
const step_limbs = 64;
/// 2^63, the first float above the integers of an `i64`.
const float_i64_end: f64 = 9223372036854775808.0;

comptime {
    if (limb_bits != 64) @compileError("alondra needs a target of 64 bits");
}

/// An operand as a sign and limbs. The limbs of a small one are in `storage`.
pub const Operand = struct {
    storage: [1]Limb = undefined,

    pub fn read(operand: *Operand, value: Value) Const {
        if (value.as(object.Integer)) |integer| return integer.to_const();
        const small = value.small();
        operand.storage[0] = @abs(small);
        return .{ .limbs = &operand.storage, .positive = small >= 0 };
    }
};

pub fn from_i64(heap: *heap_module.Heap, number: i64) heap_module.Heap.Error!Value {
    if (number >= Value.small_min and number <= Value.small_max) return .from_small(number);
    const integer = try heap.create(object.Integer, @sizeOf(Limb), .{ .is_negative = number < 0, .len = 1 });
    integer.limbs()[0] = @abs(number);
    return .from_object(integer);
}

pub fn from_u64(heap: *heap_module.Heap, number: u64) heap_module.Heap.Error!Value {
    if (number <= @as(u64, @intCast(Value.small_max))) return .from_small(@intCast(number));
    const integer = try heap.create(object.Integer, @sizeOf(Limb), .{ .is_negative = false, .len = 1 });
    integer.limbs()[0] = number;
    return .from_object(integer);
}

/// The integer as an `i64`, or null when it does not fit.
pub fn to_i64(value: Value) ?i64 {
    if (value.is_small()) return value.small();
    const integer = value.as(object.Integer) orelse return null;
    return integer.to_const().toInt(i64) catch null;
}

/// Counts the limbs that an operation works on, or the pairs of limbs when it multiplies, divides or converts digits.
/// An integer of a few hundred bits takes no steps.
pub inline fn spend_limbs(evaluator: *Evaluator, count: usize) Error!void {
    if (count >= step_limbs) try evaluator.spend(count / step_limbs);
}

/// Room for a result of up to `len` limbs at the end of the heap. `finish` gives back what the result does not
/// need.
const Result = struct {
    integer: *object.Integer,
    mutable: Mutable,

    fn init(evaluator: *Evaluator, len: usize) Error!Result {
        try spend_limbs(evaluator, len);
        return init_uncounted(evaluator, len);
    }

    fn init_uncounted(evaluator: *Evaluator, len: usize) Error!Result {
        if (len > 2 * limbs_max + 2) return too_large(evaluator);
        const integer = try evaluator.heap.create(object.Integer, len * @sizeOf(Limb), .{ .is_negative = false, .len = @intCast(len) });
        return .{ .integer = integer, .mutable = .{ .limbs = integer.limbs(), .len = 1, .positive = true } };
    }

    fn finish(result: Result, evaluator: *Evaluator) Error!Value {
        const number = result.mutable.toConst();
        const integer = result.integer;
        if (number.toInt(i64)) |small| {
            if (small >= Value.small_min and small <= Value.small_max) {
                evaluator.heap.shrink(@intFromPtr(integer));
                return .from_small(small);
            }
        } else |_| {}
        if (number.bitCountAbs() > limits.integer_bits_max) return too_large(evaluator);
        integer.len = @intCast(number.limbs.len);
        integer.is_negative = !number.positive;
        evaluator.heap.shrink(@intFromPtr(integer.limbs().ptr + integer.len));
        return .from_object(integer);
    }
};

fn too_large(evaluator: *Evaluator) Error {
    return evaluator.fail("the integer has more than {d} bits", .{limits.integer_bits_max});
}

pub const Operation = enum { add, subtract, multiply, bit_and, bit_or, bit_xor };

pub fn calculate(evaluator: *Evaluator, comptime operation: Operation, left: Value, right: Value) Error!Value {
    var left_operand: Operand = .{};
    var right_operand: Operand = .{};
    const a = left_operand.read(left);
    const b = right_operand.read(right);
    const longest = @max(a.limbs.len, b.limbs.len);
    if (operation == .multiply) try spend_limbs(evaluator, a.limbs.len * b.limbs.len);
    var result: Result = try .init(evaluator, if (operation == .multiply) a.limbs.len + b.limbs.len + 1 else longest + 1);
    switch (operation) {
        .add => result.mutable.add(a, b),
        .subtract => result.mutable.sub(a, b),
        .multiply => result.mutable.mulNoAlias(a, b, null),
        .bit_and => result.mutable.bitAnd(a, b),
        .bit_or => bit_or(&result.mutable, a, b),
        .bit_xor => result.mutable.bitXor(a, b),
    }
    return result.finish(evaluator);
}

/// The base that a letter after a leading zero stands for, as in `0x1f`.
pub fn base_of_prefix(letter: u8) ?u8 {
    return switch (std.ascii.toLower(letter)) {
        'x' => 16,
        'o' => 8,
        'b' => 2,
        else => null,
    };
}

/// Zig 0.16's `bitOr` leaves limbs of the result unwritten when one operand is negative and longer than the
/// other. So the result starts as a copy of the longer operand.
fn bit_or(result: *Mutable, a: Const, b: Const) void {
    const longer, const shorter = if (a.limbs.len >= b.limbs.len) .{ a, b } else .{ b, a };
    result.copy(longer);
    result.bitOr(result.toConst(), shorter);
}

pub const Division = struct { quotient: Value, remainder: Value };

/// The quotient, rounded down, and its remainder, which has the sign of the divisor.
pub fn divide_floor(evaluator: *Evaluator, left: Value, right: Value) Error!Division {
    if (right == comptime Value.from_small(0)) return evaluator.fail("integer division by zero", .{});
    if (left.is_small() and right.is_small()) return divide_small(evaluator, left.small(), right.small());
    var left_operand: Operand = .{};
    var right_operand: Operand = .{};
    const a = left_operand.read(left);
    const b = right_operand.read(right);
    // Each limb of the quotient takes one pass over the divisor.
    try spend_limbs(evaluator, (a.limbs.len -| b.limbs.len + 1) * b.limbs.len);
    const mark = evaluator.heap.scratch_start;
    defer evaluator.heap.release_scratch(mark);
    const working = try evaluator.heap.allocate_scratch(Limb, std.math.big.int.calcDivLimbsBufferLen(a.limbs.len, b.limbs.len));
    const rest = try evaluator.heap.allocate_scratch(Limb, b.limbs.len + 1);
    var result: Result = try .init(evaluator, a.limbs.len + 2);
    var remainder: Mutable = .{ .limbs = rest, .len = 1, .positive = true };
    result.mutable.divFloor(&remainder, a, b, working);
    const quotient = try result.finish(evaluator);
    return .{ .quotient = quotient, .remainder = try from_const(evaluator, remainder.toConst()) };
}

fn divide_small(evaluator: *Evaluator, left: i64, right: i64) Error!Division {
    // The one quotient of two small integers that is not small is min / -1, which an i64 holds.
    return .{
        .quotient = try from_i64(&evaluator.heap, @divFloor(left, right)),
        .remainder = .from_small(@mod(left, right)),
    };
}

pub fn from_const(evaluator: *Evaluator, number: Const) Error!Value {
    var result: Result = try .init(evaluator, number.limbs.len);
    result.mutable.copy(number);
    return result.finish(evaluator);
}

pub fn negate(evaluator: *Evaluator, value: Value) Error!Value {
    if (value.is_small()) return from_i64(&evaluator.heap, -value.small());
    return from_const(evaluator, value.cast(object.Integer).to_const().negate());
}

/// `~value`, which is `-value - 1`.
pub fn invert(evaluator: *Evaluator, value: Value) Error!Value {
    if (value.is_small()) return .from_small(~value.small());
    return calculate(evaluator, .subtract, try negate(evaluator, value), .from_small(1));
}

pub fn shift_left(evaluator: *Evaluator, value: Value, count: Value) Error!Value {
    const bits = try shift_count(evaluator, count);
    if (bits > limits.shift_max) return evaluator.fail("shift count too large: {d}", .{bits});
    var operand: Operand = .{};
    const number = operand.read(value);
    var result: Result = try .init(evaluator, number.limbs.len + bits / limb_bits + 1);
    result.mutable.shiftLeft(number, bits);
    return result.finish(evaluator);
}

pub fn shift_right(evaluator: *Evaluator, value: Value, count: Value) Error!Value {
    const bits = try shift_count(evaluator, count);
    if (value.is_small()) return .from_small(value.small() >> @intCast(@min(bits, 63)));
    const number = value.cast(object.Integer).to_const();
    var result: Result = try .init(evaluator, number.limbs.len + 1);
    result.mutable.shiftRight(number, bits);
    return result.finish(evaluator);
}

fn shift_count(evaluator: *Evaluator, count: Value) Error!usize {
    const bits = to_i64(count) orelse return evaluator.fail("shift count too large", .{});
    if (bits < 0) return evaluator.fail("negative shift count: {d}", .{bits});
    return @intCast(bits);
}

pub fn order(left: Value, right: Value) std.math.Order {
    if (Value.are_small(left, right)) return std.math.order(left.small(), right.small());
    var left_operand: Operand = .{};
    var right_operand: Operand = .{};
    return left_operand.read(left).order(right_operand.read(right));
}

/// The float nearest to the integer. An integer beyond every float gives an infinity.
pub fn to_f64_nearest(value: Value) f64 {
    if (value.is_small()) return @floatFromInt(value.small());
    const float, _ = value.cast(object.Integer).to_const().toFloat(f64, .nearest_even);
    return float;
}

/// The small integer that the float equals, or null.
pub fn small_from_f64(number: f64) ?Value {
    if (!(number >= -float_i64_end / 2 and number < float_i64_end / 2)) return null;
    const whole: i64 = @trunc(number);
    if (@as(f64, @floatFromInt(whole)) != number) return null;
    return .from_small(whole);
}

/// The integer left when the fraction of a finite float is cut.
pub fn from_f64_truncated(evaluator: *Evaluator, number: f64) Error!Value {
    std.debug.assert(std.math.isFinite(number));
    if (small_from_f64(@trunc(number))) |small| return small;
    var result: Result = try .init(evaluator, std.math.big.int.calcLimbLen(std.math.floatMax(f64)) + 1);
    _ = result.mutable.setFloat(number, .trunc);
    return result.finish(evaluator);
}

/// The order of an integer and a float that is not NaN. It is exact: neither of them is rounded.
pub fn order_f64(value: Value, number: f64) std.math.Order {
    std.debug.assert(!std.math.isNan(number));
    if (std.math.isInf(number)) return if (number > 0) .lt else .gt;
    const whole = @trunc(number);
    const by_whole = order_f64_whole(value, whole);
    if (by_whole != .eq) return by_whole;
    // The integer equals the whole part, so the fraction decides.
    return std.math.order(whole, number);
}

fn order_f64_whole(value: Value, whole: f64) std.math.Order {
    if (small_from_f64(whole)) |small| return order(value, small);
    // The magnitude is at least 2^62, so the float has no fraction and has 1,024 bits or fewer.
    var limbs: [1024 / limb_bits + 1]Limb = undefined;
    var mutable: Mutable = .{ .limbs = &limbs, .len = 1, .positive = true };
    _ = mutable.setFloat(whole, .trunc);
    var operand: Operand = .{};
    return operand.read(value).order(mutable.toConst());
}

/// Reads digits of `base`, with no sign, no prefix and no underscore. Null when `digits` holds another
/// character, or none.
pub fn parse(evaluator: *Evaluator, digits: []const u8, base: u8, is_negative: bool) Error!?Value {
    std.debug.assert(base >= 2 and base <= 36);
    if (digits.len == 0) return null;
    try evaluator.spend_bytes(digits.len);
    for (digits) |digit| _ = std.fmt.charToDigit(digit, base) catch return null;
    if (std.fmt.parseInt(i62, digits, base)) |small| {
        return .from_small(if (is_negative) -@as(i64, small) else small);
    } else |_| {}
    if (digits.len > limits.integer_bits_max) return too_large(evaluator);
    // Zig calculates the limbs with a logarithm in floating point, which can differ between two computers. The steps
    // must not, so they come from the bits of a digit, rounded up.
    const limbs_len = digits.len * std.math.log2_int_ceil(u8, base) / limb_bits;
    var result: Result = try .init_uncounted(evaluator, std.math.big.int.calcSetStringLimbCount(base, digits.len));
    try spend_limbs(evaluator, limbs_len * limbs_len);
    result.mutable.setString(base, digits) catch unreachable;
    result.mutable.positive = !is_negative;
    return try result.finish(evaluator);
}
