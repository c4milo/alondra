//! Tests of the tokenizer: it gives the tokens of any source, and never fails.
const std = @import("std");
const alondra = @import("alondra");

const Kind = alondra.TokenKind;
const expect_string = std.testing.expectEqualStrings;

fn expect_tokens(source: []const u8, expected: []const struct { Kind, []const u8 }) !void {
    errdefer std.debug.print("in the source:\n{s}\n", .{source});
    var tokenizer: alondra.Tokenizer = .init(source);
    for (expected) |wanted| {
        const token = tokenizer.next() orelse return error.TooFewTokens;
        try std.testing.expectEqual(wanted[0], token.kind);
        try expect_string(wanted[1], token.text(source));
    }
    try std.testing.expectEqual(null, tokenizer.next());
}

test "comments, line ends and strings are tokens" {
    try expect_tokens("f(a = r'\\'', \"\"\"b\n\"c\"\"\"): # d\n\\\n  1.5 == b'e'\r\n]", &.{
        .{ .identifier, "f" },
        .{ .left_parenthesis, "(" },
        .{ .identifier, "a" },
        .{ .equal, "=" },
        // The backslash keeps the quote in the string, also in a raw one.
        .{ .string, "r'\\''" },
        .{ .comma, "," },
        .{ .string, "\"\"\"b\n\"c\"\"\"" },
        .{ .right_parenthesis, ")" },
        .{ .colon, ":" },
        .{ .comment, "# d" },
        .{ .newline, "\n" },
        // The next line starts with a backslash, which joins it with the one after it.
        .{ .float, "1.5" },
        .{ .equal_equal, "==" },
        .{ .bytes, "b'e'" },
        .{ .newline, "\n" },
        .{ .right_bracket, "]" },
    });
    // A line end inside brackets is a token, and a comment has no carriage return.
    try expect_tokens("[# a\r\n]", &.{ .{ .left_bracket, "[" }, .{ .comment, "# a" }, .{ .newline, "\n" }, .{ .right_bracket, "]" } });
    try expect_tokens("", &.{});
    try expect_tokens(" \t\r", &.{});
}

test "a mistake is a token" {
    try expect_tokens("a = 'b\nc", &.{ .{ .identifier, "a" }, .{ .equal, "=" }, .{ .unterminated_string, "'b" }, .{ .newline, "\n" }, .{ .identifier, "c" } });
    try expect_tokens("rb'b\r\n)", &.{ .{ .unterminated_string, "rb'b" }, .{ .newline, "\n" }, .{ .right_parenthesis, ")" } });
    try expect_tokens("'''a\n'b", &.{.{ .unterminated_string, "'''a\n'b" }});
    try expect_tokens("'a\\", &.{.{ .unterminated_string, "'a\\" }});
    try expect_tokens("$ ! ? \\ a\x00", &.{
        .{ .invalid, "$" },
        .{ .invalid, "!" },
        .{ .invalid, "?" },
        .{ .invalid, "\\" },
        .{ .identifier, "a" },
        .{ .invalid, "\x00" },
    });
    try expect_tokens("12ab 1e 1e+x 0x1g a\u{2192}b", &.{
        .{ .invalid, "12ab" },
        .{ .invalid, "1e" },
        .{ .invalid, "1e+x" },
        // The parser reads the digits, and refuses this one.
        .{ .integer, "0x1g" },
        .{ .invalid, "a\u{2192}b" },
    });
    // The source need not be UTF-8.
    try expect_tokens("\xff\xc3", &.{.{ .invalid, "\xff\xc3" }});
}

test "a host can start at a token" {
    const source = "a = [\"b\", 3]";
    var tokenizer: alondra.Tokenizer = .init(source);
    tokenizer.at = 5;
    try expect_string("\"b\"", tokenizer.next().?.text(source));
}

test "the tokens of any bytes cover all but space, in order" {
    var random_state: std.Random.DefaultPrng = .init(7);
    const random = random_state.random();
    const alphabet = "'\"\\\n\r\t #ab1.e+-xr0(){}[]=<>!$\x00\xff\xc3\xa9";
    for (0..20_000) |_| {
        var bytes: [24]u8 = undefined;
        for (&bytes) |*byte| byte.* = alphabet[random.uintLessThan(usize, alphabet.len)];
        errdefer std.debug.print("in the source: {any}\n", .{bytes});
        var tokenizer: alondra.Tokenizer = .init(&bytes);
        var end: u32 = 0;
        while (tokenizer.next()) |token| {
            try std.testing.expect(token.start >= end and token.end > token.start);
            // A backslash between two tokens hides a line end.
            try std.testing.expectEqual(null, std.mem.findNone(u8, bytes[end..token.start], " \t\r\\\n"));
            end = token.end;
        }
        try std.testing.expectEqual(null, std.mem.findNone(u8, bytes[end..], " \t\r\\\n"));
    }
}
