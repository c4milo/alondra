//! What went wrong in a run, and where. The evaluator keeps the last one.
const std = @import("std");
const failure_render = @import("failure_render.zig");
const limits = @import("../limits.zig");
const message_module = @import("message.zig");
const token = @import("../syntax/token.zig");
const tokenizer = @import("../syntax/tokenizer.zig");

const MessageParts = message_module.MessageParts;
const Range = token.Range;

pub const Kind = enum {
    /// The file is not valid Starlark: its syntax, or the use of a name in it.
    syntax,
    /// The type checker refused one or more files, such as for a value of the wrong type or a missing annotation. No
    /// code of this `evaluate` ran. An unknown type in an annotation is `syntax`.
    type,
    /// The arguments that the host gave to `evaluate_and_call` do not fit the function, or cannot be values of Starlark.
    /// The files have no type error, and no code of this call ran. When `Options.dialect.types` is `.none`, arguments that do
    /// not fit give `evaluation`.
    arguments,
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
    /// The text of the line, without its line ending. It is a slice of the source that the host gave, and it is empty
    /// when `line` is zero.
    source_line: []const u8 = "",

    pub fn find(file: []const u8, source: []const u8, offset: usize) Position {
        const before = source[0..@min(offset, source.len)];
        const line_start = if (std.mem.findScalarLast(u8, before, '\n')) |newline| newline + 1 else 0;
        const line_end = std.mem.findScalarPos(u8, source, before.len, '\n') orelse source.len;
        return .{
            .file = file,
            .line = @intCast(std.mem.countScalar(u8, before, '\n') + 1),
            .column = @intCast(before.len - line_start + 1),
            .source_line = std.mem.trimEnd(u8, source[line_start..line_end], "\r"),
        };
    }
};

/// The place of an error in the file that is compiled now.
pub const Place = struct {
    /// The offset for the position of the error.
    offset: u32,
    /// The wrong code, or null for the token at the offset.
    range: ?Range = null,
    /// The call that has the wrong code among its arguments.
    call: ?Range = null,

    pub fn at(offset: u32) Place {
        return .{ .offset = offset };
    }

    pub fn find_range(place: Place, source: []const u8) Range {
        return place.range orelse tokenizer.find_range(source, place.offset);
    }
};

/// One call that had not returned, and the position that it had reached.
pub const Call = struct {
    function: []const u8,
    position: Position,
};

/// One type error that the checker found.
pub const TypeError = struct {
    position: Position,
    message: []const u8,
    /// The wrong value or argument, or the token at `position`, in the source of the file that `position` names.
    range: Range = .{},
    /// The call that has the wrong argument.
    call: ?Range = null,
    /// For alondra only: `parts` reads it. Slices would not survive a copy of the failure.
    spans: message_module.Spans = .{},

    /// The function, the parameter and the other parts that the message names. They are valid as long as `message` is.
    pub fn parts(type_error: *const TypeError) MessageParts {
        return type_error.spans.parts(type_error.message);
    }
};

pub const Failure = struct {
    kind: Kind = .evaluation,
    message_storage: [limits.message_bytes_max]u8 = undefined,
    message_len: usize = 0,
    position: Position = .{},
    /// The wrong value or argument, or the token at `position`, in the source of the file that `position` names. For an
    /// argument inside a list, a dict or a call that makes a struct, it is that inner value when the file writes it there.
    /// It is the name of the function for a call that lacks an argument, or when the message does not say which argument is
    /// wrong. It is empty when `position` has no line. For the arguments of the host, it is the parameter in the file.
    ///
    /// To find an argument, alondra parses the file again up to the end of the call. That takes steps and room in the heap.
    /// `range` is the token at `position`, and `call` is null, without that room or those steps, and for a call that does not
    /// name the function as the message does: `f = chr` and then `f("a")`, or a function that another one calls.
    range: Range = .{},
    /// The call that has the wrong argument, or that lacks one. It is null when `range` is no part of a call.
    call: ?Range = null,
    /// For alondra only: `parts` reads it. Slices would not survive a copy of the failure.
    spans: message_module.Spans = .{},
    calls_storage: [limits.backtrace_max]Call = undefined,
    calls_len: usize = 0,
    /// The type errors in the files of the run, or in the arguments of the host, up to `limits.type_errors_max`, when
    /// `kind` is `.type` or `.arguments`. It is empty for an argument that cannot be a value of Starlark. A check that
    /// reaches the limit of steps or of memory lists only the errors before it. The errors of a file are in the order of
    /// their positions, and a file comes after those that it loads. The first one is also `message` and `position`. They
    /// stay valid until the next `evaluate` or `reset`.
    type_errors: []const TypeError = &.{},
    /// The number of type errors that `type_errors` has no room for.
    type_errors_omitted: usize = 0,

    pub fn message(failure: *const Failure) []const u8 {
        return failure.message_storage[0..failure.message_len];
    }

    /// The function, the parameter and the other parts that the message names. They are slices of `message`.
    pub fn parts(failure: *const Failure) MessageParts {
        return failure.spans.parts(failure.message());
    }

    /// The calls that had not returned, the innermost first.
    pub fn calls(failure: *const Failure) []const Call {
        return failure.calls_storage[0..failure.calls_len];
    }

    pub fn write_message(failure: *Failure, comptime template: []const u8, arguments: anytype) void {
        var writer: std.Io.Writer = .fixed(&failure.message_storage);
        // A message that does not fit is cut.
        failure.spans = message_module.write(&writer, template, arguments);
        failure.message_len = writer.end;
    }

    /// Writes `file:line:column: message`, with the parts of the position that are known, and then the calls. For type
    /// errors, it writes one such line for each.
    pub fn format(failure: *const Failure, writer: *std.Io.Writer) std.Io.Writer.Error!void {
        if (failure.type_errors.len > 0) return failure.write_type_errors(writer);
        try write_line(writer, failure.position, failure.message());
        for (failure.calls()) |call| {
            try writer.print("  {s}:{d}:{d}: in {s}\n", .{ call.position.file, call.position.line, call.position.column, call.function });
        }
    }

    /// Writes the failure for a person to read: each error with its position, its source line, and a marker at its column.
    /// `terminal.mode` turns colors on or off. Call it before `reset` or `deinit`, while the sources are still valid.
    pub fn render(failure: *const Failure, terminal: std.Io.Terminal) std.Io.Terminal.SetColorError!void {
        return failure_render.render(failure, terminal);
    }

    fn write_type_errors(failure: *const Failure, writer: *std.Io.Writer) std.Io.Writer.Error!void {
        for (failure.type_errors) |found| try write_line(writer, found.position, found.message);
        if (failure.type_errors_omitted > 0) try writer.print("type errors not shown: {d}\n", .{failure.type_errors_omitted});
    }
};

fn write_line(writer: *std.Io.Writer, at: Position, message: []const u8) std.Io.Writer.Error!void {
    if (at.file.len > 0) try writer.print("{s}:", .{at.file});
    if (at.line > 0) try writer.print("{d}:{d}:", .{ at.line, at.column });
    if (at.file.len > 0) try writer.writeByte(' ');
    try writer.print("{s}\n", .{message});
}

test "a position counts lines and columns from one" {
    const position: Position = .find("a.star", "ab\ncd\n", 4);
    try std.testing.expectEqual(@as(u32, 2), position.line);
    try std.testing.expectEqual(@as(u32, 2), position.column);
    try std.testing.expectEqualStrings("cd", position.source_line);
}
