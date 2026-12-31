//! The global functions about numbers, texts and single values.
const std = @import("std");
const arguments_module = @import("../run/arguments.zig");
const attributes = @import("../run/attributes.zig");
const characters = @import("../value/characters.zig");
const evaluator_module = @import("../run/evaluator.zig");
const integer = @import("../value/integer.zig");
const interpolation = @import("interpolation.zig");
const iteration = @import("../value/iteration.zig");
const letters = @import("../value/letters.zig");
const limits = @import("../limits.zig");
const message = @import("../run/message.zig");
const object = @import("../value/object.zig");
const operators = @import("../run/operators.zig");
const representation = @import("../value/representation.zig");
const text_builder = @import("../value/text_builder.zig");
const value_module = @import("../value/value.zig");

const Arguments = arguments_module.Arguments;
const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const TextBuilder = text_builder.TextBuilder;
const Value = value_module.Value;

pub const functions = struct {
    pub fn abs(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        const value = arguments.positional[0];
        if (value.as(object.Float)) |number| return evaluator.heap.new_float(@abs(number.number));
        if (value.kind() != .integer) return evaluator.fail("{f}: got {f}, want {f}", .{ message.function("abs"), message.got(value.type_name()), message.want("int or float") });
        const is_negative = integer.order(value, .from_small(0)) == .lt;
        return if (is_negative) integer.negate(evaluator, value) else value;
    }

    pub fn @"bool"(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 0, 1);
        return .from_bool(if (arguments.optional(0)) |value| value.is_truthy() else false);
    }

    pub fn bytes(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        const value = arguments.positional[0];
        if (value.is_kind(.bytes)) return value;
        var builder: TextBuilder = .init(&evaluator.heap);
        if (value.as(object.String)) |string| {
            try append_repaired(&builder, string.text());
            return .from_object(try builder.finish_bytes());
        }
        if (!iteration.is_iterable(value)) return evaluator.fail("{f}: got {f}, want {f}", .{ message.function("bytes"), message.got(value.type_name()), message.want("string, bytes, or iterable of ints") });
        const result = try evaluator.heap.new_bytes_buffer(iteration.count(value).?);
        var iterator: iteration.Iterator = try .init(evaluator, value, "bytes");
        defer iterator.end();
        for (@constCast(result.text()), 0..) |*byte, index| {
            const element = (try iterator.next()).?;
            if (element.kind() != .integer) return evaluator.fail("{f}: at index {d}, got {f}, want {f}", .{ message.function("bytes"), index, message.got(element.type_name()), message.want("int") });
            const number = integer.to_i64(element) orelse -1;
            if (number < 0 or number > 255) {
                return evaluator.fail("{f}: at index {d}, {s} out of range (want value in unsigned 8-bit range)", .{ message.function("bytes"), index, try evaluator.representation_of(element) });
            }
            byte.* = @intCast(number);
        }
        return .from_object(result);
    }

    pub fn chr(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        const value = arguments.positional[0];
        if (value.kind() != .integer) return evaluator.fail("{f}: got {f}, want {f}", .{ message.function("chr"), message.got(value.type_name()), message.want("int") });
        const number = integer.to_i64(value) orelse return evaluator.fail("{f}: {f} out of range", .{ message.function("chr"), message.argument(0, try evaluator.representation_of(value)) });
        if (number < 0) return evaluator.fail("{f}: {f} {d} out of range (<0)", .{ message.function("chr"), message.argument_phrase(0, "Unicode code point"), number });
        if (number > 0x10ffff) return evaluator.fail("{f}: {f} U+{X} out of range (>0x10FFFF)", .{ message.function("chr"), message.argument_phrase(0, "Unicode code point"), @as(u64, @intCast(number)) });
        if (number < 0x80) return characters.one_byte(@intCast(number));
        var builder: TextBuilder = .init(&evaluator.heap);
        try builder.append_code_point(@intCast(number));
        return .from_object(try builder.finish());
    }

    pub fn fail(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        var builder: TextBuilder = .init(&evaluator.heap);
        try write_all(&builder, evaluator, arguments);
        return evaluator.fail("{f}: {s}", .{ message.function("fail"), builder.written() });
    }

    pub fn float(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 0, 1);
        const value = arguments.optional(0) orelse return evaluator.heap.new_float(0);
        return switch (value.kind()) {
            .float => value,
            .boolean => evaluator.heap.new_float(if (value == .true) 1 else 0),
            .integer => evaluator.heap.new_float(try operators.to_f64(evaluator, value)),
            .string => evaluator.heap.new_float(try parse_float(evaluator, value.cast(object.String).text())),
            else => evaluator.fail("{f} got {f}, want {f}", .{ message.function("float"), message.got(value.type_name()), message.want("number or string") }),
        };
    }

    pub fn getattr(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 2, 3);
        const name = arguments.positional[1].as(object.String) orelse return arguments.refuse_type(evaluator, 1, "string");
        const value = arguments.positional[0];
        return try attributes.find(evaluator, value, name) orelse arguments.optional(2) orelse
            evaluator.fail("{f}: {s} has no .{f} field or method", .{ message.function("getattr"), value.type_name(), message.argument(1, name.text()) });
    }

    pub fn hasattr(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 2, 2);
        const name = arguments.positional[1].as(object.String) orelse return arguments.refuse_type(evaluator, 1, "string");
        return .from_bool(try attributes.find(evaluator, arguments.positional[0], name) != null);
    }

    /// The same number for the same text in every implementation of Starlark.
    pub fn hash(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        const value = arguments.positional[0];
        if (value.as(object.String)) |string| return .from_small(hash_java(string.text()));
        if (value.as(object.Bytes)) |octets| return .from_small(std.hash.Fnv1a_32.hash(octets.text()));
        return evaluator.fail("{f}: got {f}, want {f}", .{ message.function("hash"), message.got(value.type_name()), message.want("string or bytes") });
    }

    pub fn int(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        const value, const base = try arguments.bind(evaluator, &.{ "x", "base?" });
        if (value.as(object.String)) |string| return parse_integer(evaluator, string.text(), base);
        if (base != .unbound) return evaluator.fail("{f}: can't convert {f} with explicit base", .{ message.function("int"), message.argument_phrase(0, "non-string") });
        switch (value.kind()) {
            .integer => return value,
            .boolean => return .from_small(@intFromBool(value == .true)),
            .float => {
                const number = value.cast(object.Float).number;
                if (!std.math.isFinite(number)) return evaluator.fail("{f}: cannot convert float {f} to integer", .{ message.function("int"), message.argument(0, interpolation.name_of(number)) });
                return integer.from_f64_truncated(evaluator, number);
            },
            else => return evaluator.fail("{f}: cannot convert {f} to int", .{ message.function("int"), message.argument(0, value.type_name()) }),
        }
    }

    pub fn ord(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        const value = arguments.positional[0];
        if (value.as(object.Bytes)) |octets| {
            if (octets.len != 1) return evaluator.fail("{f}: {f} has length {d}, want 1", .{ message.function("ord"), message.argument_phrase(0, "bytes"), octets.len });
            return .from_small(octets.text()[0]);
        }
        const string = value.as(object.String) orelse return evaluator.fail("{f}: got {f}, want {f}", .{ message.function("ord"), message.got(value.type_name()), message.want("string or bytes") });
        const text = string.text();
        const count = characters.count_code_points(text);
        if (count != 1) return evaluator.fail("{f}: {f} encodes {d} Unicode code points, want 1", .{ message.function("ord"), message.argument_phrase(0, "string"), count });
        return .from_small(characters.first_code_point(text).value);
    }

    pub fn print(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        // The line lies past the end of the heap, and the next object takes its place.
        var builder: TextBuilder = .init(&evaluator.heap);
        try write_all(&builder, evaluator, arguments);
        if (evaluator.options.printer) |printer| printer.write(printer.context, builder.written());
        return .none;
    }

    pub fn repr(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        var builder: TextBuilder = .init(&evaluator.heap);
        try representation.write(evaluator, &builder, arguments.positional[0]);
        return .from_object(try builder.finish());
    }

    pub fn str(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        const value = arguments.positional[0];
        if (value.is_kind(.string)) return value;
        var builder: TextBuilder = .init(&evaluator.heap);
        if (value.as(object.Bytes)) |octets| {
            try append_repaired(&builder, octets.text());
        } else try representation.write(evaluator, &builder, value);
        return .from_object(try builder.finish());
    }

    pub fn @"type"(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        return .from_object(try evaluator.intern(arguments.positional[0].type_name()));
    }
};

