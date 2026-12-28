//! `format % values`: the `%` operator of strings.
const std = @import("std");
const characters = @import("../value/characters.zig");
const evaluator_module = @import("../run/evaluator.zig");
const float_text = @import("../value/float_text.zig");
const integer = @import("../value/integer.zig");
const keys = @import("../value/keys.zig");
const object = @import("../value/object.zig");
const operators = @import("../run/operators.zig");
const representation = @import("../value/representation.zig");
const text_builder = @import("../value/text_builder.zig");
const value_module = @import("../value/value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const TextBuilder = text_builder.TextBuilder;
const Value = value_module.Value;

/// The right operand, whose elements the conversions take one after another.
const Source = struct {
    evaluator: *Evaluator,
    operand: Value,
    next: usize = 0,

    fn len(source: *const Source) usize {
        return if (source.operand.as(object.Tuple)) |tuple| tuple.len else 1;
    }

    fn take(source: *Source) Error!Value {
        if (source.next >= source.len()) return source.evaluator.fail("not enough arguments for format string", .{});
        defer source.next += 1;
        return if (source.operand.as(object.Tuple)) |tuple| tuple.slice()[source.next] else source.operand;
    }

    fn find(source: *Source, name: []const u8) Error!Value {
        const dict = source.operand.as(object.Dict) orelse return source.evaluator.fail("format requires a mapping", .{});
        const position = dict.table.find_text(keys.hash_text(name), name) orelse
            return source.evaluator.fail("key not found: {s}", .{name});
        source.next += 1;
        return dict.table.entries[position].value;
    }
};

pub fn interpolate(evaluator: *Evaluator, format: []const u8, operand: Value) Error!Value {
    var source: Source = .{ .evaluator = evaluator, .operand = operand };
    // The text grows at the end of the heap, so nothing here makes another object before it ends.
    var builder: TextBuilder = .init(&evaluator.heap);
    var rest = format;
    while (std.mem.findScalar(u8, rest, '%')) |at| {
        try builder.append(rest[0..at]);
        rest = try convert(&builder, &source, rest[at + 1 ..]);
    }
    try builder.append(rest);
    if (source.next < source.len() and !operand.is_kind(.dict)) return evaluator.fail("too many arguments for format string", .{});
    return .from_object(try builder.finish());
}

/// Writes one conversion, whose text starts after its `%`, and gives what follows it.
fn convert(builder: *TextBuilder, source: *Source, format: []const u8) Error![]const u8 {
    const evaluator = source.evaluator;
    var rest = format;
    if (rest.len > 0 and rest[0] == '%') {
        try builder.append_byte('%');
        return rest[1..];
    }
    const argument = if (rest.len > 0 and rest[0] == '(') named: {
        const end = std.mem.findScalar(u8, rest, ')') orelse return evaluator.fail("incomplete format key", .{});
        defer rest = rest[end + 1 ..];
        break :named try source.find(rest[1..end]);
    } else try source.take();
    if (rest.len == 0) return evaluator.fail("incomplete format", .{});
    try write_converted(builder, evaluator, rest[0], argument);
    return rest[1..];
}

fn write_converted(builder: *TextBuilder, evaluator: *Evaluator, conversion: u8, argument: Value) Error!void {
    switch (conversion) {
        's' => try representation.write_plain(builder, argument),
        'r' => try representation.write(builder, argument),
        'd', 'i', 'o', 'x', 'X' => try write_integer(builder, evaluator, conversion, argument),
        'e', 'f', 'g', 'E', 'F', 'G' => {
            const kind = argument.kind();
            if (kind != .integer and kind != .float) return evaluator.fail("%{c} format requires float, not {s}", .{ conversion, argument.type_name() });
            try float_text.write(builder, try operators.to_f64(evaluator, argument), conversion);
        },
        'c' => try write_character(builder, evaluator, argument),
        else => return evaluator.fail("unknown conversion %{c}", .{conversion}),
    }
}

fn write_integer(builder: *TextBuilder, evaluator: *Evaluator, conversion: u8, argument: Value) Error!void {
    const whole = switch (argument.kind()) {
        .integer => argument,
        .float => float: {
            const number = argument.cast(object.Float).number;
            if (!std.math.isFinite(number)) return evaluator.fail("%{c} format requires integer: cannot convert float {s} to integer", .{ conversion, name_of(number) });
            // A large one needs an object, which would take the place of the text.
            break :float integer.small_from_f64(@trunc(number)) orelse return representation.write_whole(builder, number, base_of(conversion), if (conversion == 'X') .upper else .lower);
        },
        else => return evaluator.fail("%{c} format requires integer: cannot convert {s} to int", .{ conversion, argument.type_name() }),
    };
    try representation.write_integer(builder, whole, base_of(conversion), if (conversion == 'X') .upper else .lower);
}

pub fn name_of(number: f64) []const u8 {
    return if (std.math.isNan(number)) "NaN" else "infinity";
}

fn base_of(conversion: u8) u8 {
    return switch (conversion) {
        'o' => 8,
        'x', 'X' => 16,
        else => 10,
    };
}

fn write_character(builder: *TextBuilder, evaluator: *Evaluator, argument: Value) Error!void {
    if (argument.as(object.String)) |string| {
        const text = string.text();
        if (text.len == 0 or characters.first_code_point(text).len != text.len) return evaluator.fail("%c format requires a single-character string", .{});
        return builder.append(text);
    }
    if (argument.kind() != .integer) return evaluator.fail("%c format requires int or single-character string, not {s}", .{argument.type_name()});
    const number = integer.to_i64(argument) orelse -1;
    if (number < 0 or number > std.math.maxInt(u21) or number > 0x10ffff) return evaluator.fail_value("%c format requires a valid Unicode code point, got ", argument, "");
    try append_code_point(builder, @intCast(number));
}

/// Writes the code point in UTF-8. Half of a surrogate pair becomes U+FFFD.
pub fn append_code_point(builder: *TextBuilder, code_point: u21) TextBuilder.Error!void {
    var storage: [4]u8 = undefined;
    const len = std.unicode.utf8Encode(code_point, &storage) catch return builder.append("\u{fffd}");
    try builder.append(storage[0..len]);
}
