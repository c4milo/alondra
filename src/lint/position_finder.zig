//! Finds the positions of many offsets of a file, and reads the source only once.
const std = @import("std");
const failure = @import("../run/failure.zig");

pub const PositionFinder = struct {
    source: []const u8,
    /// The last offset.
    offset: usize = 0,
    /// The position of the last offset.
    position: failure.Position,

    pub fn init(file: []const u8, source: []const u8) PositionFinder {
        return .{ .source = source, .position = .find(file, source, 0) };
    }

    /// The position of an offset that is not before the last one.
    pub fn find(finder: *PositionFinder, offset: usize) failure.Position {
        std.debug.assert(offset >= finder.offset);
        const between = finder.source[finder.offset..offset];
        if (std.mem.findScalarLast(u8, between, '\n')) |newline| {
            const line_start = finder.offset + newline + 1;
            const lines_before = finder.position.line + std.mem.countScalar(u8, between, '\n') - 1;
            finder.position = .find(finder.position.file, finder.source[line_start..], offset - line_start);
            finder.position.line += @intCast(lines_before);
        } else {
            finder.position.column += @intCast(between.len);
        }
        finder.offset = offset;
        return finder.position;
    }
};

test "the finder gives the position that a search from the start gives" {
    const source = "a\nbc\r\n\n  d e";
    var finder: PositionFinder = .init("test.star", source);
    for (0..source.len + 1) |offset| try std.testing.expectEqualDeep(failure.Position.find("test.star", source, offset), finder.find(offset));
    var skipping: PositionFinder = .init("test.star", source);
    try std.testing.expectEqualDeep(failure.Position.find("test.star", source, 11), skipping.find(11));
}
