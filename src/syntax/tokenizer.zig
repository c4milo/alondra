//! Splits a source into tokens, and never fails. A mistake, such as a string without its last quote, is a token too. So a
//! host can read a file that `evaluate` refuses. `scanner.zig` turns the tokens into those that the parser reads.
//!
//! The tokenizer finds where a literal ends, and `literal.zig` reads and checks its value.
const std = @import("std");
const byte_search = @import("byte_search.zig");
const characters = @import("../value/characters.zig");
const letters = @import("../value/letters.zig");
const token_module = @import("token.zig");

const Kind = token_module.Kind;
const Range = token_module.Range;
const Token = token_module.Token;

/// What is wrong with a token of the kind `invalid` or `unterminated_string`.
pub const Mistake = enum {
    /// A backslash that no line end follows.
    backslash,
    /// A character that Starlark does not have, or that starts no sign.
    character,
    /// A word with a character that is no letter.
    identifier,
    /// A number whose exponent has no digits.
    exponent,
    /// A number with letters behind it.
    number,
    /// A string that the end of its line cuts.
    line_end,
    /// A string that the end of the source cuts.
    source_end,
};

/// The tokens of a source, in its order. Every line end and every comment is one, also inside brackets. Spaces are none,
/// and neither is a backslash with the line end that it hides. There is no `indent`, `outdent` or `end_of_file`.
pub const Tokenizer = struct {
    source: []const u8,
    /// The offset where the search for the next token starts. To start in the middle of a source, set it to the start of
    /// a token.
    at: u32 = 0,
    /// For alondra only: why the last token of the kind `invalid` or `unterminated_string` is one.
    mistake: Mistake = .character,

    /// The source has less than 4 GiB.
    pub fn init(source: []const u8) Tokenizer {
        return .{ .source = source };
    }

    inline fn peek(tokenizer: *const Tokenizer, ahead: usize) u8 {
        const index = tokenizer.at + ahead;
        // A zero byte outside a string is invalid, so it can also say that the source has ended.
        return if (index < tokenizer.source.len) tokenizer.source[index] else 0;
    }

    /// The next token, or null at the end of the source.
    pub fn next(tokenizer: *Tokenizer) ?Token {
        const token = read_token(tokenizer);
        return if (token.kind == .end_of_file) null else token;
    }

    fn take(tokenizer: *Tokenizer, kind: Kind, len: u32) Token {
        const start = tokenizer.at;
        tokenizer.at += len;
        return tokenizer.end_token(kind, start);
    }

    fn end_token(tokenizer: *const Tokenizer, kind: Kind, start: u32) Token {
        return .{ .kind = kind, .start = start, .end = tokenizer.at };
    }

    fn end_mistake(tokenizer: *Tokenizer, mistake: Mistake, start: u32) Token {
        tokenizer.mistake = mistake;
        return tokenizer.end_token(.invalid, start);
    }

    inline fn skip_space(tokenizer: *Tokenizer) void {
        while (tokenizer.at < tokenizer.source.len) {
            switch (tokenizer.source[tokenizer.at]) {
                ' ', '\t', '\r' => tokenizer.at += 1,
                '\\' => tokenizer.at += tokenizer.continuation_len() orelse return,
                else => return,
            }
        }
    }

    /// The bytes of the backslash at `at` and of the line end after it, or null when no line end follows.
    fn continuation_len(tokenizer: *const Tokenizer) ?u32 {
        const break_len: u32 = if (tokenizer.peek(1) == '\r') 2 else 1;
        return if (tokenizer.peek(break_len) == '\n') break_len + 1 else null;
    }

    fn comment(tokenizer: *Tokenizer) Token {
        const start = tokenizer.at;
        const rest = tokenizer.source[start..];
        tokenizer.at += @intCast(std.mem.findScalar(u8, rest, '\n') orelse rest.len);
        return tokenizer.end_before_break(.comment, start);
    }

    /// The token without the carriage return of the line end behind it.
    fn end_before_break(tokenizer: *Tokenizer, kind: Kind, start: u32) Token {
        if (tokenizer.peek(0) == '\n' and tokenizer.source[tokenizer.at - 1] == '\r') tokenizer.at -= 1;
        return tokenizer.end_token(kind, start);
    }

    inline fn word(tokenizer: *Tokenizer) Token {
        const start = tokenizer.at;
        tokenizer.skip_word();
        const text = tokenizer.source[start..tokenizer.at];
        const quote = tokenizer.peek(0);
        if ((quote == '"' or quote == '\'') and text.len <= 2) {
            if (string_prefix(text)) |kind| return tokenizer.string(start, kind);
        }
        if (token_module.keywords.get(text)) |kind| return tokenizer.end_token(kind, start);
        if (!characters.is_ascii(text) and !is_identifier(text)) return tokenizer.end_mistake(.identifier, start);
        return tokenizer.end_token(.identifier, start);
    }

    fn skip_word(tokenizer: *Tokenizer) void {
        while (is_word_byte(tokenizer.peek(0))) tokenizer.at += 1;
    }

    fn number(tokenizer: *Tokenizer) Token {
        const start = tokenizer.at;
        const base = std.ascii.toLower(tokenizer.peek(1));
        if (tokenizer.peek(0) == '0' and (base == 'x' or base == 'o' or base == 'b')) {
            tokenizer.at += 2;
            while (std.ascii.isAlphanumeric(tokenizer.peek(0))) tokenizer.at += 1;
            return tokenizer.end_token(.integer, start);
        }
        tokenizer.skip_digits();
        var kind: Kind = .integer;
        if (tokenizer.peek(0) == '.') {
            kind = .float;
            tokenizer.at += 1;
            tokenizer.skip_digits();
        }
        var mistake: Mistake = .number;
        if (std.ascii.toLower(tokenizer.peek(0)) == 'e') {
            kind = .float;
            tokenizer.at += if (tokenizer.peek(1) == '+' or tokenizer.peek(1) == '-') 2 else 1;
            if (!std.ascii.isDigit(tokenizer.peek(0))) mistake = .exponent;
            tokenizer.skip_digits();
        }
        if (mistake == .number and !is_word_byte(tokenizer.peek(0))) return tokenizer.end_token(kind, start);
        tokenizer.skip_word();
        return tokenizer.end_mistake(mistake, start);
    }

    fn skip_digits(tokenizer: *Tokenizer) void {
        while (std.ascii.isDigit(tokenizer.peek(0))) tokenizer.at += 1;
    }

    /// Finds the end of a string whose quote is at `at`. `start` is where its prefix began.
    fn string(tokenizer: *Tokenizer, start: u32, kind: Kind) Token {
        const quote = tokenizer.peek(0);
        const is_triple = tokenizer.is_tripled(quote);
        const quote_len: u32 = if (is_triple) 3 else 1;
        tokenizer.at += quote_len;
        // Only a string with one quote on each side must end on its line.
        const wanted = [_]u8{ quote, '\\', if (is_triple) quote else '\n' };
        while (byte_search.find_any(tokenizer.source[tokenizer.at..], wanted)) |plain_len| {
            tokenizer.at += @intCast(plain_len);
            const byte = tokenizer.peek(0);
            if (byte == '\\') {
                // A backslash can be the last byte of the source.
                tokenizer.at = @intCast(@min(tokenizer.at + tokenizer.escape_len(), tokenizer.source.len));
                continue;
            }
            if (byte == '\n') {
                tokenizer.mistake = .line_end;
                return tokenizer.end_before_break(.unterminated_string, start);
            }
            if (byte == quote and (!is_triple or tokenizer.is_tripled(quote))) {
                tokenizer.at += quote_len;
                return tokenizer.end_token(kind, start);
            }
            tokenizer.at += 1;
        }
        tokenizer.at = @intCast(tokenizer.source.len);
        tokenizer.mistake = .source_end;
        return tokenizer.end_token(.unterminated_string, start);
    }

    fn is_tripled(tokenizer: *const Tokenizer, quote: u8) bool {
        return tokenizer.peek(1) == quote and tokenizer.peek(2) == quote;
    }

    /// The bytes of the backslash at `at` and of what it escapes, which can be a line end of two bytes.
    fn escape_len(tokenizer: *const Tokenizer) u32 {
        return if (tokenizer.peek(1) == '\r' and tokenizer.peek(2) == '\n') 3 else 2;
    }

    inline fn sign(tokenizer: *Tokenizer) Token {
        return switch (tokenizer.peek(0)) {
            '(' => tokenizer.take(.left_parenthesis, 1),
            '[' => tokenizer.take(.left_bracket, 1),
            '{' => tokenizer.take(.left_brace, 1),
            ')' => tokenizer.take(.right_parenthesis, 1),
            ']' => tokenizer.take(.right_bracket, 1),
            '}' => tokenizer.take(.right_brace, 1),
            '.' => if (tokenizer.is_tripled('.')) tokenizer.take(.ellipsis, 3) else tokenizer.take(.dot, 1),
            ',' => tokenizer.take(.comma, 1),
            ';' => tokenizer.take(.semicolon, 1),
            ':' => tokenizer.take(.colon, 1),
            '~' => tokenizer.take(.tilde, 1),
            else => tokenizer.operator(),
        };
    }

    /// A sign of one to three characters. Most of them have a form that ends in `=`.
    fn operator(tokenizer: *Tokenizer) Token {
        const first = tokenizer.peek(0);
        if (first == tokenizer.peek(1)) if (tokenizer.doubled(first)) |token| return token;
        return switch (first) {
            '+' => tokenizer.with_equal(1, .plus, .plus_equal),
            '-' => if (tokenizer.peek(1) == '>') tokenizer.take(.arrow, 2) else tokenizer.with_equal(1, .minus, .minus_equal),
            '%' => tokenizer.with_equal(1, .percent, .percent_equal),
            '&' => tokenizer.with_equal(1, .ampersand, .ampersand_equal),
            '|' => tokenizer.with_equal(1, .bar, .bar_equal),
            '^' => tokenizer.with_equal(1, .caret, .caret_equal),
            '=' => tokenizer.with_equal(1, .equal, .equal_equal),
            '*' => tokenizer.with_equal(1, .star, .star_equal),
            '/' => tokenizer.with_equal(1, .slash, .slash_equal),
            '<' => tokenizer.with_equal(1, .less, .less_equal),
            '>' => tokenizer.with_equal(1, .greater, .greater_equal),
            '!' => if (tokenizer.peek(1) == '=') tokenizer.take(.bang_equal, 2) else tokenizer.unexpected(),
            else => tokenizer.unexpected(),
        };
    }

    /// The sign that starts with this character twice, or null when there is none.
    fn doubled(tokenizer: *Tokenizer, character: u8) ?Token {
        return switch (character) {
            '*' => tokenizer.take(.star_star, 2),
            '/' => tokenizer.with_equal(2, .slash_slash, .slash_slash_equal),
            '<' => tokenizer.with_equal(2, .less_less, .less_less_equal),
            '>' => tokenizer.with_equal(2, .greater_greater, .greater_greater_equal),
            else => null,
        };
    }

    /// The sign of `len` characters, or the longer one with a `=` after it.
    fn with_equal(tokenizer: *Tokenizer, len: u32, plain: Kind, equal: Kind) Token {
        return if (tokenizer.peek(len) == '=') tokenizer.take(equal, len + 1) else tokenizer.take(plain, len);
    }

    fn unexpected(tokenizer: *Tokenizer) Token {
        tokenizer.mistake = if (tokenizer.peek(0) == '\\') .backslash else .character;
        return tokenizer.take(.invalid, 1);
    }
};

