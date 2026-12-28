//! Rounds a float to a few decimal digits, from its exact value.
const std = @import("std");

/// The digits that remain: one before the point and six after it.
const digits_len = 7;
const digits_end = std.math.pow(u64, 10, digits_len);
const fraction_bits = 53;

/// The digits as one number, and the exponent of ten of the first one.
pub const Rounded = struct {
    digits: u64,
    exponent: i32,

    /// Rounds to the nearest, and to even at a tie. `estimate` differs from the exponent of the number by at
    /// most one.
    pub fn round(number: f64, estimate: i32) Rounded {
        std.debug.assert(number > 0 and std.math.isFinite(number));
        for ([_]i32{ estimate, estimate - 1, estimate + 1 }) |exponent| {
            const doubled = scale_twice(number, exponent);
            const digits = doubled.number / 2;
            if (digits < digits_end / 10 or digits >= digits_end) continue;
            const is_half = doubled.number % 2 == 1;
            const is_up = is_half and (doubled.has_rest or digits % 2 == 1);
            if (is_up and digits + 1 == digits_end) return .{ .digits = digits_end / 10, .exponent = exponent + 1 };
            return .{ .digits = digits + @intFromBool(is_up), .exponent = exponent };
        }
        unreachable;
    }
};

/// Twice the number with `digits_len` digits before the point, cut to an integer. The last bit tells
/// whether the rest is at least a half, and `has_rest` whether more follows.
fn scale_twice(number: f64, exponent: i32) struct { number: u64, has_rest: bool } {
    const parts = std.math.frexp(number);
    var wide: Wide = .init(@intFromFloat(std.math.ldexp(parts.significand, fraction_bits)));
    // 10^n is 5^n * 2^n, so only the fives need a multiplication or a division.
    const tens = digits_len - 1 - exponent;
    const twos = parts.exponent - fraction_bits + tens + 1;
    if (tens > 0) for (0..@intCast(tens)) |_| wide.multiply(5);
    if (twos > 0) wide.shift_left(@intCast(twos));
    if (twos < 0) wide.shift_right(@intCast(-twos));
    if (tens < 0) for (0..@abs(tens)) |_| wide.divide(5);
    return .{ .number = wide.low(), .has_rest = wide.has_rest };
}

/// An integer that holds every float times the power of five that `scale_twice` needs.
const Wide = struct {
    words: [words_len]u64 = @splat(0),
    /// Whether a division or a shift dropped a bit.
    has_rest: bool = false,

    // The largest float has 1024 bits. The smallest needs 5^331 times 53 bits, which are 822.
    const words_len = 17;

    fn init(number: u64) Wide {
        var wide: Wide = .{};
        wide.words[0] = number;
        return wide;
    }

    fn multiply(wide: *Wide, factor: u64) void {
        var carry: u64 = 0;
        for (&wide.words) |*word| {
            const product = @as(u128, word.*) * factor + carry;
            word.* = @truncate(product);
            carry = @intCast(product >> 64);
        }
        std.debug.assert(carry == 0);
    }

    fn divide(wide: *Wide, divisor: u64) void {
        var rest: u64 = 0;
        for (0..words_len) |i| {
            const word = &wide.words[words_len - 1 - i];
            const dividend = @as(u128, rest) << 64 | word.*;
            word.* = @intCast(dividend / divisor);
            rest = @intCast(dividend % divisor);
        }
        if (rest != 0) wide.has_rest = true;
    }

    fn shift_left(wide: *Wide, count: usize) void {
        for (0..count / 32) |_| wide.multiply(1 << 32);
        wide.multiply(@as(u64, 1) << @intCast(count % 32));
    }

    fn shift_right(wide: *Wide, count: usize) void {
        for (0..count / 32) |_| wide.divide(1 << 32);
        wide.divide(@as(u64, 1) << @intCast(count % 32));
    }

    /// The number, or the largest `u64` when it needs more than one word. The caller refuses both that and a
    /// number with one digit too many.
    fn low(wide: *const Wide) u64 {
        for (wide.words[1..]) |word| {
            if (word != 0) return std.math.maxInt(u64);
        }
        return wide.words[0];
    }
};

test "a tie goes to the even digit, and a number next to it does not" {
    const Case = struct { f64, i32, u64, i32 };
    for ([_]Case{
        .{ 10000005, 7, 1000000, 7 },
        .{ 10000015, 7, 1000002, 7 },
        .{ 10000005.000000002, 7, 1000001, 7 },
        .{ 9999999.5, 7, 1000000, 7 },
        .{ std.math.floatTrueMin(f64), -323, 4940656, -324 },
        .{ std.math.floatMax(f64), 308, 1797693, 308 },
    }) |case| {
        const rounded: Rounded = .round(case[0], case[1]);
        try std.testing.expectEqual(case[2], rounded.digits);
        try std.testing.expectEqual(case[3], rounded.exponent);
    }
}
