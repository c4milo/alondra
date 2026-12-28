//! The global functions about numbers, texts and single values.
const std = @import("std");
const arguments_module = @import("../run/arguments.zig");
const attributes = @import("../run/attributes.zig");
const characters = @import("../value/characters.zig");
const evaluator_module = @import("../run/evaluator.zig");
const integer = @import("../value/integer.zig");
const interpolation = @import("interpolation.zig");
const iteration = @import("../run/iteration.zig");
const letters = @import("../value/letters.zig");
const limits = @import("../limits.zig");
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
        if (value.kind() != .integer) return evaluator.fail("abs: got {s}, want int or float", .{value.type_name()});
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
        if (!iteration.is_iterable(value)) return evaluator.fail("bytes: got {s}, want string, bytes, or iterable of ints", .{value.type_name()});
        const len = iteration.count(value).?;
        if (len > limits.string_bytes_max) return error.HeapFull;
        const result = try evaluator.heap.create(object.Bytes, len, .{ .len = @intCast(len) });
        var iterator: iteration.Iterator = try .init(evaluator, value, "bytes");
        defer iterator.end();
        for (@constCast(result.text()), 0..) |*byte, index| {
            const element = (try iterator.next()).?;
            if (element.kind() != .integer) return evaluator.fail("bytes: at index {d}, got {s}, want int", .{ index, element.type_name() });
            const number = integer.to_i64(element) orelse -1;
            if (number < 0 or number > 255) {
                return evaluator.fail("bytes: at index {d}, {s} out of range (want value in unsigned 8-bit range)", .{ index, try evaluator.representation_of(element) });
            }
            byte.* = @intCast(number);
        }
        return .from_object(result);
    }

    pub fn chr(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        const value = arguments.positional[0];
        if (value.kind() != .integer) return evaluator.fail("chr: got {s}, want int", .{value.type_name()});
        const number = integer.to_i64(value) orelse return evaluator.fail_value("chr: ", value, " out of range");
        if (number < 0) return evaluator.fail("chr: Unicode code point {d} out of range (<0)", .{number});
        if (number > 0x10ffff) return evaluator.fail("chr: Unicode code point U+{X} out of range (>0x10FFFF)", .{@as(u64, @intCast(number))});
        if (number < 0x80) return characters.one_byte(@intCast(number));
        var builder: TextBuilder = .init(&evaluator.heap);
        try interpolation.append_code_point(&builder, @intCast(number));
        return .from_object(try builder.finish());
    }

    pub fn fail(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        var builder: TextBuilder = .init(&evaluator.heap);
        try write_all(&builder, evaluator, arguments);
        return evaluator.fail("fail: {s}", .{builder.written()});
    }

    pub fn float(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 0, 1);
        const value = arguments.optional(0) orelse return evaluator.heap.new_float(0);
        return switch (value.kind()) {
            .float => value,
            .boolean => evaluator.heap.new_float(if (value == .true) 1 else 0),
            .integer => evaluator.heap.new_float(try operators.to_f64(evaluator, value)),
            .string => evaluator.heap.new_float(try parse_float(evaluator, value.cast(object.String).text())),
            else => evaluator.fail("float got {s}, want number or string", .{value.type_name()}),
        };
    }

    pub fn getattr(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 2, 3);
        const name = arguments.positional[1].as(object.String) orelse return arguments.refuse_type(evaluator, 1, "string");
        const value = arguments.positional[0];
        return try attributes.find(evaluator, value, name) orelse arguments.optional(2) orelse
            evaluator.fail("getattr: {s} has no .{s} field or method", .{ value.type_name(), name.text() });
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
        return evaluator.fail("hash: got {s}, want string or bytes", .{value.type_name()});
    }

    pub fn int(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        const value, const base = try arguments.bind(evaluator, &.{ "x", "base?" });
        if (value.as(object.String)) |string| return parse_integer(evaluator, string.text(), base);
        if (base != .unbound) return evaluator.fail("int: can't convert non-string with explicit base", .{});
        switch (value.kind()) {
            .integer => return value,
            .boolean => return .from_small(@intFromBool(value == .true)),
            .float => {
                const number = value.cast(object.Float).number;
                if (!std.math.isFinite(number)) return evaluator.fail("int: cannot convert float {s} to integer", .{interpolation.name_of(number)});
                return integer.from_f64_truncated(evaluator, number);
            },
            else => return evaluator.fail("int: cannot convert {s} to int", .{value.type_name()}),
        }
    }

    pub fn ord(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        const value = arguments.positional[0];
        if (value.as(object.Bytes)) |octets| {
            if (octets.len != 1) return evaluator.fail("ord: bytes has length {d}, want 1", .{octets.len});
            return .from_small(octets.text()[0]);
        }
        const string = value.as(object.String) orelse return evaluator.fail("ord: got {s}, want string or bytes", .{value.type_name()});
        const text = string.text();
        const count = characters.count_code_points(text);
        if (count != 1) return evaluator.fail("ord: string encodes {d} Unicode code points, want 1", .{count});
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
        try representation.write(&builder, arguments.positional[0]);
        return .from_object(try builder.finish());
    }

    pub fn str(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        const value = arguments.positional[0];
        if (value.is_kind(.string)) return value;
        var builder: TextBuilder = .init(&evaluator.heap);
        if (value.as(object.Bytes)) |octets| {
            try append_repaired(&builder, octets.text());
        } else try representation.write(&builder, value);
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
        if (!std.mem.eql(u8, text, "sep")) return evaluator.fail("{s}: unexpected keyword argument \"{s}\"", .{ arguments.name(), text });
        const string = value.as(object.String) orelse return evaluator.fail("{s}: for parameter sep: got {s}, want string", .{ arguments.name(), value.type_name() });
        separator = string.text();
    }
    for (arguments.positional, 0..) |value, i| {
        if (i > 0) try builder.append(separator);
        if (value.as(object.Bytes)) |octets| {
            try builder.append(octets.text());
        } else try representation.write_plain(builder, value);
    }
}

