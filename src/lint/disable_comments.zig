//! Reads the comments that disable a rule of the linter for one statement: `# alondra: disable=<rule> -- <reason>`.
const std = @import("std");
const comments_module = @import("../format/comments.zig");
const diagnostic = @import("diagnostic.zig");
const evaluator_module = @import("../run/evaluator.zig");
const scanner_module = @import("../syntax/scanner.zig");
const source_excerpt = @import("../run/source_excerpt.zig");
const stack_module = @import("../syntax/stack.zig");
const token_module = @import("../syntax/token.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;

pub const form = "# alondra: disable=<rule> -- <reason>";
const comment_start = "alondra:";

/// The rules that a comment can disable, as the comment names them.
pub const RuleName = enum { @"unused-name", @"unreachable-code", @"unused-expression", complexity };

pub const rule_names_text = blk: {
    var text: []const u8 = "";
    const names = std.enums.values(RuleName);
    for (names, 1..) |name, count| {
        text = text ++ @tagName(name) ++ if (count == names.len) "" else if (count + 1 == names.len) " and " else ", ";
    }
    break :blk text;
};

/// A rule that a comment disables.
const Disable = struct {
    rule_name: RuleName,
    /// The offset of the name in the comment.
    offset: u32,
    /// The statement that it applies to, or only the part before the block of a `def`, an `if` or a `for`.
    start: u32,
    end: u32,
    is_used: bool = false,

    fn ends_before(offset: u32, disable: Disable) bool {
        return disable.end <= offset;
    }
};

/// A mistake in a comment.
const Problem = struct {
    rule: diagnostic.Diagnostic.Rule,
    offset: u32,
    name: []const u8 = "",
};

/// Finds where each statement ends. A block on the line of its `def`, `if` or `for` is not part of that statement, because
/// the formatter moves the block and the comment after it to a line of their own.
const StatementFinder = struct {
    /// Where the statement starts, or null between two statements.
    start: ?u32 = null,
    has_block: bool = false,
    /// The lambdas outside brackets that wait for their colon.
    lambdas: u32 = 0,

    /// Reads the next token of the statement, and says whether the statement ends after it when more code follows on the
    /// line. `depth` is the number of open brackets.
    fn read(finder: *StatementFinder, token: token_module.Token, depth: u32) bool {
        if (finder.start == null) finder.* = .{ .start = token.start, .has_block = token.kind.starts_block() };
        if (depth > 0) return false;
        switch (token.kind) {
            .semicolon => return true,
            .keyword_lambda => finder.lambdas += 1,
            .colon => {
                if (finder.lambdas == 0) return finder.has_block;
                finder.lambdas -= 1;
            },
            else => {},
        }
        return false;
    }
};

pub const DisableComments = struct {
    evaluator: *Evaluator,
    source: []const u8,
    /// In the order of the file. Those from `pending_start` on wait for the end of their statement.
    disables: stack_module.Stack(Disable) = .{},
    pending_start: usize = 0,
    problems: stack_module.Stack(Problem) = .{},

    /// Reads the comments of a file without syntax errors. A comment applies to the last statement before it on its line,
    /// or to the next statement when it stands alone.
    pub fn read(evaluator: *Evaluator, source: []const u8) Error!DisableComments {
        var comments: DisableComments = .{ .evaluator = evaluator, .source = source };
        if (std.mem.find(u8, source, comment_start) == null) return comments;
        var scanner: scanner_module.Scanner = .init(evaluator, source);
        var statement: StatementFinder = .{};
        var is_ended = false;
        var previous: token_module.Token = .{ .kind = .newline, .start = 0, .end = 0 };
        while (previous.kind != .end_of_file) {
            try evaluator.spend(1);
            const token = try scanner.next();
            try comments.read_between(previous.end, token.start);
            previous = token;
            const is_line_end = token.kind == .newline or token.kind == .end_of_file;
            if (is_line_end or is_ended) {
                comments.end_statement(statement.start orelse token.start, token.start);
                statement.start = null;
            }
            is_ended = switch (token.kind) {
                .newline, .indent, .outdent, .end_of_file => false,
                else => statement.read(token, scanner.depth),
            };
        }
        return comments;
    }

    /// Whether a comment disables the rule for the code at the offset. Marks the comment as used.
    pub fn disables_at(comments: *DisableComments, rule_name: RuleName, offset: u32) bool {
        const disables = comments.disables.all();
        const first = std.sort.partitionPoint(Disable, disables, offset, Disable.ends_before);
        for (disables[first..]) |*disable| {
            if (disable.start > offset) return false;
            if (disable.rule_name != rule_name) continue;
            disable.is_used = true;
            return true;
        }
        return false;
    }

    /// The mistakes in the comments, after the last call of `disables_at`.
    pub fn finish(comments: *DisableComments) Error![]const Problem {
        for (comments.disables.all()) |disable| {
            if (!disable.is_used) try comments.add_problem(.{ .rule = .unused_disable, .offset = disable.offset, .name = @tagName(disable.rule_name) });
        }
        return comments.problems.all();
    }

    fn end_statement(comments: *DisableComments, start: u32, end: u32) void {
        for (comments.disables.all()[comments.pending_start..]) |*disable| {
            disable.start = start;
            disable.end = end;
        }
        comments.pending_start = comments.disables.len;
    }

    /// Reads the comments between two tokens.
    fn read_between(comments: *DisableComments, start: u32, end: u32) Error!void {
        var iterator: comments_module.Iterator = .init(comments.source, start, end);
        while (iterator.next()) |comment| {
            try comments.evaluator.spend(1);
            const text = cut_prefix(comment.text[1..], comment_start) orelse continue;
            if (!source_excerpt.is_visible_text(text) or !try comments.read_names(text)) {
                try comments.add_problem(.{ .rule = .invalid_comment, .offset = comments.offset_of(comment.text) });
            }
        }
    }

    /// Reads the text after `alondra:`. Returns false, and disables nothing, when it has another form.
    fn read_names(comments: *DisableComments, text: []const u8) Error!bool {
        const list, const reason = std.mem.cut(u8, cut_prefix(text, "disable=") orelse return false, "--") orelse return false;
        if (trim(reason).len == 0) return false;
        var names = std.mem.splitScalar(u8, list, ',');
        while (names.next()) |name| if (trim(name).len == 0) return false;
        names.reset();
        while (names.next()) |name| {
            try comments.evaluator.spend(1);
            try comments.add_name(trim(name));
        }
        return true;
    }

    fn add_name(comments: *DisableComments, name: []const u8) Error!void {
        const offset = comments.offset_of(name);
        const rule_name = std.meta.stringToEnum(RuleName, name) orelse
            return comments.add_problem(.{ .rule = .unknown_rule, .offset = offset, .name = name });
        // A statement has each rule at most once, which keeps the search of `disables_at` short.
        for (comments.disables.all()[comments.pending_start..]) |disable| {
            if (disable.rule_name == rule_name) return comments.add_problem(.{ .rule = .unused_disable, .offset = offset, .name = name });
        }
        try comments.disables.push(&comments.evaluator.heap, .{ .rule_name = rule_name, .offset = offset, .start = offset, .end = offset });
    }

    fn add_problem(comments: *DisableComments, problem: Problem) Error!void {
        try comments.problems.push(&comments.evaluator.heap, problem);
    }

    /// The offset of a part of the source.
    fn offset_of(comments: *const DisableComments, part: []const u8) u32 {
        return @intCast(part.ptr - comments.source.ptr);
    }
};

/// The text after the prefix, which can have space before it, or null when the text has another start.
fn cut_prefix(text: []const u8, prefix: []const u8) ?[]const u8 {
    return std.mem.cutPrefix(u8, trim(text), prefix);
}

fn trim(text: []const u8) []const u8 {
    return std.mem.trim(u8, text, " \t");
}
