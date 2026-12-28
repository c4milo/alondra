//! Writes a failure for a person to read: each error with its position, its source line, and a marker at its column.
//! `Failure.format` writes the short form, for a log or another program.
const std = @import("std");
const code = @import("../compile/code.zig");
const failure_module = @import("failure.zig");
const source_excerpt = @import("source_excerpt.zig");

const Failure = failure_module.Failure;
const Position = failure_module.Position;
const Terminal = std.Io.Terminal;

const Error = Terminal.SetColorError;

pub fn render(failure: *const Failure, terminal: Terminal) Error!void {
    if (failure.type_errors.len == 0) {
        try write_error(terminal, failure.position, failure.message());
        try write_calls(terminal, failure.calls());
    } else {
        for (failure.type_errors) |found| try write_error(terminal, found.position, found.message);
        try write_total(terminal, failure);
    }
    try terminal.writer.writeByte('\n');
}

/// A message without its suggestion, and the suggestion, such as `did you mean .upper?`.
const Parts = struct {
    text: []const u8,
    suggestion: ?[]const u8 = null,

    /// Splits `str has no .uper field or method (did you mean .upper?)`.
    fn split(message: []const u8) Parts {
        const start = std.mem.findLast(u8, message, " (did you mean ") orelse return .{ .text = message };
        if (!std.mem.endsWith(u8, message, "?)")) return .{ .text = message };
        return .{ .text = message[0..start], .suggestion = message[start + 2 .. message.len - 1] };
    }
};

fn write_error(terminal: Terminal, position: Position, message: []const u8) Error!void {
    const has_line = position.line > 0;
    // The suggestion goes beside the marker.
    const parts: Parts = if (has_line) .split(message) else .{ .text = message };
    try terminal.writer.writeAll("\n  ");
    try write_colored(terminal, .red, "✗ ");
    try write_text(terminal, parts.text);
    if (position.file.len == 0) return;
    try terminal.writer.writeAll("    ");
    try write_position(terminal, position);
    try terminal.writer.writeByte('\n');
    if (has_line) try write_excerpt(terminal, position, parts.suggestion);
}

/// Writes the first line of the message in bold, and indents the others. A file can call `fail` with several lines.
fn write_text(terminal: Terminal, text: []const u8) Error!void {
    var lines = std.mem.splitScalar(u8, text, '\n');
    try write_colored(terminal, .bold, lines.first());
    try terminal.writer.writeByte('\n');
    while (lines.next()) |line| {
        try terminal.writer.writeAll("    ");
        try source_excerpt.write_visible(terminal.writer, line);
        try terminal.writer.writeByte('\n');
    }
}

/// Writes `file:line:column`, which many terminals make a link.
fn write_position(terminal: Terminal, position: Position) Error!void {
    try terminal.setColor(.cyan);
    try source_excerpt.write_visible(terminal.writer, position.file);
    if (position.line > 0) try terminal.writer.print(":{d}:{d}", .{ position.line, position.column });
    try terminal.setColor(.reset);
}

fn write_excerpt(terminal: Terminal, position: Position, suggestion: ?[]const u8) Error!void {
    const writer = terminal.writer;
    const excerpt: source_excerpt.Excerpt = .find(position.source_line, position.column - 1);
    try terminal.setColor(.dim);
    try writer.print("\n    {d} │ ", .{position.line});
    try terminal.setColor(.reset);
    try excerpt.write_line(writer);
    try writer.writeAll("\n    ");
    try writer.splatByteAll(' ', std.fmt.count("{d}", .{position.line}));
    try write_colored(terminal, .dim, " │ ");
    try writer.splatByteAll(' ', excerpt.indent());
    try terminal.setColor(.red);
    try writer.splatByteAll('^', excerpt.width());
    try terminal.setColor(.reset);
    if (suggestion) |text| {
        try writer.writeByte(' ');
        try write_colored(terminal, .green, text);
    }
    try writer.writeByte('\n');
}

/// Writes where each function was called, the innermost first. The host called the last one, unless it is a whole file.
fn write_calls(terminal: Terminal, calls: []const failure_module.Call) Error!void {
    if (calls.len == 0) return;
    const outermost = calls[calls.len - 1].function;
    const is_file = std.mem.eql(u8, outermost, code.file_function_name);
    if (calls.len == 1 and is_file) return;
    try terminal.writer.writeByte('\n');
    for (calls[0 .. calls.len - 1], calls[1..]) |callee, caller| {
        try terminal.writer.writeAll("    ");
        try source_excerpt.write_visible(terminal.writer, callee.function);
        try write_colored(terminal, .dim, " called at ");
        try write_position(terminal, caller.position);
        try terminal.writer.writeByte('\n');
    }
    if (is_file) return;
    try write_colored(terminal, .dim, "    in ");
    try source_excerpt.write_visible(terminal.writer, outermost);
    try terminal.writer.writeByte('\n');
}

fn write_total(terminal: Terminal, failure: *const Failure) Error!void {
    const total = failure.type_errors.len + failure.type_errors_omitted;
    if (total == 1) return;
    try terminal.writer.writeAll("\n  ");
    try terminal.setColor(.bold);
    try terminal.writer.print("{d} type errors", .{total});
    try terminal.setColor(.reset);
    if (failure.type_errors_omitted > 0) try terminal.writer.print(" ({d} shown)", .{failure.type_errors.len});
    try terminal.writer.writeByte('\n');
}

fn write_colored(terminal: Terminal, color: Terminal.Color, text: []const u8) Error!void {
    try terminal.setColor(color);
    try source_excerpt.write_visible(terminal.writer, text);
    try terminal.setColor(.reset);
}
