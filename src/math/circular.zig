//! `sin`, `cos`, `tan` and their inverses, for floats of 64 bits. `exponential.zig` says why they use floats of 128 bits.
const std = @import("std");
const exponential = @import("exponential.zig");

const nan = std.math.nan(f64);
const pi: f128 = std.math.pi;

/// The bytes of 2/π after the point.
const two_over_pi: [160]u8 = blk: {
    const digits = "a2f9836e4e441529fc2757d1f534ddc0db6295993c439041fe5163abdebbc561b7246e3a424dd2e006492eea09d1921c" ++
        "fe1deb1cb129a73ee88235f52ebb4484e99c7026b45f7e413991d639835339f49c845f8bbdf9283b1ff897ffde05980f" ++
        "ef2f118b5a0a6d1f6d367ecf27cb09b74f463f669e5fea2d7527bac7ebe5f17b3d0739f78a5292ea6bfb5fb11f8d5d08" ++
        "56033046fc7b6babf0cfbc209af4361d";
    @setEvalBranchQuota(10_000);
    var bytes: [160]u8 = undefined;
    _ = std.fmt.hexToBytes(&bytes, digits) catch unreachable;
    break :blk bytes;
};
/// The part of 2/π that one reduction reads.
const window_bytes = 32;
/// The product of that part and a significand.
const Product = u320;

/// ±1/(2n + 1)! and ±1/(2n)!, for the series of the sine and the cosine. For angles up to π/4, the terms left out are
/// below 2^-106.
const sine_terms: [14]f128 = alternating_inverse_factorials(1);
const cosine_terms: [14]f128 = alternating_inverse_factorials(0);

fn alternating_inverse_factorials(comptime first: comptime_int) [14]f128 {
    comptime {
        var made: [14]f128 = undefined;
        var factorial = 1;
        for (&made, 0..) |*slot, i| {
            const n = 2 * i + first;
            if (n > 1) factorial *= n * (n - 1);
            slot.* = (if (i % 2 == 0) 1.0 else -1.0) / @as(comptime_float, factorial);
        }
        return made;
    }
}

/// The result of argument reduction: the quadrant, and a remainder between -π/4 and π/4.
const Reduced = struct { quadrant: u2, remainder: f128 };

/// Reduces a finite angle by the method of Payne and Hanek. It multiplies the significand, as an integer, by the bits of
/// 2/π that decide the quadrant and the remainder.
fn reduce(x: f64) Reduced {
    std.debug.assert(std.math.isFinite(x));
    if (@abs(x) < std.math.pi / 4.0) return .{ .quadrant = 0, .remainder = x };
    const bits: u64 = @bitCast(x);
    const exponent = @as(i32, @intCast(bits >> 52 & 0x7ff)) - 1075;
    const significand = bits & ((1 << 52) - 1) | 1 << 52;
    // The bytes before the window add only multiples of 2π.
    const skipped: usize = @intCast(@max(0, exponent - 2) >> 3);
    const window = std.mem.readInt(u256, two_over_pi[skipped..][0..window_bytes], .big);
    const product = @as(Product, window) * significand;
    // The bits of the product after the point.
    const fraction_bits: std.math.Log2Int(Product) = @intCast(8 * @as(i32, @intCast(window_bytes + skipped)) - exponent);
    const quadrant: u2 = @truncate(product >> fraction_bits);
    const one = @as(Product, 1) << fraction_bits;
    const fraction = product & (one - 1);
    const is_over = fraction >= one / 2;
    const distance = if (is_over) one - fraction else fraction;
    const rest = to_fraction(distance, fraction_bits) * (pi / 2);
    const signed: Reduced = .{ .quadrant = quadrant +% @intFromBool(is_over), .remainder = if (is_over) -rest else rest };
    return if (x < 0) .{ .quadrant = 0 -% signed.quadrant, .remainder = -signed.remainder } else signed;
}