/// Writes the arguments of `print` or of `fail`, with `sep` between them.
fn write_all(builder: *TextBuilder, evaluator: *Evaluator, arguments: *const Arguments) Error!void {
    var separator: []const u8 = " ";
    for (arguments.names, arguments.named) |name, value| {
        const text = name.cast(object.String).text();
        if (!std.mem.eql(u8, text, "sep")) return evaluator.fail("{f}: unexpected keyword argument \"{f}\"", .{ message.function(arguments.name()), message.argument_name(text) });
        const string = value.as(object.String) orelse return evaluator.fail("{f}: for parameter {f}: got {f}, want {f}", .{ message.function(arguments.name()), message.parameter(@as([]const u8, "sep")), message.got(value.type_name()), message.want("string") });
        separator = string.text();
    }
    for (arguments.positional, 0..) |value, i| {
        if (i > 0) try builder.append(separator);
        if (value.as(object.Bytes)) |octets| {
            try builder.append(octets.text());
        } else try representation.write_plain(evaluator, builder, value);
    }
}

/// Writes the text with U+FFFD in place of each byte that belongs to no code point.
fn append_repaired(builder: *TextBuilder, text: []const u8) TextBuilder.Error!void {
    var iterator: characters.Iterator = .{ .text = text };
    while (iterator.next()) |found| try builder.append_code_point(found.value);
}

