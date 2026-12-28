//! What a character is, and its upper and lower case, by Unicode.
const std = @import("std");
const stdx = @import("stdx");

const Range = stdx.unicode.Range;

/// The members of one group of characters that differ only in their case.
const orbit_max = stdx.unicode.constants.orbit_len_max;

const upper_ranges = stdx.unicode.property("Lu").?;
const lower_ranges = stdx.unicode.property("Ll").?;
const title_ranges = stdx.unicode.property("Lt").?;
const letter_ranges = stdx.unicode.property("L").?;
const digit_ranges = stdx.unicode.property("Nd").?;
const printable_ranges = [_][]const Range{
    letter_ranges,
    stdx.unicode.property("M").?,
    stdx.unicode.property("N").?,
    stdx.unicode.property("P").?,
    stdx.unicode.property("S").?,
};

fn is_in(ranges: []const Range, code_point: u21) bool {
    var low: usize = 0;
    var high = ranges.len;
    while (low < high) {
        const middle = low + (high - low) / 2;
        if (code_point < ranges[middle].lo) {
            high = middle;
        } else if (code_point > ranges[middle].hi) {
            low = middle + 1;
        } else return true;
    }
    return false;
}

pub fn is_letter(code_point: u21) bool {
    return if (code_point < 0x80) std.ascii.isAlphabetic(@intCast(code_point)) else is_in(letter_ranges, code_point);
}

pub fn is_digit(code_point: u21) bool {
    return if (code_point < 0x80) std.ascii.isDigit(@intCast(code_point)) else is_in(digit_ranges, code_point);
}

pub fn is_upper(code_point: u21) bool {
    return if (code_point < 0x80) std.ascii.isUpper(@intCast(code_point)) else is_in(upper_ranges, code_point);
}

pub fn is_lower(code_point: u21) bool {
    return if (code_point < 0x80) std.ascii.isLower(@intCast(code_point)) else is_in(lower_ranges, code_point);
}

/// Whether the character starts a word in a title: one such as `Dž`, or a plain capital.
pub fn is_title(code_point: u21) bool {
    return is_in(title_ranges, code_point) or (is_upper(code_point) and to_title(code_point) == code_point);
}

/// Whether the character has another case.
pub fn is_cased(code_point: u21) bool {
    if (code_point < 0x80) return std.ascii.isAlphabetic(@intCast(code_point));
    return stdx.unicode.simple_fold(code_point) != code_point;
}

/// White space, as `White_Space` of Unicode lists it.
pub fn is_space(code_point: u21) bool {
    return switch (code_point) {
        '\t', '\n', 0x0b, 0x0c, '\r', ' ', 0x85, 0xa0, 0x1680, 0x2000...0x200a, 0x2028, 0x2029, 0x202f, 0x205f, 0x3000 => true,
        else => false,
    };
}

pub fn is_printable(code_point: u21) bool {
    if (code_point < 0x80) return std.ascii.isPrint(@intCast(code_point));
    for (printable_ranges) |ranges| {
        if (is_in(ranges, code_point)) return true;
    }
    return false;
}

pub fn to_upper(code_point: u21) u21 {
    if (code_point < 0x80) return std.ascii.toUpper(@intCast(code_point));
    if (is_in(upper_ranges, code_point)) return code_point;
    return find_in_orbit(code_point, upper_ranges) orelse code_point;
}

pub fn to_lower(code_point: u21) u21 {
    if (code_point < 0x80) return std.ascii.toLower(@intCast(code_point));
    if (is_in(lower_ranges, code_point)) return code_point;
    return find_in_orbit(code_point, lower_ranges) orelse code_point;
}

pub fn to_title(code_point: u21) u21 {
    if (code_point < 0x80) return std.ascii.toUpper(@intCast(code_point));
    if (is_in(title_ranges, code_point)) return code_point;
    return find_in_orbit(code_point, title_ranges) orelse to_upper(code_point);
}

/// The first other member of the orbit that lies in the ranges.
fn find_in_orbit(code_point: u21, ranges: []const Range) ?u21 {
    var member: u21 = code_point;
    for (0..orbit_max) |_| {
        member = @intCast(stdx.unicode.simple_fold(member));
        if (member == code_point) return null;
        if (is_in(ranges, member)) return member;
    }
    return null;
}

test "the cases of a letter" {
    try std.testing.expectEqual(@as(u21, 0xc9), to_upper(0xe9));
    try std.testing.expectEqual(@as(u21, 0xe9), to_lower(0xc9));
    try std.testing.expectEqual(@as(u21, 'K'), to_upper('k'));
    // U+01C6 has the title case U+01C5 and the upper case U+01C4.
    try std.testing.expectEqual(@as(u21, 0x1c5), to_title(0x1c6));
    try std.testing.expectEqual(@as(u21, 0x1c4), to_upper(0x1c6));
    try std.testing.expect(is_letter(0x4e2d) and !is_cased(0x4e2d));
    try std.testing.expect(!is_printable(0x200b));
}
