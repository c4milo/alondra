//! The type errors that the checker finds in the files of one `evaluate`. The checker goes on after each one, so that
//! a user sees all of them at once.
const std = @import("std");
const failure = @import("failure.zig");
const limits = @import("../limits.zig");

const TypeError = failure.TypeError;

pub const TypeErrors = struct {
    storage: [limits.type_errors_max]TypeError = undefined,
    len: usize = 0,
    /// The errors that `storage` has no room for.
    omitted: usize = 0,

    /// The errors of each file, by their place in it. A file comes after those that it loads.
    pub fn all(errors: *const TypeErrors) []const TypeError {
        return errors.storage[0..errors.len];
    }

    pub fn count(errors: *const TypeErrors) usize {
        return errors.len + errors.omitted;
    }

    pub fn is_full(errors: *const TypeErrors) bool {
        return errors.len == errors.storage.len;
    }

    pub fn append(errors: *TypeErrors, found: TypeError) void {
        errors.storage[errors.len] = found;
        errors.len += 1;
    }

    pub fn clear(errors: *TypeErrors) void {
        errors.len = 0;
        errors.omitted = 0;
    }

    /// Sorts the errors of one file, which start at `start`. The checker reads the body of a function after the code
    /// around it, so it does not find them in the order of the file.
    pub fn sort_from(errors: *TypeErrors, start: usize) void {
        std.sort.insertion(TypeError, errors.storage[start..errors.len], {}, is_before);
    }

    fn is_before(_: void, left: TypeError, right: TypeError) bool {
        if (left.position.line != right.position.line) return left.position.line < right.position.line;
        return left.position.column < right.position.column;
    }
};

test "a sort keeps the files apart and the order of equal places" {
    var errors: TypeErrors = .{};
    const places = [_][2]u32{ .{ 9, 1 }, .{ 2, 5 }, .{ 1, 7 }, .{ 2, 3 }, .{ 1, 7 } };
    const messages = [_][]const u8{ "other file", "c", "a1", "b", "a2" };
    for (places, messages) |place, message| errors.append(.{ .position = .{ .line = place[0], .column = place[1] }, .message = message });
    errors.sort_from(1);
    for (errors.all(), [_][]const u8{ "other file", "a1", "a2", "b", "c" }) |found, wanted| {
        try std.testing.expectEqualStrings(wanted, found.message);
    }
}
