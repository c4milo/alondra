//! The operators on the words of two small integers, for the handlers of `dispatch_operators.zig` and
//! `dispatch_jumps.zig`. An operator gives null when its fast path does not cover the operands or the result.
const comparison = @import("../value/comparison.zig");
const value_module = @import("../value/value.zig");

const Value = value_module.Value;

// The word of a small integer n is 2n + 1. The sum of 2a + 1 and 2b is the word of a + b.

/// Whether the sum of two words has the sign of neither. It costs less than the flag of `@addWithOverflow`,
/// which Zig keeps in memory.
inline fn has_overflow(left: u64, right: u64, result: u64) bool {
    return @as(i64, @bitCast((left ^ result) & (right ^ result))) < 0;
}

pub inline fn add(left: Value, right: Value) ?Value {
    const addend = right.bits() - 1;
    const sum = left.bits() +% addend;
    return if (has_overflow(left.bits(), addend, sum)) null else @enumFromInt(sum);
}

pub inline fn subtract(left: Value, right: Value) ?Value {
    const subtrahend = right.bits() - 1;
    const difference = left.bits() -% subtrahend;
    const changed: i64 = @bitCast((left.bits() ^ subtrahend) & (left.bits() ^ difference));
    return if (changed < 0) null else @enumFromInt(difference);
}

pub inline fn multiply(left: Value, right: Value) ?Value {
    const product, const overflow = @mulWithOverflow(@as(i64, @bitCast(left.bits() - 1)), right.small());
    return if (overflow != 0) null else @enumFromInt(@as(u64, @bitCast(product)) | 1);
}

/// Whether the numbers divide as positive ones do. Then no result needs a correction.
inline fn is_plain_division(left: Value, right: Value) bool {
    return left.small() >= 0 and right.small() > 0;
}

pub inline fn floor_divide(left: Value, right: Value) ?Value {
    if (!is_plain_division(left, right)) return null;
    return .from_small(@intCast(@as(u64, @intCast(left.small())) / @as(u64, @intCast(right.small()))));
}

pub inline fn modulo(left: Value, right: Value) ?Value {
    if (!is_plain_division(left, right)) return null;
    return .from_small(@intCast(@as(u64, @intCast(left.small())) % @as(u64, @intCast(right.small()))));
}

pub inline fn bit_and(left: Value, right: Value) ?Value {
    return @enumFromInt(left.bits() & right.bits());
}

pub inline fn bit_or(left: Value, right: Value) ?Value {
    return @enumFromInt(left.bits() | right.bits());
}

pub inline fn bit_xor(left: Value, right: Value) ?Value {
    return @enumFromInt((left.bits() ^ right.bits()) | 1);
}

pub const Comparison = union(enum) { equality: bool, order: comparison.Operator };

/// Two words of small integers have the order of the integers.
pub inline fn compare(comptime wanted: Comparison, left: Value, right: Value) bool {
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
