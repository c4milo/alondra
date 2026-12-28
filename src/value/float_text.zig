//! Floats as text. The conversion `g`, which `str` uses, writes the shortest digits that read back as the same
//! float. Its text always has a point or an exponent, so that it differs from an integer.
const std = @import("std");
const decimal = @import("decimal.zig");
const representation = @import("representation.zig");
const text_builder = @import("text_builder.zig");

const TextBuilder = text_builder.TextBuilder;
const Error = TextBuilder.Error;

/// The digits after the point that `%e` and `%f` write.
const precision = 6;
const scale = std.math.pow(u64, 10, precision);
/// Each float from here up is a whole number.
const whole_min = 1 << 53;
/// An `e` form has up to 17 digits, a sign, a point and an exponent.
const scientific_bytes_max = 40;
/// Outside these exponents `g` writes the number with an `e`.
const plain_exponent_max = 5;
const plain_exponent_min = -4;

/// `conversion` is one of `e`, `f`, `g` and their capitals.
pub fn write(builder: *TextBuilder, number: f64, conversion: u8) Error!void {
    if (std.math.isNan(number)) return builder.append("nan");
    if (std.math.isInf(number)) return builder.append(if (number > 0) "+inf" else "-inf");
    const start = builder.len;
    switch (std.ascii.toLower(conversion)) {
        'f' => try write_fixed(builder, number),
        'e' => try write_scientific(builder, number),
        'g' => try write_shortest(builder, number),
        else => unreachable,
    }
    if (std.ascii.isUpper(conversion)) {
        const text = builder.written()[start..];
        _ = std.ascii.upperString(text, text);
    }
}

/// Six digits after the point, rounded from the exact value of the float and to even at a tie.
fn write_fixed(builder: *TextBuilder, number: f64) Error!void {
    if (std.math.signbit(number)) try builder.append_byte('-');
    const magnitude = @abs(number);
    if (magnitude >= whole_min) {
        try representation.write_whole(builder, magnitude, 10, .lower);
        return builder.append(".000000");
    }
    // The value is `fraction * 2^-shift`, so one million times it fits in 73 bits before the shift.
    const parts = std.math.frexp(magnitude);
    const fraction: u128 = @intFromFloat(std.math.ldexp(parts.significand, 53));
    const shift: u32 = @intCast(53 - parts.exponent);
    const scaled = fraction * scale;
    const millionths: u128 = if (shift >= 128) 0 else divide_by_power(scaled, @intCast(shift));
    try builder.print("{d}.{d:0>6}", .{ millionths / scale, millionths % scale });
}

/// One digit before the point and six after it, rounded as `write_fixed` does.
fn write_scientific(builder: *TextBuilder, number: f64) Error!void {
    if (std.math.signbit(number)) try builder.append_byte('-');
    const rounded: decimal.Rounded = if (number == 0) .{ .digits = 0, .exponent = 0 } else .round(@abs(number), exponent_of(@abs(number)));
    try builder.print("{d}.{d:0>6}", .{ rounded.digits / scale, rounded.digits % scale });
    try write_exponent(builder, rounded.exponent);
}

/// The exponent of the shortest digits that read back as the same float.
fn exponent_of(number: f64) i32 {
    var storage: [scientific_bytes_max]u8 = undefined;
    return Parts.read(std.fmt.bufPrint(&storage, "{e}", .{number}) catch unreachable).exponent;
}

/// `number / 2^shift`, rounded to the nearest integer and to even at a tie.
fn divide_by_power(number: u128, shift: u7) u128 {
    if (shift == 0) return number;
    const quotient = number >> shift;
    const rest = number - (quotient << shift);
    const half = @as(u128, 1) << (shift - 1);
    return quotient + @intFromBool(rest > half or rest == half and quotient % 2 == 1);
}

/// A number in Zig's `e` form: `-1.25e7`.
const Parts = struct {
    digits: []const u8,
    exponent: i32,

    fn read(text: []const u8) Parts {
        const at = std.mem.findScalar(u8, text, 'e').?;
        return .{ .digits = text[0..at], .exponent = std.fmt.parseInt(i32, text[at + 1 ..], 10) catch unreachable };
    }
};

fn write_exponent(builder: *TextBuilder, exponent: i32) Error!void {
    try builder.print("e{s}{d:0>2}", .{ if (exponent < 0) "-" else "+", @abs(exponent) });
}

fn write_shortest(builder: *TextBuilder, number: f64) Error!void {
    var storage: [scientific_bytes_max]u8 = undefined;
    const parts: Parts = .read(std.fmt.bufPrint(&storage, "{e}", .{number}) catch unreachable);
    if (parts.exponent < plain_exponent_min or parts.exponent > plain_exponent_max) {
        try builder.append(parts.digits);
        return write_exponent(builder, parts.exponent);
    }
    const start = builder.len;
    try builder.print("{d}", .{number});
    if (std.mem.findScalar(u8, builder.written()[start..], '.') == null) try builder.append(".0");
}

test "floats keep a point or an exponent" {
    const heap_module = @import("heap.zig");
    var memory: [1024]u8 align(heap_module.Heap.block_alignment) = undefined;
    var heap: heap_module.Heap = .init(&memory);
    const cases = [_]struct { f64, u8, []const u8 }{
        .{ 1, 'g', "1.0" },
        .{ -0.5, 'g', "-0.5" },
        .{ 1e30, 'g', "1e+30" },
        .{ 1.5e-9, 'g', "1.5e-09" },
        .{ 1234.5, 'e', "1.234500e+03" },
        .{ -0.0, 'e', "-0.000000e+00" },
        .{ 1.0000015, 'e', "1.000001e+00" },
        .{ 9.9999999e22, 'e', "1.000000e+23" },
        .{ 1.7976931348623157e308, 'E', "1.797693E+308" },
        .{ 5e-324, 'e', "4.940656e-324" },
        .{ 2e13, 'f', "20000000000000.000000" },
        .{ 1234.5, 'F', "1234.500000" },
        .{ 5e-7, 'f', "0.000000" },
        .{ -2.0000005, 'f', "-2.000001" },
        .{ 1e23, 'f', "99999999999999991611392.000000" },
        .{ 5e-324, 'f', "0.000000" },
    };
    for (cases) |case| {
        var builder: TextBuilder = .init(&heap);
        try write(&builder, case[0], case[1]);
        try std.testing.expectEqualStrings(case[2], builder.written());
    }
}
