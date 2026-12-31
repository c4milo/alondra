//! Formats a file. The formatter works on the tokens of the file and not on its syntax tree, because
//! the tree has no comments and no parentheses. `layout.zig` reads the tokens, this file writes the lines of the
//! statements, and `formatter_expression.zig` breaks a line that is too long.
const std = @import("std");
const comments = @import("comments.zig");
const evaluator_module = @import("../run/evaluator.zig");
const formatter_expression = @import("formatter_expression.zig");
const layout = @import("layout.zig");
const limits = @import("../limits.zig");
const literal_module = @import("../syntax/literal.zig");
const loading = @import("../run/loading.zig");
const parser = @import("../syntax/parser.zig");

const Evaluator = evaluator_module.Evaluator;
const Token = layout.Token;

pub const Error = std.Io.Writer.Error;

pub const indent_columns = 4;

/// A line end that is written before the next text.
const Break = struct {
    indent: u32,
    has_blank_line: bool = false,
    /// Whether a blank line of the source stays.
    keeps_blank_line: bool = false,
};

pub const Formatter = struct {
    evaluator: *Evaluator,
    writer: *std.Io.Writer,
    source: []const u8,
    tokens: []const Token,
    /// The columns that the current line has so far.
    column: u32 = 0,
    line_break: ?Break = null,
    /// The indentation after a backslash, or after a comment that stands where no line would break.
    hanging_indent: u32 = 0,
    has_output: bool = false,

    /// Whether a backslash and a line end go before the token. They do not when a new line starts anyway, as after the
    /// colon of an `if`.
    pub fn follows_backslash(formatter: *const Formatter, index: usize) bool {
        return formatter.line_break == null and formatter.tokens[index].is_continued;
    }

    /// The column where the token would start.
    pub fn column_of(formatter: *const Formatter, index: usize) u32 {
        if (formatter.line_break) |line_break| return line_break.indent;
        if (formatter.follows_backslash(index)) return formatter.hanging_indent;
        return formatter.column + @intFromBool(formatter.tokens[index].has_space);
    }

    pub fn write_token(formatter: *Formatter, index: usize) Error!void {
        try formatter.write_comments(index);
        try formatter.write_text(index);
    }

    /// Writes the token without the comments before it.
    pub fn write_text(formatter: *Formatter, index: usize) Error!void {
        const token = &formatter.tokens[index];
        if (formatter.line_break) |line_break| {
            try formatter.end_line(line_break);
        } else if (formatter.follows_backslash(index)) {
            try formatter.write(" \\");
            try formatter.end_line(.{ .indent = formatter.hanging_indent });
        } else if (token.has_space) try formatter.write(" ");
        const text = token.text(formatter.source);
        switch (token.kind) {
            .string, .bytes => try formatter.write_string(text),
            else => try formatter.write(text),
        }
    }

    pub fn write_tokens(formatter: *Formatter, first: usize, end: usize) Error!void {
        for (first..end) |index| try formatter.write_token(index);
    }

    /// Writes the comments that stand before the token.
    pub fn write_comments(formatter: *Formatter, index: usize) Error!void {
        const token = &formatter.tokens[index];
        var iterator: comments.Iterator = .init(formatter.source, token.gap_start, token.gap_end);
        while (iterator.next()) |comment| {
            var line_break: Break = formatter.line_break orelse .{ .indent = formatter.hanging_indent };
            if (comment.is_own_line) {
                line_break.has_blank_line = line_break.keeps_blank_line and comment.has_blank_line_before;
                try formatter.end_line(line_break);
            } else try formatter.write("  ");
            try formatter.write(comment.text);
            formatter.line_break = .{ .indent = line_break.indent, .keeps_blank_line = true };
        }
        // The gap of an operator goes on behind it, so its end says nothing about the line before the operator.
        if (token.starts_broken_line()) return;
        if (formatter.line_break) |*line_break| {
            if (line_break.keeps_blank_line and iterator.has_blank_line()) line_break.has_blank_line = true;
        }
    }

    /// Whether the source has a blank line before the token, or before one of the comments above it.
    pub fn has_blank_line_before(formatter: *const Formatter, index: usize) bool {
        const token = &formatter.tokens[index];
        var iterator: comments.Iterator = .init(formatter.source, token.gap_start, token.gap_end);
        while (iterator.next()) |comment| if (comment.has_blank_line_before) return true;
        return iterator.has_blank_line();
    }

    /// Writes a line end and the indentation of the next line.
    fn end_line(formatter: *Formatter, line_break: Break) Error!void {
        formatter.line_break = null;
        if (formatter.has_output) try formatter.writer.writeAll(if (line_break.has_blank_line) "\n\n" else "\n");
        try formatter.writer.splatByteAll(' ', line_break.indent);
        formatter.column = line_break.indent;
    }

    pub fn write(formatter: *Formatter, text: []const u8) Error!void {
        try formatter.writer.writeAll(text);
        formatter.has_output = true;
        if (std.mem.findScalarLast(u8, text, '\n')) |line_end| {
            formatter.column = layout.columns_of(formatter.evaluator, text[line_end + 1 ..]);
        } else formatter.column += layout.columns_of(formatter.evaluator, text);
    }

    pub fn write_spaces(formatter: *Formatter, count: usize) Error!void {
        try formatter.writer.splatByteAll(' ', count);
        formatter.column += @intCast(count);
    }

    /// Writes a string with double quotes, unless it holds one.
    fn write_string(formatter: *Formatter, text: []const u8) Error!void {
        if (std.mem.findScalar(u8, text, '"') != null) return formatter.write(text);
        const literal = literal_module.split_text(text);
        const quotes = if (literal.quotes.len == 3) "\"\"\"" else "\"";
        try formatter.write(literal.prefix);
        try formatter.write(quotes);
        try formatter.write(literal.content);
        try formatter.write(quotes);
    }
};

