//! Gives the parser its tokens. The tokenizer splits the source, and the scanner leaves out what the parser does not need,
//! finds the blocks from the indentation, and fails at a token with a mistake.
const std = @import("std");
const evaluator_module = @import("../run/evaluator.zig");
const limits = @import("../limits.zig");
const token_module = @import("token.zig");
const tokenizer_module = @import("tokenizer.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Kind = token_module.Kind;
const Token = token_module.Token;

pub const Scanner = struct {
    evaluator: *Evaluator,
    tokenizer: tokenizer_module.Tokenizer,
    /// The open parentheses, brackets and braces. Inside them a line break is only space.
    depth: u32 = 0,
    is_line_start: bool = true,
    /// Set after the newline of the last line, which `next` returns even when the source has none.
    is_last_line_ended: bool = true,
    indentation: [limits.indentation_max]u32 = undefined,
    indentation_len: u32 = 0,
    /// The outdents that `next` has yet to return.
    outdents: u32 = 0,

    pub fn init(evaluator: *Evaluator, source: []const u8) Scanner {
        std.debug.assert(source.len <= limits.source_bytes_max);
        return .{ .evaluator = evaluator, .tokenizer = .init(source) };
    }

    pub fn next(scanner: *Scanner) Error!Token {
        if (scanner.is_line_start and scanner.depth == 0) {
            if (try scanner.start_line()) |token| return token;
        }
        if (scanner.outdents > 0) {
            scanner.outdents -= 1;
            return scanner.empty(.outdent);
        }
        while (scanner.tokenizer.at < scanner.tokenizer.source.len) {
            const token = tokenizer_module.read_token(&scanner.tokenizer);
            switch (token.kind) {
                .comment => continue,
                .end_of_file => break,
                .newline => {
                    if (scanner.depth > 0) continue;
                    scanner.is_line_start = true;
                    scanner.is_last_line_ended = true;
                    return token;
                },
                .left_parenthesis, .left_bracket, .left_brace => scanner.depth += 1,
                .right_parenthesis, .right_bracket, .right_brace => {
                    if (scanner.depth == 0) return scanner.fail(token.start, "unexpected {s}", .{token.kind.text()});
                    scanner.depth -= 1;
                },
                .unterminated_string, .invalid => return scanner.refuse(token),
                else => {},
            }
            scanner.is_last_line_ended = false;
            return token;
        }
        return scanner.end_file();
    }

    fn empty(scanner: *const Scanner, kind: Kind) Token {
        return .{ .kind = kind, .start = scanner.tokenizer.at, .end = scanner.tokenizer.at };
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
        if (enclosing != column) return scanner.fail(scanner.tokenizer.at, "unindent does not match any outer indentation level", .{});
        return null;
    }

    fn push_indentation(scanner: *Scanner, column: u32) Error!Token {
        if (scanner.indentation_len == limits.indentation_max) return scanner.fail(scanner.tokenizer.at, "too many levels of indentation", .{});
        scanner.indentation[scanner.indentation_len] = column;
        scanner.indentation_len += 1;
        return scanner.empty(.indent);
    }

    /// The column of the first statement after `at`. Lines with only space or a comment have none.
    fn measure_indentation(scanner: *Scanner) Error!u32 {
        const tokenizer = &scanner.tokenizer;
        var column: u32 = 0;
        while (tokenizer.at < tokenizer.source.len) {
            switch (tokenizer.source[tokenizer.at]) {
                ' ' => column += 1,
                '\n' => column = 0,
                '\r' => {},
                '\t' => {
                    if (!scanner.is_blank_line()) return scanner.fail(scanner.tokenizer.at, "a tab in the indentation, use spaces", .{});
                    scanner.skip_line();
                    continue;
                },
                '#' => {
                    scanner.skip_line();
                    continue;
                },
                else => return column,
            }
            tokenizer.at += 1;
        }
        return 0;
    }

    fn is_blank_line(scanner: *const Scanner) bool {
        const rest = scanner.tokenizer.source[scanner.tokenizer.at..];
        const line = rest[0 .. std.mem.findScalar(u8, rest, '\n') orelse rest.len];
        const text = std.mem.trimStart(u8, line, " \t\r");
        return text.len == 0 or text[0] == '#';
    }

    fn skip_line(scanner: *Scanner) void {
        const rest = scanner.tokenizer.source[scanner.tokenizer.at..];
        scanner.tokenizer.at += @intCast(std.mem.findScalar(u8, rest, '\n') orelse rest.len);
    }

    fn refuse(scanner: *Scanner, token: Token) Error {
        const character = scanner.tokenizer.source[token.start];
        return switch (scanner.tokenizer.mistake) {
            .backslash => scanner.fail(token.start, "stray backslash in program", .{}),
            .character => scanner.fail(token.start, "unexpected input character '{f}'", .{std.zig.fmtChar(character)}),
            .identifier => scanner.fail(token.start, "invalid character in an identifier", .{}),
            .exponent => scanner.fail(token.start, "invalid float literal", .{}),
            .number => scanner.fail(token.start, "invalid number literal", .{}),
            .line_end => scanner.fail(token.start, "unexpected newline in string", .{}),
            .source_end => scanner.fail(token.start, "unexpected end of file in string", .{}),
        };
    }

    fn fail(scanner: *Scanner, at: u32, comptime format: []const u8, arguments: anytype) Error {
        return scanner.evaluator.fail_syntax(at, format, arguments);
    }
};
