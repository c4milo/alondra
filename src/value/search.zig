//! Finds a text in another one. The time of a search can grow with the product of both lengths, so a search for
//! a long text counts steps, and `steps_max` bounds it.
const std = @import("std");
const evaluator_module = @import("../run/evaluator.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;

/// The bytes that one step compares. A search for a shorter text is free.
const step_bytes = 64;

/// Where `wanted` starts first, or null.
pub fn find(evaluator: *Evaluator, text: []const u8, wanted: []const u8) Error!?usize {
    if (wanted.len == 0) return 0;
    if (wanted.len > text.len) return null;
    const starts = text[0 .. text.len - wanted.len + 1];
    var at: usize = 0;
    while (std.mem.findScalarPos(u8, starts, at, wanted[0])) |start| {
        if (try is_at(evaluator, text, start, wanted)) return start;
        at = start + 1;
    }
    return null;
}

/// Where `wanted` starts last, or null.
pub fn find_last(evaluator: *Evaluator, text: []const u8, wanted: []const u8) Error!?usize {
    if (wanted.len == 0) return text.len;
    if (wanted.len > text.len) return null;
    var end = text.len - wanted.len + 1;
    while (std.mem.findScalarLast(u8, text[0..end], wanted[0])) |start| {
        if (try is_at(evaluator, text, start, wanted)) return start;
        end = start;
    }
    return null;
}

/// How often `wanted`, which is not empty, stands in the text without an overlap.
pub fn count(evaluator: *Evaluator, text: []const u8, wanted: []const u8) Error!usize {
    std.debug.assert(wanted.len > 0);
    var found: usize = 0;
    var rest = text;
    while (try find(evaluator, rest, wanted)) |at| : (found += 1) rest = rest[at + wanted.len ..];
    return found;
}

inline fn is_at(evaluator: *Evaluator, text: []const u8, start: usize, wanted: []const u8) Error!bool {
    // At most places the last byte differs, and then no call is necessary.
    if (text[start + wanted.len - 1] != wanted[wanted.len - 1]) return false;
    try evaluator.spend(wanted.len / step_bytes);
    return std.mem.eql(u8, text[start..][0..wanted.len], wanted);
}

test "a search finds what a slow one finds" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 10 });
    defer evaluator.deinit(std.testing.allocator);
    const text = "abaababaabaab";
    for (0..text.len + 1) |start| {
        for (start..text.len + 1) |end| {
            const wanted = text[start..end];
            try std.testing.expectEqual(std.mem.find(u8, text, wanted), try find(&evaluator, text, wanted));
            try std.testing.expectEqual(std.mem.findLast(u8, text, wanted), try find_last(&evaluator, text, wanted));
            if (wanted.len > 0) try std.testing.expectEqual(std.mem.count(u8, text, wanted), try count(&evaluator, text, wanted));
        }
    }
    try std.testing.expectEqual(null, try find(&evaluator, text, "bb"));
    try std.testing.expectEqual(null, try find_last(&evaluator, "", "b"));
}