/// The blocks around a line.
const Blocks = struct {
    /// The column in the source at which each block starts. The first one is the file.
    columns: [limits.indentation_max + 1]u32 = undefined,
    /// The number of blocks around the line, without the file.
    depth: u32 = 0,

    /// The deepest block, from `lowest` to `highest`, that a comment in this column can belong to.
    fn find(blocks: *const Blocks, column: u32, lowest: u32, highest: u32) u32 {
        var depth = highest;
        while (depth > lowest and blocks.columns[depth] > column) depth -= 1;
        return depth;
    }
};

const LineWriter = struct {
    formatter: *Formatter,
    blocks: Blocks = .{},
    /// Whether the last line outside every block is a `def`, which a blank line must follow.
    is_after_function: bool = false,

    fn write_file(writer: *LineWriter) Error!void {
        const tokens = writer.formatter.tokens;
        writer.blocks.columns[0] = 0;
        var next: usize = 0;
        var end_of_last: u32 = 0;
        var depth: u32 = 0;
        while (next < tokens.len) {
            var first = next;
            while (tokens[first].kind == .outdent) : (first += 1) depth -= 1;
            if (tokens[first].kind == .newline) {
                // The line has only a backslash. It is part of the space before the next statement.
                next = first + 1;
                continue;
            }
            const is_indented = tokens[first].kind == .indent;
            if (is_indented) {
                first += 1;
                depth += 1;
                writer.blocks.columns[depth] = comments.column_in(writer.formatter.source, tokens[first].start);
                writer.blocks.depth = depth;
            }
            try writer.write_comments_before(first, end_of_last, depth, is_indented);
            if (tokens[first].kind == .end_of_file) return;
            writer.blocks.depth = depth;
            next = try writer.write_line(first);
            std.debug.assert(tokens[next - 1].kind == .newline);
            end_of_last = tokens[next - 1].end;
        }
    }

    /// Writes the comments and the blank line before the statement at `first`.
    fn write_comments_before(writer: *LineWriter, first: usize, start: u32, depth: u32, is_indented: bool) Error!void {
        const formatter = writer.formatter;
        const token = &formatter.tokens[first];
        const is_function = depth == 0 and token.kind == .keyword_def;
        const function_start = if (is_function) writer.find_function_start(start, token.start) else null;
        var iterator: comments.Iterator = .init_lines(formatter.source, start, token.start);
        var comment_depth = writer.blocks.depth;
        var is_block_start = is_indented;
        while (iterator.next()) |comment| {
            comment_depth = writer.blocks.find(comment.column, depth, comment_depth);
            const has_blank_line = (comment.has_blank_line_before and !is_block_start) or iterator.at == function_start;
            writer.start_line(comment_depth, has_blank_line);
            try formatter.end_line(formatter.line_break.?);
            try formatter.write(comment.text);
            is_block_start = false;
        }
        const continues_if = token.kind == .keyword_else or token.kind == .keyword_elif;
        const has_blank_line = (iterator.has_blank_line() and !is_block_start and !continues_if) or (is_function and function_start == null);
        writer.start_line(depth, has_blank_line);
    }

    fn start_line(writer: *LineWriter, depth: u32, has_blank_line: bool) void {
        const follows_function = depth == 0 and writer.is_after_function;
        if (depth == 0) writer.is_after_function = false;
        writer.formatter.line_break = .{ .indent = depth * indent_columns, .has_blank_line = has_blank_line or follows_function };
    }

    /// Where the first of the comments ends that stand directly above a `def` outside every block, or null when there is none.
    fn find_function_start(writer: *const LineWriter, start: u32, end: u32) ?usize {
        var iterator: comments.Iterator = .init_lines(writer.formatter.source, start, end);
        var comment_depth = writer.blocks.depth;
        var found: ?usize = null;
        while (iterator.next()) |comment| {
            comment_depth = writer.blocks.find(comment.column, 0, comment_depth);
            if (comment.has_blank_line_before) found = null;
            if (comment_depth == 0 and found == null) found = iterator.at;
        }
        return if (iterator.has_blank_line()) null else found;
    }

    /// Writes the statements of one line of the source, each on a line of its own. Returns the index after the line.
    fn write_line(writer: *LineWriter, first: usize) Error!usize {
        const formatter = writer.formatter;
        const tokens = formatter.tokens;
        const depth = writer.blocks.depth;
        std.debug.assert(formatter.line_break != null);
        std.debug.assert(tokens[first].kind != .newline);
        if (depth == 0) writer.is_after_function = tokens[first].kind == .keyword_def;
        var indent = depth * indent_columns;
        var start = first;
        var index = first;
        while (tokens[index].kind != .newline) : (index += 1) {
            const is_header_end = tokens[index].role == .header_end;
            if (tokens[index].kind != .semicolon and !is_header_end) continue;
            const end = if (is_header_end) index + 1 else index;
            try writer.write_statement(start, end, indent);
            if (is_header_end) indent += indent_columns;
            start = index + 1;
        }
        if (start < index) try writer.write_statement(start, index, indent);
        var iterator: comments.Iterator = .init(formatter.source, tokens[index].gap_start, tokens[index].gap_end);
        if (iterator.next()) |comment| {
            try formatter.write("  ");
            try formatter.write(comment.text);
        }
        return index + 1;
    }

    fn write_statement(writer: *LineWriter, first: usize, end: usize, indent: u32) Error!void {
        const formatter = writer.formatter;
        // `write_comments_before` has set the line end before the first statement of a line, and has written its comments.
        if (formatter.line_break == null) formatter.line_break = .{ .indent = indent };
        try formatter_expression.write_line(formatter, first, end, indent);
    }
};

