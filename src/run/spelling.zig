//! Finds the known name that a wrong one most looks like, for "did you mean".
const std = @import("std");

/// A longer name gets no suggestion.
const name_bytes_max = 64;

/// The nearest name so far, by the letters to add, remove or change.
pub const Nearest = struct {
    wrong: []const u8,
    distance: usize,
    found: ?[]const u8 = null,

    pub fn init(wrong: []const u8) Nearest {
        // At most a third of the letters, rounded up, may differ.
        return .{ .wrong = wrong, .distance = (wrong.len + 2) / 3 + 1 };
    }

    pub fn consider(near: *Nearest, name: []const u8) void {
        if (near.wrong.len > name_bytes_max or name.len > name_bytes_max) return;
        const distance = count_edits(near.wrong, name);
        if (distance >= near.distance or distance >= name.len) return;
        near.distance = distance;
        near.found = name;
    }
};

pub fn nearest(wrong: []const u8, names: []const []const u8) ?[]const u8 {
    var near: Nearest = .init(wrong);
    for (names) |name| near.consider(name);
    return near.found;
}

/// The Levenshtein distance, where a change of case does not count as an edit.
fn count_edits(left: []const u8, right: []const u8) usize {
    var row: [name_bytes_max + 1]usize = undefined;
    for (row[0 .. right.len + 1], 0..) |*cell, i| cell.* = i;
    for (left, 1..) |a, i| {
        var diagonal = row[0];
        row[0] = i;
        for (right, 1..) |b, j| {
            const is_same = std.ascii.toLower(a) == std.ascii.toLower(b);
            const changed = diagonal + @intFromBool(!is_same);
            diagonal = row[j];
            row[j] = @min(changed, row[j] + 1, row[j - 1] + 1);
        }
    }
    return row[right.len];
}

test "the nearest name" {
    const names = [_][]const u8{ "append", "extend", "insert" };
    try std.testing.expectEqualStrings("append", nearest("apend", &names).?);
    try std.testing.expectEqualStrings("insert", nearest("Insrt", &names).?);
    try std.testing.expect(nearest("zzz", &names) == null);
    try std.testing.expect(nearest("x", &.{"y"}) == null);
}
