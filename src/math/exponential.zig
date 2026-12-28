//! `exp`, `log` and the functions made from them, for floats of 64 bits.
//!
//! The math library of each system (libm) rounds the last digit in its own way. So the files of `src/math/` do not call
//! it. They calculate with floats of 128 bits, whose operations IEEE 754 defines exactly, and round once at the end. The error before that is far
//! below the last bit of a result, so the result is nearly always the float nearest to the exact value.
//!
//! A function with an argument of 128 bits returns an unrounded result, which another function can use.
const std = @import("std");

const inf = std.math.inf(f64);
const nan = std.math.nan(f64);

const ln_2: f128 = std.math.ln2;
/// The largest argument of `exp_wide`. Its result is far above every `f64`, and that of its negative far below.
const exponent_max: f128 = 2000;
/// Below this, the next term of the series of `sinh`, `tanh`, `asinh` and `atanh`, which is x³/3 or less, does not
/// change an `f64`.
const linear_max = 0x1p-28;
/// The largest exponent that `pow` calculates with products. A power that lies in the middle between two floats has 54
/// bits, so its exponent is 34 or less.
const multiplied_power_max = 64;

/// 1/n!, for the series of `exp_wide`. For its arguments, up to ln(2)/2, the terms left out are below 2^-113.
const inverse_factorials: [25]f128 = blk: {
    var made: [25]f128 = undefined;
    var factorial = 1;
    for (&made, 0..) |*slot, n| {
        if (n > 0) factorial *= n;
        slot.* = 1.0 / @as(comptime_float, factorial);
    }
    break :blk made;
};

/// 1/(2n + 1), for the series of `log_wide`. For its arguments, up to 0.0295, the terms left out are below 2^-113.
const inverse_odds: [24]f128 = blk: {
    var made: [24]f128 = undefined;
    for (&made, 0..) |*slot, n| slot.* = 1.0 / @as(comptime_float, 2 * n + 1);
    break :blk made;
};

/// The sum of `coefficients[n] * x^n`.
pub fn sum_series(coefficients: []const f128, x: f128) f128 {
    var sum: f128 = 0;
    var n = coefficients.len;
    while (n > 0) : (n -= 1) sum = sum * x + coefficients[n - 1];
    return sum;
}

pub fn exp_wide(x: f128) f128 {
    const bounded = @max(-exponent_max, @min(exponent_max, x));
    // e^x = 2^k * e^(x - k * ln(2)).
    const k: i32 = @round(@as(f64, @floatCast(bounded)) / std.math.ln2);
    return std.math.ldexp(sum_series(&inverse_factorials, bounded - @as(f128, @floatFromInt(k)) * ln_2), k);
}

/// The natural logarithm of a finite number above zero.
pub fn log_wide(x: f128) f128 {
    std.debug.assert(x > 0 and std.math.isFinite(x));
    // x = 2^k * m, with m from √½ to √2. The significand of `frexp` starts at ½.
    const parts = std.math.frexp(x);
    const is_low = parts.significand < std.math.sqrt1_2;
    const m = if (is_low) 2 * parts.significand else parts.significand;
    const k: f128 = @floatFromInt(parts.exponent - @intFromBool(is_low));
    const s = (m - 1) / (m + 1);
    return k * ln_2 + 2 * s * sum_series(&inverse_odds, s * s);
}

/// The square root of a finite number that is not negative.
pub fn sqrt_wide(x: f128) f128 {
    std.debug.assert(x >= 0 and std.math.isFinite(x));
    if (x == 0) return 0;
    // An `f64` cannot hold every `f128`, so an even power of two stays outside.
    const parts = std.math.frexp(x);
    const half = @divFloor(parts.exponent, 2);
    const m = std.math.ldexp(parts.significand, parts.exponent - 2 * half);
    // One step of Newton's method doubles the 53 right bits of the first root.
    const root: f128 = @sqrt(@as(f64, @floatCast(m)));
    return std.math.ldexp((root + m / root) / 2, half);
}

pub fn exp(x: f64) f64 {
    if (std.math.isNan(x)) return nan;
    return @floatCast(exp_wide(x));
}

