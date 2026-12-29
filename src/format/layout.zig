//! The tokens of a file, with what the formatter must know to lay them out: the spaces between them, which bracket
//! closes which, and the columns that they take on one line.
const std = @import("std");
const stdx = @import("stdx");
const evaluator_module = @import("../run/evaluator.zig");
const limits = @import("../limits.zig");
const parser_expression = @import("../syntax/parser_expression.zig");
const scanner_module = @import("../syntax/scanner.zig");
const stack_module = @import("../syntax/stack.zig");
const token_module = @import("../syntax/token.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Kind = token_module.Kind;

pub const Token = struct {
    kind: Kind,
    start: u32,
    end: u32,
    /// The part of the source that holds the comments to write before the token. It can also hold a comma or an
    /// operator, because a comment before a comma moves behind it, and one after an operator moves before it.
    gap_start: u32,
    gap_end: u32,
    /// The columns of the token if the whole file were one line. Only the first line of a string counts.
    flat_start: u32 = 0,
    flat_end: u32 = 0,
    /// The reasons for a line break from the start of the file: comments, strings of several lines, and commas before a
    /// closing bracket. `breaks_before` counts those in the gap of this token too, and `breaks_after` also the token.
    breaks_before: u32 = 0,
    breaks_after: u32 = 0,
    /// The index of the closing bracket, for an opening one.
    match: u32 = 0,
    role: Role = .none,
    /// The token is `not in`, which the scanner reads as two. It starts at its `in`.
    is_not_in: bool = false,
    has_space: bool = false,
    /// A backslash and a line end stand before the token, outside all brackets.
    is_continued: bool = false,
    bracket: Bracket = .none,
    /// Whether the brackets that open here, or some inside them, are a good place to break.
    holds_break: bool = false,

    /// What a sign, a keyword, a comma or a colon does.
    pub const Role = union(enum) {
        none,
        /// The operator has one operand, as in `-x` and `*names`.
        unary,
        /// How tightly an operator inside brackets binds.
        operator: u8,
        /// `for` or `if` starts a clause of a comprehension.
        clause,
        /// The comma ends an item of its bracket.
        separator,
        slice_colon,
        /// The colon ends the first line of a `def`, `if`, `elif`, `else` or `for`.
        header_end,
    };

    /// What an opening bracket holds.
    pub const Bracket = enum {
        none,
        /// The items of a call, a list, a dict, a tuple or a `def`.
        items,
        /// An index, a slice, or the parameters of a type.
        subscript,
        comprehension,
        /// One expression in parentheses.
        group,
    };

    pub fn text(token: *const Token, source: []const u8) []const u8 {
        return if (token.is_not_in) "not in" else source[token.start..token.end];
    }

    pub fn precedence(token: *const Token) ?u8 {
        return switch (token.role) {
            .operator => |operator_precedence| operator_precedence,
            else => null,
        };
    }

    /// Whether the token, at this index, opens brackets that are a good place to break. Empty ones are not, and `x[a]`
    /// breaks only when it does not fit by itself, or when `must_break` says so.
    pub fn can_break(token: *const Token, index: usize) bool {
        return switch (token.bracket) {
            .none, .subscript => false,
            else => token.match > index + 1,
        };
    }

    /// Whether the token is the first of its line when the line around it breaks.
    pub fn starts_broken_line(token: *const Token) bool {
        return token.role == .operator or token.role == .clause;
    }

    /// Whether the token is a string of several lines.
    pub fn is_multiline(token: *const Token) bool {
        return token.breaks_after != token.breaks_before;
    }
};

const brackets_max = 2 * limits.nesting_max;
/// The precedence of `if` and `else` in an expression. They bind less tightly than each operator.
const conditional_precedence = 0;

/// An open bracket, or the statement around them all.
const Level = struct {
    /// The index of the opening bracket.
    opener: u32 = 0,
    /// The lambdas whose colon has not come yet.
    lambdas: u32 = 0,
    commas: u32 = 0,
    has_clause: bool = false,
    /// `for` has come, and its `in` has not.
    is_in_target: bool = false,
    /// Whether brackets inside this one are a good place to break.
    holds_break: bool = false,
};

const Reader = struct {
    evaluator: *Evaluator,
    source: []const u8,
    tokens: stack_module.Stack(Token) = .{},
    levels: [brackets_max + 1]Level = undefined,
    depth: usize = 0,
    /// Whether the line starts with a keyword such as `if`, and its colon has not come yet.
    is_in_header: bool = false,

    fn level(reader: *Reader) *Level {
        return &reader.levels[reader.depth];
    }

    fn add(reader: *Reader, scanned: token_module.Token) Error!void {
        var token: Token = .{ .kind = scanned.kind, .start = scanned.start, .end = scanned.end, .gap_start = scanned.start, .gap_end = scanned.start };
        token.is_not_in = scanned.kind == .keyword_in and reader.remove_not();
        const previous: ?*const Token = if (reader.tokens.len == 0) null else &reader.tokens.items[reader.tokens.len - 1];
        if (previous) |before| {
            // `formatter.zig` writes the comments between two lines.
            if (!ends_line(before.kind) or before.kind == .semicolon) token.gap_start = if (before.role == .separator) before.gap_start else before.end;
            token.flat_start = before.flat_end;
            token.breaks_before = before.breaks_after;
        }
        const gap = reader.source[token.gap_start..token.gap_end];
        token.is_continued = reader.depth == 0 and std.mem.findScalar(u8, gap, '\\') != null;
        try reader.classify(&token, previous);
        if (previous) |before| token.has_space = needs_space(before, &token);
        reader.place_comments(&token);
        token.flat_start += @intFromBool(token.has_space);
        const line = std.mem.sliceTo(token.text(reader.source), '\n');
        token.flat_end = token.flat_start + columns_of(reader.evaluator, line);
        const is_multiline = (token.kind == .string or token.kind == .bytes) and line.len < token.end - token.start;
        token.breaks_after = token.breaks_before + @intFromBool(is_multiline);
        try reader.tokens.push(&reader.evaluator.heap, token);
    }

    /// Removes the last token when it is a `not`. The gap of `not in` then starts at the operand before it, so it also has
    /// the comments behind the `not`.
    fn remove_not(reader: *Reader) bool {
        const last = reader.tokens.len - 1;
        if (reader.tokens.items[last].kind != .keyword_not) return false;
        reader.tokens.len = last;
        return true;
    }

    /// Finds the role of the token, and keeps the level up to date.
    fn classify(reader: *Reader, token: *Token, previous: ?*const Token) Error!void {
        const starts_line = if (previous) |before| ends_line(before.kind) else true;
        if (starts_line) reader.is_in_header = is_compound(token.kind);
        if (is_sign(token.kind) and (starts_line or !is_operand_end(previous.?.kind))) token.role = .unary;
        const current = reader.level();
        switch (token.kind) {
            .left_parenthesis, .left_bracket, .left_brace => try reader.open(token, previous),
            .right_parenthesis, .right_bracket, .right_brace => reader.close(token, previous.?),
            .keyword_lambda => current.lambdas += 1,
            .colon => reader.classify_colon(token),
            .comma => if (reader.depth > 0 and current.lambdas == 0 and !current.has_clause) {
                token.role = .separator;
                current.commas += 1;
            },
            else => if (reader.depth > 0) reader.classify_operator(token),
        }
    }

    fn open(reader: *Reader, token: *Token, previous: ?*const Token) Error!void {
        const is_suffix = if (previous) |before| is_operand_end(before.kind) or before.kind == .keyword_load else false;
        token.bracket = switch (token.kind) {
            .left_bracket => if (is_suffix) .subscript else .items,
            // `close` changes it for a tuple.
            .left_parenthesis => if (is_suffix) .items else .group,
            else => .items,
        };
        if (reader.depth == brackets_max) return reader.evaluator.fail_syntax(token.start, "the code nests more than {d} deep", .{limits.nesting_max});
        reader.depth += 1;
        reader.level().* = .{ .opener = @intCast(reader.tokens.len) };
    }

    fn close(reader: *Reader, token: *Token, previous: *const Token) void {
        std.debug.assert(reader.depth > 0);
        const closed = reader.level();
        const opener = &reader.tokens.items[closed.opener];
        std.debug.assert(opener.bracket != .none);
        std.debug.assert(opener.match == 0);
        const is_tuple = opener.bracket == .group and (closed.commas > 0 or previous == opener);
        // The comma of `(a,)` and of `x[a,]` makes a tuple, so it says nothing about the layout.
        const needs_comma = closed.commas == 1 and (is_tuple or opener.bracket == .subscript);
        if (previous.role == .separator and !needs_comma) token.breaks_before += 1;
        if (is_tuple) opener.bracket = .items;
        if (closed.has_clause) opener.bracket = .comprehension;
        opener.match = @intCast(reader.tokens.len);
        opener.holds_break = closed.holds_break or opener.can_break(closed.opener);
        reader.depth -= 1;
        if (opener.holds_break) reader.level().holds_break = true;
    }

    fn classify_colon(reader: *Reader, token: *Token) void {
        const current = reader.level();
        if (current.lambdas > 0) {
            current.lambdas -= 1;
        } else if (reader.depth == 0) {
            if (reader.is_in_header) token.role = .header_end;
            reader.is_in_header = false;
        } else if (reader.tokens.items[current.opener].bracket == .subscript) {
            token.role = .slice_colon;
        }
    }

    fn classify_operator(reader: *Reader, token: *Token) void {
        const current = reader.level();
        switch (token.kind) {
            .keyword_for => {
                token.role = .clause;
                current.has_clause = true;
                current.is_in_target = true;
            },
            .keyword_if => if (current.has_clause) {
                token.role = .clause;
            } else {
                token.role = .{ .operator = conditional_precedence };
            },
            .keyword_else => token.role = .{ .operator = conditional_precedence },
            .keyword_in => {
                if (!current.is_in_target) token.role = role_of(.keyword_in);
                current.is_in_target = false;
            },
            // It is an operator of two operands only as a part of `not in`.
            .keyword_not => {},
            else => if (token.role != .unary) {
                token.role = role_of(token.kind);
            },
        }
    }

    /// Counts the comments before the token, or gives them to the operator before it.
    fn place_comments(reader: *Reader, token: *Token) void {
        if (token.role == .separator) {
            // The comments before a comma move behind it.
            token.gap_end = token.gap_start;
            return;
        }
        const gap = reader.source[token.gap_start..token.gap_end];
        const has_comment = std.mem.findScalar(u8, gap, '#') != null;
        const breaks: u32 = @intFromBool(has_comment);
        token.breaks_before += breaks;
        if (reader.tokens.len > 0) {
            const before = &reader.tokens.items[reader.tokens.len - 1];
            if (before.starts_broken_line()) {
                before.breaks_before += breaks;
                before.breaks_after += breaks;
                before.gap_end = token.gap_end;
                token.gap_start = token.gap_end;
            }
        }
    }
};

/// The role of a token as an operator of two operands, or `.none` when it is no such operator.
fn role_of(kind: Kind) Token.Role {
    const precedence = parser_expression.precedence_of(kind) orelse return .none;
    return .{ .operator = precedence + conditional_precedence + 1 };
}

/// The tokens of a source without syntax errors, in the scratch memory.
pub fn read(evaluator: *Evaluator, source: []const u8) Error![]const Token {
    const reader = try evaluator.heap.create_scratch(Reader, .{ .evaluator = evaluator, .source = source });
    reader.levels[0] = .{};
    // A stack that grows would leave its smaller copies in the heap.
    reader.tokens.items = try evaluator.heap.allocate_scratch(Token, try count_tokens(evaluator, source));
    var scanner: scanner_module.Scanner = .init(evaluator, source);
    for (0..reader.tokens.items.len) |_| {
        try evaluator.spend(1);
        try reader.add(try scanner.next());
    }
    std.debug.assert(reader.depth == 0);
    return reader.tokens.all();
}

fn count_tokens(evaluator: *Evaluator, source: []const u8) Error!usize {
    var scanner: scanner_module.Scanner = .init(evaluator, source);
    var count: usize = 1;
    while ((try scanner.next()).kind != .end_of_file) count += 1;
    return count;
}

/// The columns of a text without line ends. Each code point takes one.
pub fn columns_of(evaluator: *const Evaluator, text: []const u8) u32 {
    return @intCast(stdx.unicode.utf8.character_count(text, evaluator.options.features).?);
}

/// Whether the token ends a statement, or starts or ends a block.
fn ends_line(kind: Kind) bool {
    return switch (kind) {
        .newline, .indent, .outdent, .semicolon => true,
        else => false,
    };
}

fn is_compound(kind: Kind) bool {
    return switch (kind) {
        .keyword_def, .keyword_if, .keyword_elif, .keyword_else, .keyword_for => true,
        else => false,
    };
}

/// Whether an operand can stand after the sign alone, as in `-x` and `*names`.
fn is_sign(kind: Kind) bool {
    return switch (kind) {
        .plus, .minus, .tilde, .star, .star_star => true,
        else => false,
    };
}

/// Whether a value can end with the token. After one, `(` starts a call and `-` subtracts.
fn is_operand_end(kind: Kind) bool {
    return switch (kind) {
        .identifier, .integer, .float, .string, .bytes, .ellipsis => true,
        .right_parenthesis, .right_bracket, .right_brace => true,
        else => false,
    };
}

fn needs_space(previous: *const Token, token: *const Token) bool {
    if (previous.bracket != .none or previous.role == .unary or previous.role == .slice_colon or previous.kind == .dot) return false;
    return switch (token.kind) {
        .right_parenthesis, .right_bracket, .right_brace, .comma, .semicolon, .colon => false,
        // The scanner would read `1.` as a float.
        .dot => previous.kind == .integer,
        .left_parenthesis, .left_bracket => !is_operand_end(previous.kind) and previous.kind != .keyword_load,
        else => true,
    };
}
