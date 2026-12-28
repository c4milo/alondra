//! What `range` gives: numbers that the value computes when a file asks for them.
const std = @import("std");
const evaluator_module = @import("../run/evaluator.zig");
const integer = @import("integer.zig");
const object = @import("object.zig");
const value_module = @import("value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Value = value_module.Value;

/// `range(stop)`, `range(start, stop)` or `range(start, stop, step)`.
pub fn from_arguments(evaluator: *Evaluator, arguments: []const Value) Error!object.Range {
    std.debug.assert(arguments.len >= 1 and arguments.len <= 3);
    const first = try bound(evaluator, arguments[0]);
    if (arguments.len == 1) return create(0, first, 1);
    const stop = try bound(evaluator, arguments[1]);
    if (arguments.len == 2) return create(first, stop, 1);
    const step = try bound(evaluator, arguments[2]);
    if (step == 0) return evaluator.fail("range: step argument must not be zero", .{});
    return create(first, stop, step);
}

fn bound(evaluator: *Evaluator, value: Value) Error!i64 {
    if (value.is_small()) return value.small();
    if (value.kind() != .integer) return evaluator.fail("range: got {s}, want int", .{value.type_name()});
    return integer.to_i64(value) orelse evaluator.fail("range: a bound has more than 64 bits", .{});
}

fn create(start: i64, stop: i64, step: i64) object.Range {
    return .{ .start = start, .stop = stop, .step = step, .len = count(start, stop, step) };
}

fn count(start: i64, stop: i64, step: i64) i64 {
    std.debug.assert(step != 0);
    const distance = if (step > 0) @as(i128, stop) - start else @as(i128, start) - stop;
    if (distance <= 0) return 0;
    const numbers = @divFloor(distance - 1, @as(i128, @intCast(@abs(step)))) + 1;
    return @intCast(@min(numbers, std.math.maxInt(i64)));
}

/// The numbers at the positions from `from` on, `len` of them, each `stride` after the one before.
pub fn slice(range: *const object.Range, from: i64, len: i64, stride: i64) object.Range {
    const step = range.step *| stride;
    // One past the last position can lie outside the range, so the start is computed and not looked up.
    const start = if (len == 0) range.start +| from *| range.step else range.at(from);
    return .{ .start = start, .stop = start +| len *| step, .step = step, .len = len };
}

test "the length of a range" {
    try std.testing.expectEqual(@as(i64, 4), count(0, 10, 3));
    try std.testing.expectEqual(@as(i64, 4), count(10, 0, -3));
    try std.testing.expectEqual(@as(i64, 0), count(3, 3, 1));
    try std.testing.expectEqual(@as(i64, 3), count(std.math.minInt(i64), std.math.maxInt(i64), std.math.maxInt(i64)));
}
