//! The replacement of `regex.sub`: a text in which `\1` or `\g<name>` stands for what a group matched.
const std = @import("std");
const stdx = @import("stdx");
const evaluator_module = @import("../run/evaluator.zig");
const message = @import("../run/message.zig");
const pattern_module = @import("regex_pattern.zig");
const search_module = @import("regex_search.zig");
const string_format = @import("string_format.zig");
const text_builder = @import("../value/text_builder.zig");
const value_module = @import("../value/value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Pattern = pattern_module.Pattern;
const Value = value_module.Value;

pub const Template = struct {
    parts: []const Part,
    /// What the matches must know: the groups, or only the whole match.
    captures: stdx.regex.Captures,

    const Part = struct {
        text: []const u8,
        /// The group whose text follows.
        group: ?u32 = null,
    };

    /// Reads the replacement. The parts lie in the scratch memory, and point into `source`.
    pub fn parse(evaluator: *Evaluator, pattern: *const Pattern, source: []const u8) Error!Template {
        try evaluator.spend_bytes(source.len);
        // Each `\` ends one part, and the end of the text ends the last one.
        const parts = try evaluator.heap.allocate_scratch(Part, std.mem.countScalar(u8, source, '\\') + 1);
        try evaluator.spend(parts.len);
        var parser: Parser = .{ .evaluator = evaluator, .pattern = pattern, .rest = source };
        var len: usize = 0;
        var last_group: u32 = 0;
        while (try parser.next()) |part| : (len += 1) {
            parts[len] = part;
            last_group = @max(last_group, part.group orelse 0);
        }
        return .{ .parts = parts[0..len], .captures = if (last_group > 0) .groups else .span };
    }

    /// The text of `matches`, with the replacement in place of each match.
    pub fn replace(template: Template, matches: *search_module.Matches) Error!Value {
        var builder: text_builder.TextBuilder = .init(&matches.evaluator.heap);
        var copied: usize = 0;
        while (try matches.next()) |span| {
            try append(matches.evaluator, &builder, matches.text[copied..span.start]);
            try template.write(matches, &builder);
            copied = span.end;
        }
        try append(matches.evaluator, &builder, matches.text[copied..]);
        return .from_object(try builder.finish());
    }

    /// Adds the replacement for the last match.
    fn write(template: Template, matches: *const search_module.Matches, builder: *text_builder.TextBuilder) Error!void {
        try matches.evaluator.spend(template.parts.len);
        for (template.parts) |part| {
            try append(matches.evaluator, builder, part.text);
            const span = matches.group(part.group orelse continue) orelse continue;
            try append(matches.evaluator, builder, span.slice(matches.text));
        }
    }
};

/// Adds a text, and counts its bytes.
fn append(evaluator: *Evaluator, builder: *text_builder.TextBuilder, text: []const u8) Error!void {
    try evaluator.spend_bytes(text.len);
    try builder.append(text);
}

const Parser = struct {
    evaluator: *Evaluator,
    pattern: *const Pattern,
    rest: []const u8,

    fn next(parser: *Parser) Error!?Template.Part {
        if (parser.rest.len == 0) return null;
        const at = std.mem.findScalar(u8, parser.rest, '\\') orelse {
            defer parser.rest = "";
            return .{ .text = parser.rest };
        };
        const before = parser.rest[0..at];
        const escape = parser.rest[at + 1 ..];
        if (escape.len == 0) return parser.refuse("a \"\\\" ends the replacement: write \"\\\\\" for the character itself");
        switch (escape[0]) {
            '\\' => {
                const text = parser.rest[0 .. at + 1];
                parser.rest = escape[1..];
                return .{ .text = text };
            },
            '1'...'9' => return .{ .text = before, .group = try parser.take_number(escape) },
            'g' => return .{ .text = before, .group = try parser.take_name(escape[1..]) },
            else => return parser.refuse("a \"\\\" in the replacement starts no group: write \"\\\\\" for the character itself, \"\\1\" or \"\\g<name>\" for a group, or \"\\g<0>\" for the whole match"),
        }
    }

    /// Reads a number of one or two digits.
    fn take_number(parser: *Parser, escape: []const u8) Error!u32 {
        const len = std.mem.findNone(u8, escape, "0123456789") orelse escape.len;
        // Python reads three digits as the code of a character.
        if (len > 2) return parser.refuse("a group in the replacement has more than two digits: write \"\\g<1>\" before a digit");
        parser.rest = escape[len..];
        return parser.group_of(escape[0..len]);
    }

    /// Reads `<name>` or `<number>`.
    fn take_name(parser: *Parser, escape: []const u8) Error!u32 {
        const end = std.mem.findScalar(u8, escape, '>') orelse escape.len;
        if (end == escape.len or escape[0] != '<') return parser.refuse("a \"\\g\" in the replacement needs a group after it, such as \"\\g<1>\"");
        parser.rest = escape[end + 1 ..];
        return parser.group_of(escape[1..end]);
    }

    fn group_of(parser: *Parser, name: []const u8) Error!u32 {
        if (string_format.decimal(name)) |group| {
            if (group <= parser.pattern.group_count()) return @intCast(group);
        } else {
            try parser.evaluator.spend(parser.pattern.names.len);
            if (parser.pattern.find_group(name)) |group| return group;
        }
        return parser.evaluator.fail("{f}: the pattern has no group \"{s}\"", .{ message.function("sub"), name });
    }

    fn refuse(parser: *Parser, reason: []const u8) Error {
        return parser.evaluator.fail("{f}: {s}", .{ message.function("sub"), reason });
    }
};
