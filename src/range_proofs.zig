//! The proofs of the numbers of a range (`zig build prove -Dsapo`).
//!
//! The division and the product of 64-bit numbers are too hard for the solver. So the bounds lie near one place,
//! at zero or at one end of the integers of an `i64`, and the step is small.
const std = @import("std");
const object = @import("value/object.zig");
const range_module = @import("value/range.zig");
const sapo = @import("sapo");

/// The distance from the place, and the step.
const Near = i10;

const options: sapo.Options = .{ .solver = .kissat };

/// No number of a range overflows, and each one lies between the bounds.
fn check(place: i64) void {
    const start = place + sapo.any(Near);
    const stop = place + sapo.any(Near);
    const step: i64 = sapo.any(Near);
    sapo.assume(step != 0);
    const range: object.Range = .{ .start = start, .stop = stop, .step = step, .len = range_module.count(start, stop, step) };
    const index = sapo.any(i64);
    sapo.assume(index >= 0 and index < range.len);
    const number = range.at(index);
    const is_inside = if (step > 0) number >= start and number < stop else number <= start and number > stop;
    sapo.assert(is_inside, "the number lies between the bounds");
}

pub fn proof_each_number_near_zero_lies_in_its_range() void {
    check(0);
}
pub const proof_each_number_near_zero_lies_in_its_range_options = options;

pub fn proof_each_number_near_the_lowest_lies_in_its_range() void {
    check(std.math.minInt(i64) - std.math.minInt(Near));
}
pub const proof_each_number_near_the_lowest_lies_in_its_range_options = options;

pub fn proof_each_number_near_the_highest_lies_in_its_range() void {
    check(std.math.maxInt(i64) - std.math.maxInt(Near));
}
pub const proof_each_number_near_the_highest_lies_in_its_range_options = options;
