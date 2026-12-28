//! The two remainders of a division of floats. Both are exact.
const std = @import("std");

const nan = std.math.nan(f64);

/// The remainder with the sign of x: `x - y * n`, where n is x / y without its fraction.
pub fn truncated(x: f64, y: f64) f64 {
    if (!is_defined(x, y)) return nan;
    return if (std.math.isInf(y)) x else @rem(x, @abs(y));
}

/// The remainder of IEEE 754: `x - y * n`, where n is the integer nearest to x / y, or the even one of two.
pub fn nearest(x: f64, y: f64) f64 {
    if (!is_defined(x, y)) return nan;
    if (std.math.isInf(y)) return x;
    const divisor = @abs(y);
    // Up to half of the largest float, twice the divisor is exact, and its remainder says whether n is even.
    const magnitude = if (divisor <= std.math.floatMax(f64) / 2) @rem(@abs(x), 2 * divisor) else @abs(x);
    const rest = subtract_nearest(magnitude, divisor);
    return if (std.math.signbit(x)) -rest else rest;
}

/// `magnitude - divisor * n` for the nearest n, which is 0, 1 or 2 here.
fn subtract_nearest(magnitude: f64, divisor: f64) f64 {
    // Each difference of two floats that are this near is exact.
    const twice = 2 * @as(f128, magnitude);
    if (twice <= divisor) return magnitude;
    if (twice >= 3 * @as(f128, divisor)) return (magnitude - divisor) - divisor;
    return magnitude - divisor;
}

fn is_defined(x: f64, y: f64) bool {
    return std.math.isFinite(x) and !std.math.isNan(y) and y != 0;
}
