//! The gamma function, for floats of 64 bits. `exponential.zig` says why it uses floats of 128 bits.
const std = @import("std");
const circular = @import("circular.zig");
const exponential = @import("exponential.zig");

const inf = std.math.inf(f64);
const nan = std.math.nan(f64);
const pi: f128 = std.math.pi;
/// ln(2π) / 2.
const ln_2_pi_half: f128 = 0.91893853320467274178032973640561763986140;

/// The gamma function is above every `f64` from here on.
const argument_max = 172;
/// Below this, the result is nearer to zero than every `f64`.
const argument_min = -185;
/// Stirling's series is exact enough from here on.
const series_min = 32;

/// B(2k) / (2k * (2k - 1)), where B(n) is the Bernoulli number, for k from 1.
const stirling_terms = [_]f128{
    1.0 / 12.0,
    -1.0 / 360.0,
    1.0 / 1260.0,
    -1.0 / 1680.0,
    1.0 / 1188.0,
    -691.0 / 360360.0,
    1.0 / 156.0,
    -3617.0 / 122400.0,
    43867.0 / 244188.0,
    -174611.0 / 125400.0,
    77683.0 / 5796.0,
    -236364091.0 / 1506960.0,
};

pub fn gamma(x: f64) f64 {
    if (std.math.isNan(x) or x == -inf) return nan;
    if (x == 0) return std.math.copysign(inf, x);
    if (x >= argument_max) return inf;
    if (x > 0) return @floatCast(gamma_positive(x));
    if (@trunc(x) == x) return nan;
    if (x < argument_min) return if (@rem(x, 2) < -1) 0.0 else -0.0;
    // Γ(x) * Γ(1 - x) = π / sin(πx), and Γ(1 - x) = -x * Γ(-x).
    return @floatCast(pi / (circular.sine_of_pi(x) * -x * gamma_positive(-x)));
}

/// The gamma function of a number above zero.
fn gamma_positive(x: f128) f128 {
    std.debug.assert(x > 0 and x <= -argument_min);
    // Γ(x) = Γ(x + n) / (x * (x + 1) * ... * (x + n - 1)).
    var product: f128 = 1;
    var raised = x;
    while (raised < series_min) : (raised += 1) product *= raised;
    const inverse = 1 / raised;
    const correction = inverse * exponential.sum_series(&stirling_terms, inverse * inverse);
    const logarithm = (raised - 0.5) * exponential.log_wide(raised) - raised + ln_2_pi_half + correction;
    return exponential.exp_wide(logarithm) / product;
}