/// Writes the source in the format of alondra.
pub fn format(evaluator: *Evaluator, name: []const u8, source: []const u8, writer: *std.Io.Writer) error{ Failed, WriteFailed }!void {
    const heap = &evaluator.heap;
    const heap_end = heap.end;
    const scratch_start = heap.scratch_start;
    const interned = evaluator.interned;
    const compiled = evaluator.compiled;
    // The parser makes strings and names, which nothing needs later. A table of its own lets the heap take them back.
    evaluator.interned = .{};
    evaluator.compiled = .{ .name = name, .source = source };
    defer {
        evaluator.interned = interned;
        evaluator.compiled = compiled;
        heap.release_scratch(scratch_start);
        heap.shrink(heap_end);
    }
    write_source(evaluator, source, writer) catch |err| switch (err) {
        error.WriteFailed => return error.WriteFailed,
        error.Failed, error.HeapFull => |failed| return loading.fail_in(evaluator, name, failed),
    };
}

fn write_source(evaluator: *Evaluator, source: []const u8, writer: *std.Io.Writer) (evaluator_module.Error || Error)!void {
    const mark = evaluator.heap.scratch_start;
    _ = try parser.parse_without_types(evaluator, source);
    evaluator.heap.release_scratch(mark);
    var formatter: Formatter = .{ .evaluator = evaluator, .writer = writer, .source = source, .tokens = try layout.read(evaluator, source) };
    // From here on, only the writer can fail. So a source that is refused writes nothing.
    var lines: LineWriter = .{ .formatter = &formatter };
    try lines.write_file();
    if (formatter.has_output) try writer.writeByte('\n');
}
