//! Reads the value of a number or a string from the source.
const std = @import("std");
const stdx = @import("stdx");
const byte_search = @import("byte_search.zig");
const evaluator_module = @import("../run/evaluator.zig");
const failing = @import("../run/failing.zig");
const integer = @import("../value/integer.zig");
const keys = @import("../value/keys.zig");
const text_builder = @import("../value/text_builder.zig");
const token_module = @import("token.zig");
const value_module = @import("../value/value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const TextBuilder = text_builder.TextBuilder;
const Token = token_module.Token;
const Value = value_module.Value;
const utf8 = stdx.unicode.utf8;

pub fn read_integer(evaluator: *Evaluator, token: Token) Error!Value {
    const text = token.text(evaluator.source());
    var base: u8 = 10;
    var digits = text;
    if (text.len > 1 and text[0] == '0') {
        base = integer.base_of_prefix(text[1]) orelse return refuse_zeros(evaluator, token, text);
        digits = text[2..];
    }
    return try integer.parse(evaluator, digits, base, false) orelse
        evaluator.fail_syntax(token.start, "invalid int literal", .{});
}

/// `00` is zero, as in Python, and `012` is refused: it reads as octal in some languages.
fn refuse_zeros(evaluator: *Evaluator, token: Token, text: []const u8) Error!Value {
    if (std.mem.trim(u8, text, "0").len == 0) return .from_small(0);
    return evaluator.fail_syntax(token.start, "obsolete form of octal literal; use 0o{s}", .{std.mem.trimStart(u8, text, "0")});
}

pub fn read_float(evaluator: *Evaluator, token: Token) Error!Value {
    const number = std.fmt.parseFloat(f64, token.text(evaluator.source())) catch
        return evaluator.fail_syntax(token.start, "invalid float literal", .{});
    if (std.math.isInf(number)) return evaluator.fail_syntax(token.start, "floating-point literal too large", .{});
    return evaluator.heap.new_float(number);
}

/// The bytes that a value can hold in another form than its source: the start of an escape, and a carriage return.
const special_bytes = [_]u8{ '\\', '\r' };

/// The parts of a string or bytes literal.
pub const TextLiteral = struct {
    /// The letters before the quotes, such as `rb`.
    prefix: []const u8,
    /// One quote or three.
    quotes: []const u8,
    content: []const u8,
};

pub fn split_text(text: []const u8) TextLiteral {
    const prefix_len = std.mem.findAny(u8, text, "\"'").?;
    const quotes_len: usize = if (text.len >= prefix_len + 6 and std.mem.allEqual(u8, text[prefix_len..][0..3], text[prefix_len])) 3 else 1;
    const content_start = prefix_len + quotes_len;
    return .{ .prefix = text[0..prefix_len], .quotes = text[prefix_len..content_start], .content = text[content_start .. text.len - quotes_len] };
}

/// The value of a string or bytes literal. Equal strings of the source are one object.
pub fn read_text(evaluator: *Evaluator, token: Token) Error!Value {
    const literal = split_text(token.text(evaluator.source()));
    const is_raw = std.ascii.findIgnoreCase(literal.prefix, "r") != null;
    const content = literal.content;
    const is_bytes = token.kind == .bytes;
    const special_at = byte_search.find_any(content, special_bytes) orelse {
        if (is_bytes) return .from_object(try evaluator.heap.new_bytes(content));
        return .from_object(try evaluator.intern_hashed(content, keys.hash_text(content)));
    };
    var reader: Reader = .{
        .evaluator = evaluator,
        .content = content,
        .token = token,
        .start = token.start + @as(u32, @intCast(literal.prefix.len + literal.quotes.len)),
        .is_raw = is_raw,
        .is_bytes = is_bytes,
        .builder = .init(&evaluator.heap),
    };
    return reader.read(special_at);
}

const Reader = struct {
    evaluator: *Evaluator,
    content: []const u8,
    token: Token,
    /// The offset of the content in the source.
    start: u32,
    is_raw: bool,
    is_bytes: bool,
    builder: TextBuilder,
    at: usize = 0,

    /// The value of the literal, whose first special byte is at `special_at`.
    fn read(reader: *Reader, special_at: usize) Error!Value {
        var next: ?usize = special_at;
        while (next) |plain_len| {
            try reader.builder.append(reader.content[reader.at..][0..plain_len]);
            reader.at += plain_len;
            if (reader.content[reader.at] == '\\') try reader.escape() else try reader.line_break();
            next = byte_search.find_any(reader.content[reader.at..], special_bytes);
        }
        try reader.builder.append(reader.content[reader.at..]);
        if (reader.is_bytes) return .from_object(try reader.builder.finish_bytes());
        return .from_object(try reader.evaluator.intern_built(&reader.builder));
    }

    /// A line of the source can end in `\r\n`, but the value gets only `\n`.
    fn line_break(reader: *Reader) Error!void {
        const is_pair = reader.at + 1 < reader.content.len and reader.content[reader.at + 1] == '\n';
        try reader.builder.append_byte(if (is_pair) '\n' else '\r');
        reader.at += if (is_pair) 2 else 1;
    }

    fn escape(reader: *Reader) Error!void {
        std.debug.assert(reader.at + 1 < reader.content.len);
        if (reader.is_raw) {
            // In a raw string the backslash stays, and so does what it stands before.
            try reader.builder.append_byte('\\');
            reader.at += 1;
            if (reader.content[reader.at] == '\r') return;
            try reader.builder.append_byte(reader.content[reader.at]);
            reader.at += 1;
            return;
        }
        const letter = reader.content[reader.at + 1];
        if (simple_escape(letter)) |byte| {
            try reader.builder.append_byte(byte);
            reader.at += 2;
            return;
        }
        return switch (letter) {
            '\n' => reader.at += 2,
            '\r' => reader.at += if (reader.at + 2 < reader.content.len and reader.content[reader.at + 2] == '\n') 3 else 2,
            '0'...'7' => reader.octal(),
            'x' => reader.hexadecimal(),
            'u' => reader.code_point(4),
            'U' => reader.code_point(8),
            else => reader.fail("invalid escape sequence \\{c}", .{letter}),
        };
    }

    fn octal(reader: *Reader) Error!void {
        var number: u32 = 0;
        var len: usize = 0;
        for (reader.content[reader.at + 1 ..][0..@min(3, reader.content.len - reader.at - 1)]) |digit| {
            if (digit < '0' or digit > '7') break;
            number = number * 8 + (digit - '0');
            len += 1;
        }
        try reader.element(number, "\\", reader.content[reader.at + 1 ..][0..len]);
        reader.at += 1 + len;
    }

    fn hexadecimal(reader: *Reader) Error!void {
        const number = reader.digits(2) orelse return reader.fail("invalid escape sequence \\x", .{});
        try reader.element(number, "\\x", reader.content[reader.at + 2 ..][0..2]);
        reader.at += 4;
    }

    /// One byte. A string takes only those of ASCII, because its text must be UTF-8.
    fn element(reader: *Reader, number: u32, prefix: []const u8, digits_text: []const u8) Error!void {
        if (number > 255) return reader.fail("escape sequence {s}{s} is out of range", .{ prefix, digits_text });
        if (number > 127 and !reader.is_bytes) {
            return reader.fail("non-ASCII escape {s}{s} (use \\u{X:0>4} for the UTF-8 encoding of U+{X:0>4})", .{ prefix, digits_text, number, number });
        }
        try reader.builder.append_byte(@intCast(number));
    }

    fn code_point(reader: *Reader, len: usize) Error!void {
        const number = reader.digits(len) orelse return reader.fail("truncated escape sequence \\{c}", .{reader.content[reader.at + 1]});
        if (number > 0x10FFFF) return reader.fail("code point out of range: U+{X}, the maximum is U+10FFFF", .{number});
        if (number >= 0xD800 and number <= 0xDFFF) return reader.fail("invalid Unicode code point U+{X:0>4}", .{number});
        const point: u21 = @intCast(number);
        utf8.encode(point, try reader.builder.reserve(utf8.encoded_len(point)));
        reader.at += 2 + len;
    }

    /// The number of the `len` hexadecimal digits after the letter of the escape.
    fn digits(reader: *const Reader, len: usize) ?u32 {
        const start = reader.at + 2;
        if (start + len > reader.content.len) return null;
        for (reader.content[start..][0..len]) |digit| {
            if (!std.ascii.isHex(digit)) return null;
        }
        return std.fmt.parseInt(u32, reader.content[start..][0..len], 16) catch unreachable;
    }

    fn fail(reader: *Reader, comptime format: []const u8, arguments: anytype) Error {
        const offset = reader.start + @as(u32, @intCast(reader.at));
        return failing.fail_syntax(reader.evaluator, .{ .offset = offset, .range = reader.token.range() }, format, arguments);
    }
};

fn simple_escape(letter: u8) ?u8 {
    return switch (letter) {
        'a' => 0x07,
        'b' => 0x08,
        'f' => 0x0c,
        'n' => '\n',
        'r' => '\r',
        't' => '\t',
        'v' => 0x0b,
        '\\', '\'', '"' => letter,
        else => null,
    };
}
