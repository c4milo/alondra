//! Values as text: what `repr` and `str` give, and what a failure shows.
const std = @import("std");
const characters = @import("characters.zig");
const evaluator_module = @import("../run/evaluator.zig");
const float_text = @import("float_text.zig");
const integer = @import("integer.zig");
const letters = @import("letters.zig");
const limits = @import("../limits.zig");
const object = @import("object.zig");
const table_module = @import("table.zig");
const table_scan = @import("table_scan.zig");
const text_builder = @import("text_builder.zig");
const value_module = @import("value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const TextBuilder = text_builder.TextBuilder;
const Value = value_module.Value;

/// The time to convert an integer to digits grows with the square of its number of limbs. One step covers this many
/// pairs of limbs.
const step_limb_pairs = 64;

/// A collection that is being written, and the one around it. A collection inside itself becomes `...`.
const Outer = struct {
    value: Value,
    outer: ?*const Outer,
    depth: usize,
};

/// Writes what `str(value)` gives: a string as it is, and other values as `repr` does.
pub fn write_plain(evaluator: *Evaluator, builder: *TextBuilder, value: Value) Error!void {
    if (value.as(object.String)) |string| return builder.append(string.text());
    return write(evaluator, builder, value);
}

/// Writes what `repr(value)` gives. With `refuses_unformattable`, it fails for some handles.
pub fn write(evaluator: *Evaluator, builder: *TextBuilder, value: Value) Error!void {
    return write_inside(evaluator, builder, value, null);
}

fn write_inside(evaluator: *Evaluator, builder: *TextBuilder, value: Value, outer: ?*const Outer) Error!void {
    if (value.is_small()) return write_small(builder, value.small(), 10, .lower);
    switch (value.kind()) {
        .none => try builder.append("None"),
        .boolean => try builder.append(if (value == .true) "True" else "False"),
        .integer => try write_integer(evaluator, builder, value, 10, .lower),
        .float => try float_text.write(builder, value.cast(object.Float).number, 'g'),
        .string => try write_quoted(builder, value.cast(object.String).text(), ""),
        .bytes => try write_quoted(builder, value.cast(object.Bytes).text(), "b"),
        .list, .tuple, .dict, .set, .structure => try write_collection(evaluator, builder, value, outer),
        .range => try write_range(builder, value.cast(object.Range)),
        .function => try builder.print("<function {s}>", .{value.cast(object.Function).code.name.text()}),
        .builtin => try builder.print("<built-in function {s}>", .{value.cast(object.Builtin).name()}),
        .bound_method => {
            const bound = value.cast(object.BoundMethod);
            try builder.print("<built-in method {s} of {s} value>", .{ bound.method.name(), bound.receiver.type_name() });
        },
        .string_view => try write_view(evaluator, builder, value.cast(object.StringView)),
        .native => try builder.print("<{s}>", .{value.type_name()}),
        .handle => {
            if (builder.refuses_unformattable and !value.cast(object.Handle).type.is_formattable) return evaluator.fail("cannot format a value of type {s}", .{value.type_name()});
            try builder.print("<{s}>", .{value.type_name()});
        },
        .cell => unreachable,
    }
}

/// An integer of any size, in base 2 to 36.
pub fn write_integer(evaluator: *Evaluator, builder: *TextBuilder, value: Value, base: u8, case: std.fmt.Case) Error!void {
    if (value.is_small()) return write_small(builder, value.small(), base, case);
    var operand: integer.Operand = .{};
    const number = operand.read(value);
    try evaluator.spend(number.limbs.len * number.limbs.len / step_limb_pairs);
    return write_digits(builder, number, base, case);
}

fn write_small(builder: *TextBuilder, number: i64, base: u8, case: std.fmt.Case) TextBuilder.Error!void {
    // In base 2, a digit is one bit, and the sign takes one more byte.
    var digits: [65]u8 = undefined;
    try builder.append(digits[0..std.fmt.printInt(&digits, number, base, case, .{})]);
}

/// The integer part of a finite float, with all its digits.
pub fn write_whole(builder: *TextBuilder, number: f64, base: u8, case: std.fmt.Case) TextBuilder.Error!void {
    var limbs: [std.math.big.int.calcLimbLen(std.math.floatMax(f64)) + 1]std.math.big.Limb = undefined;
    var mutable: std.math.big.int.Mutable = .{ .limbs = &limbs, .len = 1, .positive = true };
    _ = mutable.setFloat(number, .trunc);
    try write_digits(builder, mutable.toConst(), base, case);
}

fn write_digits(builder: *TextBuilder, number: std.math.big.int.Const, base: u8, case: std.fmt.Case) TextBuilder.Error!void {
    if (number.eqlZero()) return builder.append_byte('0');
    // The text grows at the end of the objects, so the digits and the working memory are scratch.
    const heap = builder.heap;
    const mark = heap.scratch_start;
    defer heap.release_scratch(mark);
    const digits = try heap.allocate_scratch(u8, number.sizeInBaseUpperBound(base) + 1);
    if (base == 8) return write_octal(builder, number, digits);
    const working = try heap.allocate_scratch(std.math.big.Limb, std.math.big.int.calcToStringLimbsBufferLen(number.limbs.len, base));
    try builder.append(digits[0..number.toString(digits, base, case, working)]);
}

/// Zig's own conversion reads each limb in groups of three bits. It is wrong for a number of several limbs,
/// because 64 is not a multiple of three.
fn write_octal(builder: *TextBuilder, number: std.math.big.int.Const, digits: []u8) TextBuilder.Error!void {
    var at = digits.len;
    for (0..number.bitCountAbs()) |bit| {
        if (bit % 3 == 0) {
            at -= 1;
            digits[at] = '0';
        }
        const is_set = number.limbs[bit / 64] >> @intCast(bit % 64) & 1 == 1;
        if (is_set) digits[at] += @as(u8, 1) << @intCast(bit % 3);
    }
    if (!number.positive) try builder.append_byte('-');
    try builder.append(digits[at..]);
}

fn write_collection(evaluator: *Evaluator, builder: *TextBuilder, value: Value, outer: ?*const Outer) Error!void {
    const open: []const u8, const close: []const u8 = switch (value.kind()) {
        .list => .{ "[", "]" },
        .tuple => .{ "(", ")" },
        .dict => .{ "{", "}" },
        .set => .{ "set([", "])" },
        .structure => .{ "(", ")" },
        else => unreachable,
    };
    const here: Outer = .{ .value = value, .outer = outer, .depth = if (outer) |known| known.depth + 1 else 0 };
    if (value.is_kind(.structure)) try builder.append(value.type_name());
    try builder.append(open);
    // Values that nest too deep become `...` too.
    if (here.depth == limits.value_depth_max or is_open(value, outer)) {
        try builder.append("...");
    } else {
        try write_elements(evaluator, builder, value, &here);
    }
    try builder.append(close);
}

fn is_open(value: Value, outer: ?*const Outer) bool {
    var around = outer;
    while (around) |known| : (around = known.outer) {
        if (known.value == value) return true;
    }
    return false;
}

fn write_elements(evaluator: *Evaluator, builder: *TextBuilder, value: Value, here: *const Outer) Error!void {
    switch (value.kind()) {
        .list => try write_items(evaluator, builder, value.cast(object.List).slice(), here),
        .tuple => {
            const items = value.cast(object.Tuple).slice();
            try write_items(evaluator, builder, items, here);
            if (items.len == 1) try builder.append_byte(',');
        },
        .dict => try write_entries(evaluator, builder, &value.cast(object.Dict).table, true, here),
        .set => try write_entries(evaluator, builder, &value.cast(object.Set).table, false, here),
        .structure => try write_fields(evaluator, builder, value.cast(object.Structure), here),
        else => unreachable,
    }
}

fn write_items(evaluator: *Evaluator, builder: *TextBuilder, items: []const Value, here: *const Outer) Error!void {
    for (items, 0..) |item, i| {
        if (i > 0) try builder.append(", ");
        try evaluator.spend(1);
        try write_inside(evaluator, builder, item, here);
    }
}

fn write_entries(evaluator: *Evaluator, builder: *TextBuilder, table: *const table_module.Table, has_values: bool, here: *const Outer) Error!void {
    try table_scan.spend_removed(evaluator, table.len - table.count);
    var is_first = true;
    for (table.all()) |*entry| {
        if (entry.key == .unbound) continue;
        if (!is_first) try builder.append(", ");
        is_first = false;
        try evaluator.spend(1);
        try write_inside(evaluator, builder, entry.key, here);
        if (!has_values) continue;
        try builder.append(": ");
        try write_inside(evaluator, builder, entry.value, here);
    }
}

fn write_fields(evaluator: *Evaluator, builder: *TextBuilder, structure: *const object.Structure, here: *const Outer) Error!void {
    for (structure.names(), structure.values(), 0..) |name, field, i| {
        if (i > 0) try builder.append(", ");
        try builder.print("{s} = ", .{name.cast(object.String).text()});
        try evaluator.spend(1);
        try write_inside(evaluator, builder, field, here);
    }
}

fn write_range(builder: *TextBuilder, range: *const object.Range) Error!void {
    if (range.step != 1) return builder.print("range({d}, {d}, {d})", .{ range.start, range.stop, range.step });
    if (range.start != 0) return builder.print("range({d}, {d})", .{ range.start, range.stop });
    return builder.print("range({d})", .{range.stop});
}

fn write_view(evaluator: *Evaluator, builder: *TextBuilder, view: *const object.StringView) Error!void {
    try write(evaluator, builder, view.source);
    if (view.source.is_kind(.bytes)) return builder.append(".elems()");
    const name: []const u8 = switch (view.unit) {
        .byte => if (view.is_ordinal) "elem_ords" else "elems",
        .codepoint => if (view.is_ordinal) "codepoint_ords" else "codepoints",
    };
    try builder.print(".{s}()", .{name});
}

/// Writes the text as a Starlark literal, in quotes and with escapes.
pub fn write_quoted(builder: *TextBuilder, text: []const u8, prefix: []const u8) Error!void {
    try builder.append(prefix);
    try builder.append_byte('"');
    var at: usize = 0;
    while (at < text.len) {
        const plain = count_plain(text[at..]);
        try builder.append(text[at..][0..plain]);
        at += plain;
        if (at < text.len) at += try write_escaped(builder, text[at..]);
    }
    try builder.append_byte('"');
}

fn count_plain(text: []const u8) usize {
    for (text, 0..) |byte, i| {
        if (byte < 0x20 or byte >= 0x7f or byte == '"' or byte == '\\') return i;
    }
    return text.len;
}

/// Writes the first character of the text, escaped if necessary, and returns the number of its bytes.
fn write_escaped(builder: *TextBuilder, text: []const u8) Error!usize {
    const byte = text[0];
    if (byte < 0x80) {
        try write_escaped_ascii(builder, byte);
        return 1;
    }
    const found = characters.first_code_point(text);
    if (found.len == 1) {
        try builder.print("\\x{x:0>2}", .{byte});
    } else if (letters.is_printable(found.value)) {
        try builder.append(text[0..found.len]);
    } else if (found.value <= 0xffff) {
        try builder.print("\\u{x:0>4}", .{found.value});
    } else {
        try builder.print("\\U{x:0>8}", .{found.value});
    }
    return found.len;
}

fn write_escaped_ascii(builder: *TextBuilder, byte: u8) Error!void {
    const escape: u8 = switch (byte) {
        '"', '\\' => byte,
        '\n' => 'n',
        '\r' => 'r',
        '\t' => 't',
        0x07 => 'a',
        0x08 => 'b',
        0x0b => 'v',
        0x0c => 'f',
        else => return builder.print("\\x{x:0>2}", .{byte}),
    };
    try builder.append(&.{ '\\', escape });
}
