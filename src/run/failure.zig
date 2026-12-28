//! What went wrong in a run, and where. The evaluator keeps the last one.
const std = @import("std");
const limits = @import("../limits.zig");

pub const Kind = enum {
    /// The file is not valid Starlark: its syntax, or the use of a name in it.
    syntax,
    /// The type checker refused a file, such as for a value of the wrong type or a missing annotation. No code of this
    /// `evaluate` ran. An unknown type in an annotation is `syntax`.
    type,
    /// A statement failed, or the code called `fail`.
    evaluation,
    /// The run needs more memory than the host gave.
    heap_full,
    /// The run took more steps than the host allows.
    step_limit,
    /// The host called `Evaluator.cancel`.
    cancelled,
};

/// A place in a file. Lines and columns count from one, and a column counts bytes. Line zero stands for the
/// whole file, and an empty name for a failure outside every file.
pub const Position = struct {
    file: []const u8 = "",
    line: u32 = 0,
    column: u32 = 0,

    pub fn find(file: []const u8, source: []const u8, offset: usize) Position {
        const before = source[0..@min(offset, source.len)];
        const line_start = if (std.mem.findScalarLast(u8, before, '\n')) |newline| newline + 1 else 0;
        return .{
            .file = file,
            .line = @intCast(std.mem.countScalar(u8, before, '\n') + 1),
            .column = @intCast(before.len - line_start + 1),
        };
    }
};

/// One call that had not returned.
pub const Call = struct {
    function: []const u8,
    position: Position,
};

pub const Failure = struct {
    kind: Kind = .evaluation,
    message_storage: [limits.message_bytes_max]u8 = undefined,
    message_len: usize = 0,
    position: Position = .{},
    calls_storage: [limits.backtrace_max]Call = undefined,
    calls_len: usize = 0,

    pub fn message(failure: *const Failure) []const u8 {
        return failure.message_storage[0..failure.message_len];
    }

    /// The calls that had not returned, the innermost first.
    pub fn calls(failure: *const Failure) []const Call {
        return failure.calls_storage[0..failure.calls_len];
    }

    pub fn write_message(failure: *Failure, comptime template: []const u8, arguments: anytype) void {
        var writer: std.Io.Writer = .fixed(&failure.message_storage);
        // A message that does not fit is cut.
        writer.print(template, arguments) catch {};
        failure.message_len = writer.end;
    }

    /// Writes `file:line:column: message`, with the parts of the position that are known, and then the calls.
    pub fn format(failure: *const Failure, writer: *std.Io.Writer) std.Io.Writer.Error!void {
        const at = failure.position;
        if (at.file.len > 0) try writer.print("{s}:", .{at.file});
        if (at.line > 0) try writer.print("{d}:{d}:", .{ at.line, at.column });
        if (at.file.len > 0) try writer.writeByte(' ');
        try writer.print("{s}\n", .{failure.message()});
        for (failure.calls()) |call| {
            try writer.print("  {s}:{d}:{d}: in {s}\n", .{ call.position.file, call.position.line, call.position.column, call.function });
        }
    }
};

test "a position counts lines and columns from one" {
    const position: Position = .find("a.star", "ab\ncd\n", 4);
    try std.testing.expectEqual(@as(u32, 2), position.line);
    try std.testing.expectEqual(@as(u32, 2), position.column);
}
