//! Splits a source file into tokens. The scanner finds where a literal ends and checks nothing in it:
//! `literal.zig` reads its value.
const std = @import("std");
const stdx = @import("stdx");
const evaluator_module = @import("../run/evaluator.zig");
const limits = @import("../limits.zig");
const token_module = @import("token.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Kind = token_module.Kind;
const Token = token_module.Token;

pub const Scanner = struct {
    evaluator: *Evaluator,
    source: []const u8,
    at: u32 = 0,
    /// The open parentheses, brackets and braces. Inside them a line break is only space.
    depth: u32 = 0,
    is_line_start: bool = true,
    /// Set once the newline of the last line is given, also when the source has none.
    is_last_line_ended: bool = true,
    indentation: [limits.indentation_max]u32 = undefined,
    indentation_len: u32 = 0,
    /// The outdents that `next` still owes.
    outdents: u32 = 0,

    pub fn init(evaluator: *Evaluator, source: []const u8) Scanner {
        std.debug.assert(source.len <= limits.source_bytes_max);
        return .{ .evaluator = evaluator, .source = source };
    }

    inline fn peek(scanner: *const Scanner, ahead: usize) u8 {
        const index = scanner.at + ahead;
        // A zero byte outside a string is refused, so it can also say that the source has ended.
        return if (index < scanner.source.len) scanner.source[index] else 0;
    }

    fn is_at_end(scanner: *const Scanner) bool {
        return scanner.at >= scanner.source.len;
    }

    pub fn next(scanner: *Scanner) Error!Token {
        if (scanner.is_line_start and scanner.depth == 0) {
            if (try scanner.start_line()) |token| return token;
        }
        if (scanner.outdents > 0) {
            scanner.outdents -= 1;
            return scanner.empty(.outdent);
        }
        try scanner.skip_space();
        if (scanner.is_at_end()) return scanner.end_file();
        scanner.is_last_line_ended = false;
        const byte = scanner.peek(0);
        if (byte == '\n') return scanner.end_line();
        if (std.ascii.isAlphabetic(byte) or byte == '_' or byte >= 0x80) return scanner.word();
        if (std.ascii.isDigit(byte) or (byte == '.' and std.ascii.isDigit(scanner.peek(1)))) return scanner.number();
        if (byte == '"' or byte == '\'') return scanner.string(scanner.at, .string);
        return scanner.sign();
    }

    fn empty(scanner: *const Scanner, kind: Kind) Token {
        return .{ .kind = kind, .start = scanner.at, .end = scanner.at };
    }

    fn take(scanner: *Scanner, kind: Kind, len: u32) Token {
        const start = scanner.at;
        scanner.at += len;
        return .{ .kind = kind, .start = start, .end = scanner.at };
    }

    fn end_line(scanner: *Scanner) Token {
        std.debug.assert(scanner.depth == 0);
        scanner.is_line_start = true;
        scanner.is_last_line_ended = true;
        return scanner.take(.newline, 1);
    }

    fn end_file(scanner: *Scanner) Token {
        if (!scanner.is_last_line_ended and scanner.depth == 0) {
            scanner.is_last_line_ended = true;
            scanner.outdents = scanner.indentation_len;
            scanner.indentation_len = 0;
            return scanner.empty(.newline);
        }
        return scanner.empty(.end_of_file);
    }

    /// Reads the indentation of the next line that holds a statement, and gives an indent when it is
    /// deeper than the last one.
    fn start_line(scanner: *Scanner) Error!?Token {
        scanner.is_line_start = false;
        const column = try scanner.measure_indentation();
        const current = if (scanner.indentation_len == 0) 0 else scanner.indentation[scanner.indentation_len - 1];
        if (column > current) return try scanner.push_indentation(column);
        while (scanner.indentation_len > 0 and scanner.indentation[scanner.indentation_len - 1] > column) {
            scanner.indentation_len -= 1;
            scanner.outdents += 1;
        }
        const enclosing = if (scanner.indentation_len == 0) 0 else scanner.indentation[scanner.indentation_len - 1];
        if (enclosing != column) return scanner.fail(scanner.at, "unindent does not match any outer indentation level", .{});
        return null;
    }

    fn push_indentation(scanner: *Scanner, column: u32) Error!Token {
        if (scanner.indentation_len == limits.indentation_max) return scanner.fail(scanner.at, "too many levels of indentation", .{});
        scanner.indentation[scanner.indentation_len] = column;
        scanner.indentation_len += 1;
        return scanner.empty(.indent);
    }

    /// The column of the first statement after `at`. Lines with only space or a comment have none.
    fn measure_indentation(scanner: *Scanner) Error!u32 {
        var column: u32 = 0;
        while (!scanner.is_at_end()) {
            switch (scanner.peek(0)) {
                ' ' => column += 1,
                '\n' => column = 0,
                '\r' => {},
                '\t' => {
                    if (!scanner.is_blank_line()) return scanner.fail(scanner.at, "a tab in the indentation, use spaces", .{});
                    scanner.skip_line();
                    continue;
                },
                '#' => {
                    scanner.skip_line();
                    continue;
                },
                else => return column,
            }
            scanner.at += 1;
        }
        return 0;
    }

    fn is_blank_line(scanner: *const Scanner) bool {
        const rest = scanner.source[scanner.at..];
        const line = rest[0 .. std.mem.findScalar(u8, rest, '\n') orelse rest.len];
        const text = std.mem.trimStart(u8, line, " \t\r");
        return text.len == 0 or text[0] == '#';
    }

    fn skip_line(scanner: *Scanner) void {
        const rest = scanner.source[scanner.at..];
        scanner.at += @intCast(std.mem.findScalar(u8, rest, '\n') orelse rest.len);
    }

    fn skip_space(scanner: *Scanner) Error!void {
        while (!scanner.is_at_end()) {
            switch (scanner.peek(0)) {
                ' ', '\t', '\r' => scanner.at += 1,
                '\n' => if (scanner.depth > 0) {
                    scanner.at += 1;
                } else return,
                '#' => scanner.skip_line(),
                '\\' => try scanner.skip_continuation(),
                else => return,
            }
        }
    }

    fn skip_continuation(scanner: *Scanner) Error!void {
        const break_len: u32 = if (scanner.peek(1) == '\r') 2 else 1;
        if (scanner.peek(break_len) != '\n') return scanner.fail(scanner.at, "stray backslash in program", .{});
        scanner.at += break_len + 1;
    }

    fn word(scanner: *Scanner) Error!Token {
        const start = scanner.at;
        while (is_word_byte(scanner.peek(0))) scanner.at += 1;
        const text = scanner.source[start..scanner.at];
        const quote = scanner.peek(0);
        if ((quote == '"' or quote == '\'') and text.len <= 2) {
            if (string_prefix(text)) |kind| return scanner.string(start, kind);
        }
        if (token_module.keywords.get(text)) |kind| return .{ .kind = kind, .start = start, .end = scanner.at };
        if (!is_identifier(text)) return scanner.fail(start, "invalid character in an identifier", .{});
        return .{ .kind = .identifier, .start = start, .end = scanner.at };
    }

    fn number(scanner: *Scanner) Error!Token {
        const start = scanner.at;
        const base = std.ascii.toLower(scanner.peek(1));
        if (scanner.peek(0) == '0' and (base == 'x' or base == 'o' or base == 'b')) {
            scanner.at += 2;
            while (std.ascii.isAlphanumeric(scanner.peek(0))) scanner.at += 1;
            return .{ .kind = .integer, .start = start, .end = scanner.at };
        }
        scanner.skip_digits();
        var kind: Kind = .integer;
        if (scanner.peek(0) == '.') {
            kind = .float;
            scanner.at += 1;
            scanner.skip_digits();
        }
        if (std.ascii.toLower(scanner.peek(0)) == 'e') {
            kind = .float;
            scanner.at += if (scanner.peek(1) == '+' or scanner.peek(1) == '-') 2 else 1;
            if (!std.ascii.isDigit(scanner.peek(0))) return scanner.fail(start, "invalid float literal", .{});
            scanner.skip_digits();
        }
        if (is_word_byte(scanner.peek(0))) return scanner.fail(start, "invalid number literal", .{});
        return .{ .kind = kind, .start = start, .end = scanner.at };
    }

    fn skip_digits(scanner: *Scanner) void {
        while (std.ascii.isDigit(scanner.peek(0))) scanner.at += 1;
    }

    /// Finds the end of a string whose quote is at `at`. `start` is where its prefix began.
    fn string(scanner: *Scanner, start: u32, kind: Kind) Error!Token {
        const quote = scanner.peek(0);
        const is_triple = scanner.is_tripled(quote);
        const quote_len: u32 = if (is_triple) 3 else 1;
        scanner.at += quote_len;
        while (!scanner.is_at_end()) {
            const byte = scanner.peek(0);
            if (byte == '\\') {
                scanner.at += scanner.escape_len();
                continue;
            }
            if (byte == '\n' and !is_triple) return scanner.fail(start, "unexpected newline in string", .{});
            if (byte == quote and (!is_triple or scanner.is_tripled(quote))) {
                scanner.at += quote_len;
                return .{ .kind = kind, .start = start, .end = scanner.at };
            }
            scanner.at += 1;
        }
        return scanner.fail(start, "unexpected end of file in string", .{});
    }

    fn is_tripled(scanner: *const Scanner, quote: u8) bool {
        return scanner.peek(1) == quote and scanner.peek(2) == quote;
    }

    /// The bytes of the backslash at `at` and of what it escapes, which can be a line end of two bytes.
    fn escape_len(scanner: *const Scanner) u32 {
        return if (scanner.peek(1) == '\r' and scanner.peek(2) == '\n') 3 else 2;
    }

    fn sign(scanner: *Scanner) Error!Token {
        return switch (scanner.peek(0)) {
            '(' => scanner.open(.left_parenthesis),
            '[' => scanner.open(.left_bracket),
            '{' => scanner.open(.left_brace),
            ')' => scanner.close(.right_parenthesis),
            ']' => scanner.close(.right_bracket),
            '}' => scanner.close(.right_brace),
            '.' => scanner.take(.dot, 1),
            ',' => scanner.take(.comma, 1),
            ';' => scanner.take(.semicolon, 1),
            ':' => scanner.take(.colon, 1),
            '~' => scanner.take(.tilde, 1),
            else => scanner.operator(),
        };
    }

    /// A sign of one to three characters. Most of them have a form that ends in `=`.
    fn operator(scanner: *Scanner) Error!Token {
        const first = scanner.peek(0);
        if (first == scanner.peek(1)) if (scanner.doubled(first)) |token| return token;
        return switch (first) {
            '+' => scanner.with_equal(1, .plus, .plus_equal),
            '-' => if (scanner.peek(1) == '>') scanner.take(.arrow, 2) else scanner.with_equal(1, .minus, .minus_equal),
            '%' => scanner.with_equal(1, .percent, .percent_equal),
            '&' => scanner.with_equal(1, .ampersand, .ampersand_equal),
            '|' => scanner.with_equal(1, .bar, .bar_equal),
            '^' => scanner.with_equal(1, .caret, .caret_equal),
            '=' => scanner.with_equal(1, .equal, .equal_equal),
            '*' => scanner.with_equal(1, .star, .star_equal),
            '/' => scanner.with_equal(1, .slash, .slash_equal),
            '<' => scanner.with_equal(1, .less, .less_equal),
            '>' => scanner.with_equal(1, .greater, .greater_equal),
            '!' => if (scanner.peek(1) == '=') scanner.take(.bang_equal, 2) else scanner.unexpected(),
            else => scanner.unexpected(),
        };
    }

    /// The sign that starts with this character twice, or null when there is none.
    fn doubled(scanner: *Scanner, character: u8) ?Token {
        return switch (character) {
            '*' => scanner.take(.star_star, 2),
            '/' => scanner.with_equal(2, .slash_slash, .slash_slash_equal),
            '<' => scanner.with_equal(2, .less_less, .less_less_equal),
            '>' => scanner.with_equal(2, .greater_greater, .greater_greater_equal),
            else => null,
        };
    }

    /// The sign of `len` characters, or the longer one with a `=` after it.
    fn with_equal(scanner: *Scanner, len: u32, plain: Kind, equal: Kind) Token {
        return if (scanner.peek(len) == '=') scanner.take(equal, len + 1) else scanner.take(plain, len);
    }

    fn open(scanner: *Scanner, kind: Kind) Token {
        scanner.depth += 1;
        return scanner.take(kind, 1);
    }

    fn close(scanner: *Scanner, kind: Kind) Error!Token {
        if (scanner.depth == 0) return scanner.fail(scanner.at, "unexpected {s}", .{kind.text()});
        scanner.depth -= 1;
        return scanner.take(kind, 1);
    }

    fn unexpected(scanner: *Scanner) Error {
        return scanner.fail(scanner.at, "unexpected input character '{f}'", .{std.zig.fmtChar(scanner.peek(0))});
    }

    fn fail(scanner: *Scanner, at: u32, comptime format: []const u8, arguments: anytype) Error {
        return scanner.evaluator.fail_syntax(at, format, arguments);
    }
};

fn string_prefix(text: []const u8) ?Kind {
    if (std.mem.eql(u8, text, "r")) return .string;
    if (std.mem.eql(u8, text, "b") or std.mem.eql(u8, text, "rb") or std.mem.eql(u8, text, "br")) return .bytes;
    return null;
}

inline fn is_word_byte(byte: u8) bool {
    return word_bytes[byte];
}

/// The bytes that can follow the first one of an identifier. Those of a longer code point are checked
/// later, all at once.
const word_bytes: [256]bool = blk: {
    var table: [256]bool = @splat(false);
    for (0..256) |byte| table[byte] = std.ascii.isAlphanumeric(byte) or byte == '_' or byte >= 0x80;
    break :blk table;
};

/// Whether each code point beyond ASCII is a letter of Unicode. The parser has checked that the source is
/// UTF-8.
fn is_identifier(text: []const u8) bool {
    for (text) |byte| {
        if (byte >= 0x80) break;
    } else return true;
    var at: usize = 0;
    while (at < text.len) {
        const len = std.unicode.utf8ByteSequenceLength(text[at]) catch return false;
        const point = stdx.unicode.utf8.decode(text[at..][0..len]);
        if (point >= 0x80 and !is_letter(point)) return false;
        at += len;
    }
    return true;
}

fn is_letter(point: u21) bool {
    const letters = comptime stdx.unicode.property("L").?;
    var low: usize = 0;
    var high: usize = letters.len;
    while (low < high) {
        const middle = low + (high - low) / 2;
        if (letters[middle].hi < point) low = middle + 1 else high = middle;
    }
    return low < letters.len and letters[low].lo <= point;
}
