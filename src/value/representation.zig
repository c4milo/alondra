//! Values as text: what `repr` and `str` give, and what a failure shows.
const std = @import("std");
const evaluator_module = @import("../run/evaluator.zig");
const float_text = @import("float_text.zig");
const integer = @import("integer.zig");
const letters = @import("letters.zig");
const limits = @import("../limits.zig");
const object = @import("object.zig");
const table_module = @import("table.zig");
const text_builder = @import("text_builder.zig");
const value_module = @import("value.zig");

const TextBuilder = text_builder.TextBuilder;
const Value = value_module.Value;

pub const Error = TextBuilder.Error;

/// A collection that is written now, and the one around it. A collection inside itself becomes `...`.
const Outer = struct {
    value: Value,
    outer: ?*const Outer,
    depth: usize,
};

/// Writes what `str(value)` gives: a string as it is, and other values as `repr` does.
pub fn write_plain(builder: *TextBuilder, value: Value) Error!void {
    if (value.as(object.String)) |string| return builder.append(string.text());
    return write(builder, value);
}

/// Writes what `repr(value)` gives.
pub fn write(builder: *TextBuilder, value: Value) Error!void {
    return write_inside(builder, value, null);
}

fn write_inside(builder: *TextBuilder, value: Value, outer: ?*const Outer) Error!void {
    if (value.is_small()) return builder.print("{d}", .{value.small()});
    switch (value.kind()) {
        .none => try builder.append("None"),
        .boolean => try builder.append(if (value == .true) "True" else "False"),
        .integer => try write_integer(builder, value, 10, .lower),
        .float => try float_text.write(builder, value.cast(object.Float).number, 'g'),
        .string => try write_quoted(builder, value.cast(object.String).text(), ""),
        .bytes => try write_quoted(builder, value.cast(object.Bytes).text(), "b"),
        .list, .tuple, .dict, .set, .structure => try write_collection(builder, value, outer),
        .range => try write_range(builder, value.cast(object.Range)),
        .function => try builder.print("<function {s}>", .{value.cast(object.Function).code.name.text()}),
        .builtin => try builder.print("<built-in function {s}>", .{value.cast(object.Builtin).name()}),
        .bound_method => {
            const bound = value.cast(object.BoundMethod);
            try builder.print("<built-in method {s} of {s} value>", .{ bound.method.name(), bound.receiver.type_name() });
        },
        .string_view => try write_view(builder, value.cast(object.StringView)),
        .native => try builder.print("<{s}>", .{value.type_name()}),
        .cell => unreachable,
    }
}

/// An integer of any size, in base 2 to 36.
pub fn write_integer(builder: *TextBuilder, value: Value, base: u8, case: std.fmt.Case) Error!void {
    if (value.is_small()) return write_small(builder, value.small(), base, case);
    var operand: integer.Operand = .{};
    return write_const(builder, operand.read(value), base, case);
}

fn write_small(builder: *TextBuilder, number: i64, base: u8, case: std.fmt.Case) Error!void {
    const alphabet = if (case == .upper) "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ" else "0123456789abcdefghijklmnopqrstuvwxyz";
    // In base 2, a digit is one bit.
    var digits: [64]u8 = undefined;
    var at = digits.len;
    var rest = @abs(number);
    for (0..digits.len) |_| {
        at -= 1;
        digits[at] = alphabet[@intCast(rest % base)];
        rest /= base;
        if (rest == 0) break;
    }
    if (number < 0) try builder.append_byte('-');
    try builder.append(digits[at..]);
}

/// The integer part of a finite float, with all its digits.
pub fn write_whole(builder: *TextBuilder, number: f64, base: u8, case: std.fmt.Case) Error!void {
    var limbs: [std.math.big.int.calcLimbLen(std.math.floatMax(f64)) + 1]std.math.big.Limb = undefined;
    var mutable: std.math.big.int.Mutable = .{ .limbs = &limbs, .len = 1, .positive = true };
    _ = mutable.setFloat(number, .trunc);
    try write_const(builder, mutable.toConst(), base, case);
}

pub fn write_const(builder: *TextBuilder, number: std.math.big.int.Const, base: u8, case: std.fmt.Case) Error!void {
    if (number.eqlZero()) return builder.append_byte('0');
    // The digits and what the conversion needs lie in the scratch end, away from the text.
    const heap = builder.heap;
    const mark = heap.scratch_start;
    defer heap.release_scratch(mark);
    const digits = try heap.allocate_scratch(u8, number.sizeInBaseUpperBound(base) + 1);
    if (base == 8) return write_octal(builder, number, digits);
    const working = try heap.allocate_scratch(std.math.big.Limb, std.math.big.int.calcToStringLimbsBufferLen(number.limbs.len, base));
    try builder.append(digits[0..number.toString(digits, base, case, working)]);
}

