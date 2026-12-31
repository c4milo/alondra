//! The tokens of Starlark.
const std = @import("std");

pub const Kind = enum(u8) {
    end_of_file,
    newline,
    indent,
    outdent,

    identifier,
    integer,
    float,
    string,
    bytes,

    plus,
    minus,
    star,
    slash,
    slash_slash,
    percent,
    star_star,
    tilde,
    ampersand,
    bar,
    caret,
    less_less,
    greater_greater,
    dot,
    ellipsis,
    comma,
    equal,
    semicolon,
    colon,
    arrow,
    left_parenthesis,
    right_parenthesis,
    left_bracket,
    right_bracket,
    left_brace,
    right_brace,
    less,
    greater,
    greater_equal,
    less_equal,
    equal_equal,
    bang_equal,
    plus_equal,
    minus_equal,
    star_equal,
    slash_equal,
    slash_slash_equal,
    percent_equal,
    ampersand_equal,
    bar_equal,
    caret_equal,
    less_less_equal,
    greater_greater_equal,

    keyword_and,
    keyword_break,
    keyword_continue,
    keyword_def,
    keyword_elif,
    keyword_else,
    keyword_for,
    keyword_if,
    keyword_in,
    keyword_lambda,
    keyword_load,
    keyword_not,
    keyword_or,
    keyword_pass,
    keyword_return,
    /// A word that Starlark keeps for later, such as `class`.
    reserved,

    // Only `Tokenizer` gives these.

    comment,
    /// A string or bytes literal without its last quote. It ends where its line ends, or, with three quotes, where the
    /// source ends.
    unterminated_string,
    /// Text that is no token of Starlark, such as `$` or `12ab`.
    invalid,

    /// How a failure names the token.
    pub fn text(kind: Kind) []const u8 {
        const name = @tagName(kind);
        if (std.mem.cutPrefix(u8, name, "keyword_")) |word| return word;
        for (signs) |sign| {
            if (sign.@"1" == kind) return sign.@"0";
        }
        return switch (kind) {
            .end_of_file => "end of file",
            .integer => "int literal",
            .float => "float literal",
            .string => "string literal",
            .bytes => "bytes literal",
            .reserved => "reserved word",
            else => name,
        };
    }

    /// Whether the token starts a statement with a block, when it is the first one of a statement.
    pub fn starts_block(kind: Kind) bool {
        return switch (kind) {
            .keyword_def, .keyword_if, .keyword_elif, .keyword_else, .keyword_for => true,
            else => false,
        };
    }
};

/// Every sign, in the quotes that a failure puts around it.
const signs = [_]struct { []const u8, Kind }{
    .{ "'+'", .plus },             .{ "'-'", .minus },             .{ "'*'", .star },
    .{ "'/'", .slash },            .{ "'//'", .slash_slash },      .{ "'%'", .percent },
    .{ "'**'", .star_star },       .{ "'~'", .tilde },             .{ "'&'", .ampersand },
    .{ "'|'", .bar },              .{ "'^'", .caret },             .{ "'<<'", .less_less },
    .{ "'>>'", .greater_greater }, .{ "'.'", .dot },               .{ "','", .comma },
    .{ "'='", .equal },            .{ "';'", .semicolon },         .{ "':'", .colon },
    .{ "'->'", .arrow },           .{ "'('", .left_parenthesis },  .{ "')'", .right_parenthesis },
    .{ "'['", .left_bracket },     .{ "']'", .right_bracket },     .{ "'{'", .left_brace },
    .{ "'}'", .right_brace },      .{ "'<'", .less },              .{ "'>'", .greater },
    .{ "'>='", .greater_equal },   .{ "'<='", .less_equal },       .{ "'=='", .equal_equal },
    .{ "'!='", .bang_equal },      .{ "'+='", .plus_equal },       .{ "'-='", .minus_equal },
    .{ "'*='", .star_equal },      .{ "'/='", .slash_equal },      .{ "'//='", .slash_slash_equal },
    .{ "'%='", .percent_equal },   .{ "'&='", .ampersand_equal },  .{ "'|='", .bar_equal },
    .{ "'^='", .caret_equal },     .{ "'<<='", .less_less_equal }, .{ "'>>='", .greater_greater_equal },
    .{ "'...'", .ellipsis },
};

pub const keywords: std.StaticStringMap(Kind) = .initComptime(.{
    .{ "and", .keyword_and },       .{ "break", .keyword_break }, .{ "continue", .keyword_continue },
    .{ "def", .keyword_def },       .{ "elif", .keyword_elif },   .{ "else", .keyword_else },
    .{ "for", .keyword_for },       .{ "if", .keyword_if },       .{ "in", .keyword_in },
    .{ "lambda", .keyword_lambda }, .{ "load", .keyword_load },   .{ "not", .keyword_not },
    .{ "or", .keyword_or },         .{ "pass", .keyword_pass },   .{ "return", .keyword_return },
    .{ "as", .reserved },           .{ "assert", .reserved },     .{ "async", .reserved },
    .{ "await", .reserved },        .{ "class", .reserved },      .{ "del", .reserved },
    .{ "except", .reserved },       .{ "finally", .reserved },    .{ "from", .reserved },
    .{ "global", .reserved },       .{ "import", .reserved },     .{ "is", .reserved },
    .{ "nonlocal", .reserved },     .{ "raise", .reserved },      .{ "try", .reserved },
    .{ "while", .reserved },        .{ "with", .reserved },       .{ "yield", .reserved },
});

/// A part of a source, as offsets of bytes.
pub const Range = struct {
    start: u32 = 0,
    /// The offset of the byte after the last one.
    end: u32 = 0,

    pub fn text(range: Range, source: []const u8) []const u8 {
        return source[range.start..range.end];
    }
};

pub const Token = struct {
    kind: Kind,
    /// The offsets of its bytes in the source.
    start: u32,
    end: u32,

    pub fn text(token: Token, source: []const u8) []const u8 {
        return source[token.start..token.end];
    }

    pub fn range(token: Token) Range {
        return .{ .start = token.start, .end = token.end };
    }
};

test "a failure names a token as the source writes it" {
    try std.testing.expectEqualStrings("'//='", Kind.slash_slash_equal.text());
    try std.testing.expectEqualStrings("lambda", Kind.keyword_lambda.text());
    try std.testing.expectEqualStrings("newline", Kind.newline.text());
}