pub fn log(x: f64) f64 {
    if (x == 0) return -inf;
    if (!(x > 0)) return nan;
    if (x == inf) return inf;
    return @floatCast(log_wide(x));
}

/// The logarithm of x for another base, which is not 1.
pub fn log_of_base(x: f64, base: f64) f64 {
    std.debug.assert(base != 1);
    const is_usual = x > 0 and x != inf and base > 0 and base != inf;
    if (!is_usual) return log(x) / log(base);
    return @floatCast(log_wide(x) / log_wide(base));
}

pub fn pow(x: f64, y: f64) f64 {
    if (y == 0 or x == 1) return 1;
    if (std.math.isNan(x) or std.math.isNan(y)) return nan;
    if (std.math.isInf(y)) return pow_infinite(@abs(x), y > 0);
    const is_whole = @trunc(y) == y;
    if (x < 0 and !is_whole and x != -inf) return nan;
    const is_negative = std.math.signbit(x) and is_whole and @rem(y, 2) != 0;
    const magnitude = pow_positive(@abs(x), y);
    return if (is_negative) -magnitude else magnitude;
}

/// x to the power of an infinity, for x of zero or more.
fn pow_infinite(x: f64, is_positive: bool) f64 {
    if (x == 1) return 1;
    return if ((x > 1) == is_positive) inf else 0;
}

/// x to the power y, for x from zero to infinity and a finite y that is not zero.
fn pow_positive(x: f64, y: f64) f64 {
    if (x == 0 or x == inf) return if ((x == 0) == (y > 0)) 0 else inf;
    const is_short = @trunc(y) == y and @abs(y) <= multiplied_power_max;
    return @floatCast(if (is_short) multiply_power(x, @trunc(y)) else exp_wide(y * log_wide(x)));
}

/// x to the power of a small integer. The products are exact as long as they fit, so this also rounds a result such as
/// 40²³ right, which lies in the middle between two floats.
fn multiply_power(x: f128, y: i32) f128 {
    var product: f128 = 1;
    var square = x;
    var rest = @abs(y);
    while (rest > 0) : (rest /= 2) {
        if (rest % 2 == 1) product *= square;
        square *= square;
    }
    return if (y < 0) 1 / product else product;
}

pub fn hypot(x: f64, y: f64) f64 {
    if (std.math.isInf(x) or std.math.isInf(y)) return inf;
    if (std.math.isNan(x) or std.math.isNan(y)) return nan;
    // The square of each `f64` is an exact `f128`.
    return @floatCast(sqrt_wide(@as(f128, x) * x + @as(f128, y) * y));
}

pub fn sinh(x: f64) f64 {
    if (std.math.isNan(x)) return nan;
    if (@abs(x) < linear_max) return x;
    const grown = exp_wide(x);
    return @floatCast((grown - 1 / grown) / 2);
}

pub fn cosh(x: f64) f64 {
    if (std.math.isNan(x)) return nan;
    const grown = exp_wide(x);
    return @floatCast((grown + 1 / grown) / 2);
}

pub fn tanh(x: f64) f64 {
    if (std.math.isNan(x)) return nan;
    if (@abs(x) < linear_max) return x;
    const grown = exp_wide(x);
    const shrunk = 1 / grown;
    return @floatCast((grown - shrunk) / (grown + shrunk));
}

pub fn asinh(x: f64) f64 {
    if (!std.math.isFinite(x) or @abs(x) < linear_max) return x;
    const wide: f128 = @abs(x);
    return std.math.copysign(@as(f64, @floatCast(log_wide(wide + sqrt_wide(wide * wide + 1)))), x);
}

pub fn acosh(x: f64) f64 {
    if (!(x >= 1)) return nan;
    if (x == inf) return inf;
    const wide: f128 = x;
    return @floatCast(log_wide(wide + sqrt_wide(wide * wide - 1)));
}

pub fn atanh(x: f64) f64 {
    if (!(@abs(x) <= 1)) return nan;
    if (@abs(x) == 1) return std.math.copysign(inf, x);
    if (@abs(x) < linear_max) return x;
    const wide: f128 = x;
    return @floatCast(log_wide((1 + wide) / (1 - wide)) / 2);
}