/// The `hashCode` of Java, over UTF-16.
fn hash_java(text: []const u8) i32 {
    var state: i32 = 0;
    var iterator: characters.Iterator = .{ .text = text };
    while (iterator.next()) |found| {
        const offset = found.value -% 0x10000;
        const is_pair = found.value > 0xffff;
        if (is_pair) state = state *% 31 +% (0xd800 + @as(i32, offset >> 10));
        state = state *% 31 +% if (is_pair) 0xdc00 + @as(i32, offset & 0x3ff) else @as(i32, found.value);
    }
    return state;
}

fn parse_float(evaluator: *Evaluator, text: []const u8) Error!f64 {
    if (text.len == 0) return evaluator.fail("{f}: {f}", .{ message.function("float"), message.argument_phrase(0, "empty string") });
    const digits = if (text[0] == '+' or text[0] == '-') text[1..] else text;
    const sign: f64 = if (text[0] == '-') -1 else 1;
    if (named_float(digits)) |named| return sign * named;
    const number = parse_decimal(digits) orelse return evaluator.fail("invalid float literal: {s}", .{text});
    if (std.math.isInf(number)) return evaluator.fail("floating-point number too large", .{});
    return sign * number;
}

fn named_float(text: []const u8) ?f64 {
    if (std.ascii.eqlIgnoreCase(text, "inf") or std.ascii.eqlIgnoreCase(text, "infinity")) return std.math.inf(f64);
    return if (std.ascii.eqlIgnoreCase(text, "nan")) std.math.nan(f64) else null;
}

/// Zig also reads names, hexadecimal floats and `_` between digits, which Starlark does not.
fn parse_decimal(text: []const u8) ?f64 {
    if (text.len == 0 or !std.ascii.isDigit(text[0]) and text[0] != '.') return null;
    if (std.mem.findNone(u8, text, "0123456789.eE+-") != null) return null;
    return std.fmt.parseFloat(f64, text) catch null;
}

fn parse_integer(evaluator: *Evaluator, text: []const u8, base_value: Value) Error!Value {
    var base: i64 = 10;
    if (base_value != .unbound) {
        if (base_value.kind() != .integer) return evaluator.fail("{f}: for {f}, got {f}, want {f}", .{ message.function("int"), message.numbered_parameter("base", 1), message.got(base_value.type_name()), message.want("int") });
        base = integer.to_i64(base_value) orelse -1;
        if (base != 0 and (base < 2 or base > 36)) return evaluator.fail("{f}: {f} must be an integer >= 2 && <= 36", .{ message.function("int"), message.numbered_parameter("base", 1) });
    }
    const literal = read_prefix(text, @intCast(base));
    const parsed = if (literal.is_valid) try integer.parse(evaluator, literal.digits, literal.base, literal.is_negative) else null;
    return parsed orelse evaluator.fail("{f}: {f} with base {d}: {s}", .{ message.function("int"), message.argument_phrase(0, "invalid literal"), base, text });
}

const Literal = struct { digits: []const u8, base: u8, is_negative: bool, is_valid: bool = true };

/// Takes the sign and the prefix, such as `0x`, from the text. Base zero stands for that of the prefix.
fn read_prefix(text: []const u8, base: u8) Literal {
    const has_sign = text.len > 0 and (text[0] == '+' or text[0] == '-');
    const digits = if (has_sign) text[1..] else text;
    const is_negative = has_sign and text[0] == '-';
    if (base_of(digits)) |known| {
        if (base == 0 or base == known) return .{ .digits = digits[2..], .base = known, .is_negative = is_negative };
    }
    return .{
        .digits = digits,
        .base = if (base == 0) 10 else base,
        .is_negative = is_negative,
        // `010` would be an octal number in other languages, so only zeros may follow a zero.
        .is_valid = base != 0 or !is_zero_padded(digits),
    };
}

/// The base that the prefix gives, when digits follow it.
fn base_of(digits: []const u8) ?u8 {
    return if (digits.len > 2 and digits[0] == '0') integer.base_of_prefix(digits[1]) else null;
}

fn is_zero_padded(digits: []const u8) bool {
    return digits.len >= 2 and digits[0] == '0' and std.mem.findNone(u8, digits, "0") != null;
}
