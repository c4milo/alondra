//! Finds the comments between two tokens.
const std = @import("std");

pub const Comment = struct {
    /// From `#` to the end of the line, without the space at the end.
    text: []const u8,
    /// The offset of the comment in its line.
    column: u32,
    /// Whether a line end stands between it and what the formatter writes before it.
    is_own_line: bool,
    has_blank_line_before: bool,
};

pub const Iterator = struct {
    source: []const u8,
    at: usize,
    end: usize,
    is_own_line: bool = false,
    /// The line ends since the last comment or sign.
    line_ends: u32 = 0,

    pub fn init(source: []const u8, start: usize, end: usize) Iterator {
        std.debug.assert(start <= end);
        std.debug.assert(end <= source.len);
        return .{ .source = source, .at = start, .end = end };
    }

    /// For the space before a statement, which starts at the start of a line.
    pub fn init_lines(source: []const u8, start: usize, end: usize) Iterator {
        var iterator: Iterator = .init(source, start, end);
        iterator.is_own_line = true;
        iterator.line_ends = 1;
        return iterator;
    }

    pub fn next(iterator: *Iterator) ?Comment {
        while (iterator.at < iterator.end) : (iterator.at += 1) {
            switch (iterator.source[iterator.at]) {
                '#' => return iterator.take(),
                '\n' => {
                    iterator.is_own_line = true;
                    iterator.line_ends += 1;
                },
                ' ', '\t', '\r' => {},
                // A comma, an operator, a backslash, or the `not` of `not in`.
                else => iterator.line_ends = 0,
            }
        }
        return null;
    }

    /// Whether a blank line stands before the place that `next` has reached.
    pub fn has_blank_line(iterator: *const Iterator) bool {
        return iterator.line_ends >= 2;
    }

    fn take(iterator: *Iterator) Comment {
        const start = iterator.at;
        const end = std.mem.findScalarPos(u8, iterator.source, start, '\n') orelse iterator.source.len;
        const comment: Comment = .{
            .text = std.mem.trimEnd(u8, iterator.source[start..end], " \t\r"),
            .column = column_in(iterator.source, start),
            .is_own_line = iterator.is_own_line,
            .has_blank_line_before = iterator.has_blank_line(),
        };
        iterator.at = end;
        iterator.line_ends = 0;
        return comment;
    }
};

/// The bytes between the start of the line and the offset.
pub fn column_in(source: []const u8, offset: usize) u32 {
    const line_start = if (std.mem.findScalarLast(u8, source[0..offset], '\n')) |line_end| line_end + 1 else 0;
    return @intCast(offset - line_start);
}

test "a comment says how it stands in its lines" {
    var iterator: Iterator = .init("a # one\n\n  # two \n", 1, 18);
    const first = iterator.next().?;
    try std.testing.expectEqualStrings("# one", first.text);
    try std.testing.expect(!first.is_own_line);
    const second = iterator.next().?;
    try std.testing.expectEqualStrings("# two", second.text);
    try std.testing.expect(second.is_own_line and second.has_blank_line_before);
    try std.testing.expectEqual(@as(u32, 2), second.column);
    try std.testing.expectEqual(@as(?Comment, null), iterator.next());
}