/// As `Tokenizer.next`, for the scanner, with `end_of_file` at the end. Without a call and an optional for each token, a
/// parse is faster.
pub inline fn read_token(tokenizer: *Tokenizer) Token {
    tokenizer.skip_space();
    if (tokenizer.at >= tokenizer.source.len) return tokenizer.end_token(.end_of_file, tokenizer.at);
    const byte = tokenizer.peek(0);
    if (std.ascii.isAlphabetic(byte) or byte == '_' or byte >= 0x80) return tokenizer.word();
    if (std.ascii.isDigit(byte) or (byte == '.' and std.ascii.isDigit(tokenizer.peek(1)))) return tokenizer.number();
    return switch (byte) {
        '\n' => tokenizer.take(.newline, 1),
        '"', '\'' => tokenizer.string(tokenizer.at, .string),
        '#' => tokenizer.comment(),
        else => tokenizer.sign(),
    };
}

/// The token that starts at the offset, with the name after it when it is a dot. It is empty when no token starts there.
pub fn find_range(source: []const u8, at: u32) Range {
    var tokenizer: Tokenizer = .init(source);
    tokenizer.at = at;
    const token = tokenizer.next() orelse return .{ .start = at, .end = at };
    if (token.start != at or token.kind == .newline) return .{ .start = at, .end = at };
    if (token.kind != .dot) return token.range();
    while (tokenizer.next()) |after| {
        // Inside brackets the name can stand on a later line.
        if (after.kind == .newline or after.kind == .comment) continue;
        return if (after.kind == .identifier) .{ .start = at, .end = after.end } else token.range();
    }
    return token.range();
}

fn string_prefix(text: []const u8) ?Kind {
    if (std.mem.eql(u8, text, "r")) return .string;
    if (std.mem.eql(u8, text, "b") or std.mem.eql(u8, text, "rb") or std.mem.eql(u8, text, "br")) return .bytes;
    return null;
}

pub inline fn is_word_byte(byte: u8) bool {
    return word_bytes[byte];
}

/// The bytes that can follow the first one of an identifier. Those of a longer code point are checked
/// later, all at once.
const word_bytes: [256]bool = blk: {
    var table: [256]bool = @splat(false);
    for (0..256) |byte| table[byte] = std.ascii.isAlphanumeric(byte) or byte == '_' or byte >= 0x80;
    break :blk table;
};

/// Whether each code point beyond ASCII is a letter of Unicode.
fn is_identifier(text: []const u8) bool {
    var iterator: characters.Iterator = .{ .text = text };
    while (iterator.next()) |found| {
        if (found.value >= 0x80 and !letters.is_letter(found.value)) return false;
    }
    return true;
}
