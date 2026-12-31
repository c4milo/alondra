//! `"{} {name}".format(…)`.
const std = @import("std");
const arguments_module = @import("../run/arguments.zig");
const evaluator_module = @import("../run/evaluator.zig");
const message = @import("../run/message.zig");
const object = @import("../value/object.zig");
const representation = @import("../value/representation.zig");
const text_builder = @import("../value/text_builder.zig");
const value_module = @import("../value/value.zig");

const Arguments = arguments_module.Arguments;
const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const TextBuilder = text_builder.TextBuilder;
const Value = value_module.Value;

/// How the fields of one format name their positional arguments. A format cannot mix the two ways.
const Numbering = enum { undecided, automatic, manual };

const Formatter = struct {
    evaluator: *Evaluator,
    arguments: *const Arguments,
    /// Nothing here makes another object before the text ends.
    builder: TextBuilder,
    numbering: Numbering = .undecided,
    next: usize = 0,

    /// Writes the text before the next field, and gives what follows its `{`, or null at the end.
    fn write_literal(formatter: *Formatter, format_text: []const u8) Error!?[]const u8 {
        var rest = format_text;
        while (find_brace(rest)) |at| {
            try formatter.builder.append(rest[0..at]);
            const brace = rest[at];
            rest = rest[at + 1 ..];
            const is_doubled = rest.len > 0 and rest[0] == brace;
            if (!is_doubled and brace == '{') return rest;
            if (!is_doubled) return formatter.evaluator.fail("{f}: single '}}' in format", .{message.function("format")});
            try formatter.builder.append_byte(brace);
            rest = rest[1..];
        }
        try formatter.builder.append(rest);
        return null;
    }

    /// Writes one field: `name!conversion:specification`, each part optional.
    fn write_field(formatter: *Formatter, field: []const u8) Error!void {
        const evaluator = formatter.evaluator;
        try evaluator.spend(1);
        try evaluator.spend_bytes(field.len);
        const name_end = std.mem.findAny(u8, field, "!:") orelse field.len;
        // A `!` after the `:` belongs to the specification, unless a `!` comes first.
        const has_conversion = name_end < field.len and field[name_end] == '!';
        const tail = field[@min(name_end + 1, field.len)..];
        const conversion_end = if (has_conversion) std.mem.findScalar(u8, tail, ':') orelse tail.len else 0;
        const conversion = if (has_conversion) tail[0..conversion_end] else "s";
        const specification = if (has_conversion) tail[@min(conversion_end + 1, tail.len)..] else tail;
        const argument = try formatter.find_argument(field[0..name_end]);
        if (specification.len > 0) {
            return evaluator.fail("format spec features not supported in replacement fields: {s}", .{specification});
        }
        if (std.mem.eql(u8, conversion, "s")) return representation.write_plain(evaluator, &formatter.builder, argument);
        if (std.mem.eql(u8, conversion, "r")) return representation.write(evaluator, &formatter.builder, argument);
        return evaluator.fail("{f}: unknown conversion \"{s}\"", .{ message.function("format"), conversion });
    }

    fn find_argument(formatter: *Formatter, name: []const u8) Error!Value {
        const evaluator = formatter.evaluator;
        if (name.len == 0) {
            if (formatter.numbering == .manual) return evaluator.fail("{f}: cannot switch from manual field specification to automatic field numbering", .{message.function("format")});
            formatter.numbering = .automatic;
            formatter.next += 1;
            return formatter.positional(formatter.next - 1);
        }
        if (decimal(name)) |index| {
            if (formatter.numbering == .automatic) return evaluator.fail("{f}: cannot switch from automatic field numbering to manual field specification", .{message.function("format")});
            formatter.numbering = .manual;
            return formatter.positional(index);
        }
        try evaluator.spend(formatter.arguments.names.len);
        for (formatter.arguments.names, formatter.arguments.named) |known, argument| {
            const text = known.cast(object.String).text();
            if (text.len != name.len) continue;
            try evaluator.spend_bytes(name.len);
            if (std.mem.eql(u8, text, name)) return argument;
        }
        return formatter.refuse_name(name);
    }

    fn positional(formatter: *Formatter, index: usize) Error!Value {
        return formatter.arguments.optional(index) orelse formatter.evaluator.fail("{f}: tuple index out of range", .{message.function("format")});
    }

    fn refuse_name(formatter: *Formatter, name: []const u8) Error {
        const evaluator = formatter.evaluator;
        if (std.mem.findScalar(u8, name, '.') != null) return evaluator.fail("{f}: attribute syntax x.y is not supported in replacement fields: {s}", .{ message.function("format"), name });
        if (std.mem.findScalar(u8, name, '[') != null) return evaluator.fail("{f}: element syntax a[i] is not supported in replacement fields: {s}", .{ message.function("format"), name });
        if (std.mem.findScalar(u8, name, '{') != null) return evaluator.fail("{f}: nested replacement fields not supported", .{message.function("format")});
        return evaluator.fail("{f}: keyword {s} not found", .{ message.function("format"), name });
    }
};

fn find_brace(text: []const u8) ?usize {
    for (text, 0..) |byte, at| {
        if (byte == '{' or byte == '}') return at;
    }
    return null;
}

pub fn decimal(name: []const u8) ?usize {
    for (name) |byte| {
        if (!std.ascii.isDigit(byte)) return null;
    }
    return std.fmt.parseInt(usize, name, 10) catch null;
}

pub fn format(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    var formatter: Formatter = .{ .evaluator = evaluator, .arguments = arguments, .builder = .init(&evaluator.heap) };
    formatter.builder.refuses_unformattable = true;
    var rest = arguments.receiver.cast(object.String).text();
    while (try formatter.write_literal(rest)) |field_start| {
        const end = std.mem.findScalar(u8, field_start, '}') orelse return evaluator.fail("{f}: unmatched '{{' in format", .{message.function("format")});
        try formatter.write_field(field_start[0..end]);
        rest = field_start[end + 1 ..];
    }
    return .from_object(try formatter.builder.finish());
}