/// Writes the text with U+FFFD in place of each byte that belongs to no code point.
fn append_repaired(builder: *TextBuilder, text: []const u8) TextBuilder.Error!void {
    var at: usize = 0;
    while (at < text.len) {
        const found = characters.first_code_point(text[at..]);
        const is_valid = found.value != std.unicode.replacement_character;
        try builder.append(if (is_valid) text[at..][0..found.len] else "\u{fffd}");
        at += found.len;
    }
}

/// The `hashCode` of Java, over UTF-16.
fn hash_java(text: []const u8) i32 {
    var state: i32 = 0;
    var at: usize = 0;
    while (at < text.len) {
        const found = characters.first_code_point(text[at..]);
        at += found.len;
        const offset = found.value -% 0x10000;
        const is_pair = found.value > 0xffff;
        if (is_pair) state = state *% 31 +% (0xd800 + @as(i32, offset >> 10));
        state = state *% 31 +% if (is_pair) 0xdc00 + @as(i32, offset & 0x3ff) else @as(i32, found.value);
    }
    return state;
}

fn parse_float(evaluator: *Evaluator, text: []const u8) Error!f64 {
    if (text.len == 0) return evaluator.fail("float: empty string", .{});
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
        if (base_value.kind() != .integer) return evaluator.fail("int: for base, got {s}, want int", .{base_value.type_name()});
        base = integer.to_i64(base_value) orelse -1;
        if (base != 0 and (base < 2 or base > 36)) return evaluator.fail("int: base must be an integer >= 2 && <= 36", .{});
    }
    const literal = read_prefix(text, @intCast(base));
    const parsed = if (literal.is_valid) try integer.parse(evaluator, literal.digits, literal.base, literal.is_negative) else null;
    return parsed orelse evaluator.fail("int: invalid literal with base {d}: {s}", .{ base, text });
}

const Literal = struct { digits: []const u8, base: u8, is_negative: bool, is_valid: bool = true };

/// Zero when no base has the letter.
fn base_of_prefix(letter: u8) u8 {
    return switch (std.ascii.toLower(letter)) {
        'o' => 8,
        'x' => 16,
        'b' => 2,
        else => 0,
    };
}

/// Takes the sign and the prefix, such as `0x`, from the text. Base zero stands for that of the prefix.
fn read_prefix(text: []const u8, base: u8) Literal {
    const has_sign = text.len > 0 and (text[0] == '+' or text[0] == '-');
    const digits = if (has_sign) text[1..] else text;
    var literal: Literal = .{ .digits = digits, .base = if (base == 0) 10 else base, .is_negative = has_sign and text[0] == '-' };
    if (digits.len < 2 or digits[0] != '0') return literal;
    const prefix_base = if (digits.len == 2) 0 else base_of_prefix(digits[1]);
    if (prefix_base != 0 and (base == 0 or base == prefix_base)) {
        literal.digits = digits[2..];
        literal.base = prefix_base;
    } else if (base == 0) {
        // `010` would be an octal number in other languages, so only zeros may follow a zero.
        literal.is_valid = std.mem.findNone(u8, digits, "0") == null;
    }
    return literal;
}