/// `number / 2^bits`.
fn to_fraction(number: Product, bits: u32) f128 {
    // No `f64` but zero is a multiple of π/2.
    std.debug.assert(number != 0);
    const shift: std.math.Log2Int(Product) = @intCast(@clz(number));
    const top: u128 = @truncate((number << shift) >> (@bitSizeOf(Product) - 128));
    return std.math.ldexp(@as(f128, @floatFromInt(top)), @as(i32, @bitSizeOf(Product) - 128) - shift - @as(i32, @intCast(bits)));
}

/// The sine of an angle between -π/4 and π/4.
fn sine_near(angle: f128) f128 {
    return angle * exponential.sum_series(&sine_terms, angle * angle);
}

/// The cosine of an angle between -π/4 and π/4.
fn cosine_near(angle: f128) f128 {
    return exponential.sum_series(&cosine_terms, angle * angle);
}

/// The sine of the angle that is `more` quarter turns further.
fn sine_after(reduced: Reduced, more: u2) f128 {
    return switch (reduced.quadrant +% more) {
        0 => sine_near(reduced.remainder),
        1 => cosine_near(reduced.remainder),
        2 => -sine_near(reduced.remainder),
        3 => -cosine_near(reduced.remainder),
    };
}

const SineCosine = struct { sine: f128, cosine: f128 };

/// The sine and the cosine of a finite angle.
fn sine_cosine(x: f64) SineCosine {
    const reduced = reduce(x);
    // The cosine is the sine of the angle one quarter turn further.
    return .{ .sine = sine_after(reduced, 0), .cosine = sine_after(reduced, 1) };
}

pub fn sin(x: f64) f64 {
    return if (std.math.isFinite(x)) @floatCast(sine_after(reduce(x), 0)) else nan;
}

pub fn cos(x: f64) f64 {
    return if (std.math.isFinite(x)) @floatCast(sine_after(reduce(x), 1)) else nan;
}

pub fn tan(x: f64) f64 {
    if (!std.math.isFinite(x)) return nan;
    const both = sine_cosine(x);
    return @floatCast(both.sine / both.cosine);
}

/// The sine of π * x, for a finite x.
pub fn sine_of_pi(x: f64) f128 {
    // `@rem` is exact, so the only error comes from the multiplication by π.
    const rest: f128 = @rem(x, 2);
    const folded = if (@abs(rest) > 1) rest - std.math.copysign(@as(f128, 2), rest) else rest;
    const near = if (@abs(folded) > 0.5) std.math.copysign(@as(f128, 1), folded) - folded else folded;
    // The series is accurate only up to π/4, so this uses sin(2a) = 2 * sin(a) * cos(a).
    const angle = near * pi / 2;
    return 2 * sine_near(angle) * cosine_near(angle);
}

/// The angle of the point (x, y), for finite coordinates that are not both zero.
fn angle_of(y: f128, x: f128) f64 {
    // The first angle is approximate. Its error is so small that it equals its own sine.
    const first = std.math.atan2(@as(f64, @floatCast(y)), @as(f64, @floatCast(x)));
    const both = sine_cosine(first);
    return @floatCast(first + (y * both.cosine - x * both.sine) / (x * both.cosine + y * both.sine));
}

pub fn atan2(y: f64, x: f64) f64 {
    if (std.math.isNan(x) or std.math.isNan(y)) return nan;
    const is_special = x == 0 or y == 0 or std.math.isInf(x) or std.math.isInf(y);
    return if (is_special) std.math.atan2(y, x) else angle_of(y, x);
}

pub fn atan(x: f64) f64 {
    return atan2(x, 1);
}

pub fn asin(x: f64) f64 {
    if (!(@abs(x) <= 1)) return nan;
    if (x == 0) return x;
    return angle_of(x, cofunction(x));
}

pub fn acos(x: f64) f64 {
    if (!(@abs(x) <= 1)) return nan;
    if (x == 1) return 0;
    return angle_of(cofunction(x), x);
}

/// √(1 - x²): the cosine of the angle whose sine is x, and the reverse.
fn cofunction(x: f128) f128 {
    return exponential.sqrt_wide((1 - x) * (1 + x));
}

pub fn to_degrees(x: f64) f64 {
    return @floatCast(@as(f128, x) * 180 / pi);
}

pub fn to_radians(x: f64) f64 {
    return @floatCast(x * pi / 180);
}