/// Zig's own conversion takes three bits at a time from each limb, and a limb has 64.
fn write_octal(builder: *TextBuilder, number: std.math.big.int.Const, digits: []u8) Error!void {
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

fn write_collection(builder: *TextBuilder, value: Value, outer: ?*const Outer) Error!void {
    const open: []const u8, const close: []const u8 = switch (value.kind()) {
        .list => .{ "[", "]" },
        .tuple => .{ "(", ")" },
        .dict => .{ "{", "}" },
        .set => .{ "set([", "])" },
        .structure => .{ "struct(", ")" },
        else => unreachable,
    };
    const here: Outer = .{ .value = value, .outer = outer, .depth = if (outer) |known| known.depth + 1 else 0 };
    try builder.append(open);
    // Values that nest too deep end in the same way as one that holds itself.
    if (here.depth == limits.value_depth_max or is_open(value, outer)) {
        try builder.append("...");
    } else {
        try write_elements(builder, value, &here);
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

fn write_elements(builder: *TextBuilder, value: Value, here: *const Outer) Error!void {
    switch (value.kind()) {
        .list => try write_items(builder, value.cast(object.List).slice(), here),
        .tuple => {
            const items = value.cast(object.Tuple).slice();
            try write_items(builder, items, here);
            if (items.len == 1) try builder.append_byte(',');
        },
        .dict => try write_entries(builder, &value.cast(object.Dict).table, true, here),
        .set => try write_entries(builder, &value.cast(object.Set).table, false, here),
        .structure => try write_fields(builder, value.cast(object.Structure), here),
        else => unreachable,
    }
}

fn write_items(builder: *TextBuilder, items: []const Value, here: *const Outer) Error!void {
    for (items, 0..) |item, i| {
        if (i > 0) try builder.append(", ");
        try write_inside(builder, item, here);
    }
}

fn write_entries(builder: *TextBuilder, table: *const table_module.Table, has_values: bool, here: *const Outer) Error!void {
    var is_first = true;
    for (table.all()) |*entry| {
        if (entry.key == .unbound) continue;
        if (!is_first) try builder.append(", ");
        is_first = false;
        try write_inside(builder, entry.key, here);
        if (!has_values) continue;
        try builder.append(": ");
        try write_inside(builder, entry.value, here);
    }
}

fn write_fields(builder: *TextBuilder, structure: *const object.Structure, here: *const Outer) Error!void {
    for (structure.names(), structure.values(), 0..) |name, field, i| {
        if (i > 0) try builder.append(", ");
        try builder.print("{s} = ", .{name.cast(object.String).text()});
        try write_inside(builder, field, here);
    }
}

fn write_range(builder: *TextBuilder, range: *const object.Range) Error!void {
    if (range.step != 1) return builder.print("range({d}, {d}, {d})", .{ range.start, range.stop, range.step });
    if (range.start != 0) return builder.print("range({d}, {d})", .{ range.start, range.stop });
    return builder.print("range({d})", .{range.stop});
}

fn write_view(builder: *TextBuilder, view: *const object.StringView) Error!void {
    try write(builder, view.source);
    if (view.source.is_kind(.bytes)) return builder.append(".elems()");
    const name: []const u8 = switch (view.unit) {
        .byte => if (view.is_ordinal) "elem_ords" else "elems",
        .codepoint => if (view.is_ordinal) "codepoint_ords" else "codepoints",
    };
    try builder.print(".{s}()", .{name});
}

/// Writes the text as a literal that gives it again.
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

/// Writes the character that the text starts with, and gives the number of its bytes.
fn write_escaped(builder: *TextBuilder, text: []const u8) Error!usize {
    const byte = text[0];
    if (byte < 0x80) {
        try write_escaped_ascii(builder, byte);
        return 1;
    }
    const len = std.unicode.utf8ByteSequenceLength(byte) catch 1;
    const code_point = if (len > 1 and len <= text.len) std.unicode.utf8Decode(text[0..len]) catch null else null;
    const known = code_point orelse {
        try builder.print("\\x{x:0>2}", .{byte});
        return 1;
    };
    if (letters.is_printable(known)) {
        try builder.append(text[0..len]);
    } else if (known <= 0xffff) {
        try builder.print("\\u{x:0>4}", .{known});
    } else {
        try builder.print("\\U{x:0>8}", .{known});
    }
    return len;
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
