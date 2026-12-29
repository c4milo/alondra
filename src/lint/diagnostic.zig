//! What the linter reports.
const std = @import("std");
const disable_comments = @import("disable_comments.zig");
const failure = @import("../run/failure.zig");
const source_excerpt = @import("../run/source_excerpt.zig");

/// One probable mistake, or a mistake in a comment that disables a rule. The format `{f}` writes what is wrong, without
/// the position. It adds the name of the rule in brackets when a comment can disable the rule.
pub const Diagnostic = struct {
    rule: Rule,
    position: failure.Position,
    /// The unused name, or the name of the rule in a comment, or an empty text for the other rules. A name from a `load`
    /// or a comment can have any character, also one that is not safe to show. `format` writes `?` in place of such a
    /// character.
    name: []const u8 = "",

    pub const Rule = enum {
        unused_name,
        unreachable_code,
        unused_expression,
        /// A comment that starts with `alondra:` and has another form, no reason, or a character that is not safe to show.
        invalid_comment,
        /// A comment that disables a rule that does not exist.
        unknown_rule,
        /// A comment that disables a rule where nothing breaks it.
        unused_disable,
    };

    pub fn format(diagnostic: Diagnostic, writer: *std.Io.Writer) std.Io.Writer.Error!void {
        switch (diagnostic.rule) {
            .unused_name => {
                try source_excerpt.write_visible(writer, diagnostic.name);
                try writer.writeAll(" is never used");
            },
            .unreachable_code => try writer.writeAll("this code never runs"),
            .unused_expression => try writer.writeAll("the result of this expression is not used"),
            .invalid_comment => try writer.writeAll("the comment must have the form `" ++ disable_comments.form ++ "`, without invisible characters"),
            .unknown_rule => {
                try writer.writeAll("unknown rule ");
                try source_excerpt.write_visible(writer, diagnostic.name);
                try writer.writeAll(": the rules are " ++ disable_comments.rule_names_text);
            },
            .unused_disable => try writer.print("nothing here breaks the rule {s}, so remove it from the comment", .{diagnostic.name}),
        }
        if (rule_name_of(diagnostic.rule)) |name| try writer.print(" [{t}]", .{name});
    }
};

/// The name that a comment disables the rule by, or null for the rules about comments.
pub fn rule_name_of(rule: Diagnostic.Rule) ?disable_comments.RuleName {
    return switch (rule) {
        .unused_name => .@"unused-name",
        .unreachable_code => .@"unreachable-code",
        .unused_expression => .@"unused-expression",
        .invalid_comment, .unknown_rule, .unused_disable => null,
    };
}
