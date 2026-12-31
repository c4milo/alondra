//! Cuts a source line to the part around an error, and finds the token to mark.
const std = @import("std");
const characters = @import("../value/characters.zig");
const letters = @import("../value/letters.zig");
const tokenizer = @import("../syntax/tokenizer.zig");

/// A longer line is cut around the error.
const line_bytes_max = 100;
/// What a cut line keeps before the error.
const context_bytes_max = 60;
const tab_columns = 4;
/// Written in place of a character that is not safe to show.
const replacement = '?';

pub const Excerpt = struct {
    before: []const u8,
    /// The token at the position of the error: a name, an attribute, a literal or an operator. It is empty for any other
    /// character, such as a bracket.
    marked: []const u8,
    after: []const u8,
    is_start_cut: bool,
    is_end_cut: bool,

    pub fn find(line: []const u8, offset: usize) Excerpt {
        const at = @min(offset, line.len);
        const is_long = line.len > line_bytes_max;
        const start = if (is_long) character_start(line, at -| context_bytes_max) else 0;
        const end = if (is_long) character_start(line, @min(start + line_bytes_max, line.len)) else line.len;
        const marked_end = @min(end, at + measure_token(line[at..]));
        return .{
            .before = line[start..at],
            .marked = line[at..marked_end],
            .after = line[marked_end..end],
            .is_start_cut = start > 0,
            .is_end_cut = end < line.len,
        };
    }

    pub fn write_line(excerpt: Excerpt, writer: *std.Io.Writer) std.Io.Writer.Error!void {
        if (excerpt.is_start_cut) try writer.writeAll("…");
        for ([_][]const u8{ excerpt.before, excerpt.marked, excerpt.after }) |part| try write_visible(writer, part);
        if (excerpt.is_end_cut) try writer.writeAll("…");
    }

    /// The columns before the marker.
    pub fn indent(excerpt: Excerpt) usize {
        return count_columns(excerpt.before) + @intFromBool(excerpt.is_start_cut);
    }

    /// The columns of the marker. It has at least one, so an error at the end of a line has a marker too.
    pub fn width(excerpt: Excerpt) usize {
        return @max(1, count_columns(excerpt.marked));
    }
};

/// The start of the character that has the byte at `at`.
fn character_start(text: []const u8, at: usize) usize {
    var start = at;
    while (start > 0 and start < text.len and characters.is_continuation_byte(text[start])) start -= 1;
    return start;
}

/// The bytes of the token at the start of the text.
fn measure_token(text: []const u8) usize {
    if (text.len == 0) return 0;
    const word = measure_word(text);
    if (word < text.len and (text[word] == '"' or text[word] == '\'')) return word + measure_string(text[word..]);
    if (word > 0) return word;
    // The marker covers the dot and the name of an attribute, such as `.uper`.
    if (text[0] == '.') return 1 + measure_word(text[1..]);
    return std.mem.findNone(u8, text, "+-*/%&|^<>=!~") orelse text.len;
}

fn measure_word(text: []const u8) usize {
    for (text, 0..) |byte, i| {
        if (!tokenizer.is_word_byte(byte)) return i;
    }
    return text.len;
}

/// The bytes of a string with its quotes, or those up to the end of the line.
fn measure_string(text: []const u8) usize {
    const is_long = text.len >= 3 and text[1] == text[0] and text[2] == text[0];
    const quote = text[0..if (is_long) 3 else 1];
    var at = quote.len;
    while (at < text.len) : (at += 1) {
        if (text[at] == '\\') at += 1 else if (std.mem.startsWith(u8, text[at..], quote)) return at + quote.len;
    }
    return text.len;
}

/// Whether each character of the text is safe to show, or a tab.
pub fn is_visible_text(text: []const u8) bool {
    var rest = text;
    while (rest.len > 0) {
        const character = characters.first_code_point(rest);
        if (character.value != '\t' and !is_visible(character)) return false;
        rest = rest[character.len..];
    }
    return true;
}

/// Whether the character is safe to show. A control character is not, nor is one that changes the direction of the text
/// or that nobody sees.
fn is_visible(character: characters.CodePoint) bool {
    // An invalid byte counts as U+FFFD.
    if (character.value == std.unicode.replacement_character and character.len == 1) return false;
    return letters.is_printable(character.value);
}

/// Writes the text with spaces for a tab, and with `?` for each other character that is not safe to show. Without this,
/// a file could send commands to the terminal.
pub fn write_visible(writer: *std.Io.Writer, text: []const u8) std.Io.Writer.Error!void {
    var rest = text;
    while (rest.len > 0) {
        const character = characters.first_code_point(rest);
        if (character.value == '\t') {
            try writer.splatByteAll(' ', tab_columns);
        } else if (is_visible(character)) {
            try writer.writeAll(rest[0..character.len]);
        } else try writer.writeByte(replacement);
        rest = rest[character.len..];
    }
}

/// The columns that `write_visible` fills. A wide character, such as a Chinese one, counts as one, so a marker after it
/// is too far to the left.
fn count_columns(text: []const u8) usize {
    var rest = text;
    var columns: usize = 0;
    while (rest.len > 0) {
        const character = characters.first_code_point(rest);
        columns += if (character.value == '\t') tab_columns else 1;
        rest = rest[character.len..];
    }
    return columns;
}

test "the code that a marker covers" {
    const cases = [_][2][]const u8{
        .{ "port + 1", "port" },
        .{ ".uper()", ".uper" },
        .{ "\"4\"]", "\"4\"" },
        .{ "r'a\\'b' + 1", "r'a\\'b'" },
        .{ "\"\"\"a\"b\"\"\")", "\"\"\"a\"b\"\"\"" },
        .{ "\"open", "\"open" },
        .{ "'a\\", "'a\\" },
        .{ "//= 2", "//=" },
        .{ "+ \"80\"", "+" },
        .{ "[1]", "" },
        .{ "", "" },
    };
    for (cases) |case| try std.testing.expectEqualStrings(case[1], Excerpt.find(case[0], 0).marked);
    try std.testing.expectEqual(1, Excerpt.find("[1]", 0).width());
}

test "a long line is cut between two characters" {
    const line = "é" ** 80 ++ "x" ++ "é" ** 80;
    var buffer: [512]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    const excerpt: Excerpt = .find(line, 160);
    try excerpt.write_line(&writer);
    try std.testing.expectEqualStrings("…" ++ "é" ** 30 ++ "x" ++ "é" ** 19 ++ "…", writer.buffered());
    try std.testing.expectEqual(31, excerpt.indent());
}

test "no character of a source can control the terminal" {
    var buffer: [64]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    const text = "a\x1b[2J\u{9b}\u{202e}\u{61c}\u{200b}\xff\tb";
    try write_visible(&writer, text);
    try std.testing.expectEqualStrings("a?[2J?????    b", writer.buffered());
    try std.testing.expectEqual(writer.end, count_columns(text));
}
