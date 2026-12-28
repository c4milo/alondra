//! The classes of characters, such as letters and digits, and their upper, lower and title case, by Unicode.
const std = @import("std");
const stdx = @import("stdx");

const Range = stdx.unicode.Range;

/// The most characters that differ from each other only in case. Unicode calls such a group an orbit.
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

/// Whether the character can start a word in a title: a title-case letter such as U+01C5, or a plain capital.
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
    // The capital of this letter is `SS`, and Unicode has no single character for it.
    if (is_in(upper_ranges, code_point) or code_point == sharp_s) return code_point;
    if (code_point == dotless_i) return 'I';
    return find_in_orbit(code_point, upper_ranges) orelse find_in_orbit(code_point, title_ranges) orelse
        shift_symbol(code_point, .upper);
}

pub fn to_lower(code_point: u21) u21 {
    if (code_point < 0x80) return std.ascii.toLower(@intCast(code_point));
    // `find_in_orbit` would give another small letter for the last three, and nothing for the first.
    switch (code_point) {
        capital_dotted_i => return 'i',
        capital_mu => return capital_mu + 0x20,
        capital_sigma => return capital_sigma + 0x20,
        capital_monograph_uk => return capital_monograph_uk + 1,
        else => {},
    }
    if (is_in(upper_ranges, code_point) or is_in(title_ranges, code_point)) return find_in_orbit(code_point, lower_ranges) orelse code_point;
    return shift_symbol(code_point, .lower);
}

pub fn to_title(code_point: u21) u21 {
    if (code_point < 0x80) return std.ascii.toUpper(@intCast(code_point));
    // Georgian writes no capital at the start of a word.
    if (is_in(title_ranges, code_point) or (code_point >= georgian_first and code_point <= georgian_last)) return code_point;
    return find_in_orbit(code_point, title_ranges) orelse to_upper(code_point);
}

const sharp_s = 0xdf;
const capital_dotted_i = 0x130;
const dotless_i = 0x131;
const capital_mu = 0x39c;
const capital_sigma = 0x3a3;
const capital_monograph_uk = 0xa64a;
const georgian_first = 0x10d0;
const georgian_last = 0x10ff;

/// The other case of a Roman numeral or of a letter in a circle. Unicode counts them as no letters.
fn shift_symbol(code_point: u21, case: enum { upper, lower }) u21 {
    const groups = [_]struct { first: u21, len: u21 }{ .{ .first = 0x2160, .len = 16 }, .{ .first = 0x24b6, .len = 26 } };
    for (groups) |group| {
        const small = group.first + group.len;
        if (case == .lower and code_point >= group.first and code_point < small) return code_point + group.len;
        if (case == .upper and code_point >= small and code_point < small + group.len) return code_point - group.len;
    }
    return code_point;
}

/// The first other member of the orbit, by its number, that lies in the ranges. The members that were
/// added for old encodings, such as the Angstrom sign, have higher numbers.
fn find_in_orbit(code_point: u21, ranges: []const Range) ?u21 {
    var found: ?u21 = null;
    var member: u21 = code_point;
    for (0..orbit_max) |_| {
        member = @intCast(stdx.unicode.simple_fold(member));
        if (member == code_point) break;
        if (is_in(ranges, member) and (found == null or member < found.?)) found = member;
    }
    return found;
}

test "the cases of a letter" {
    try std.testing.expectEqual(@as(u21, 0xc9), to_upper(0xe9));
    try std.testing.expectEqual(@as(u21, 0xe9), to_lower(0xc9));
    try std.testing.expectEqual(@as(u21, 'K'), to_upper('k'));
    // U+01C6 has the title case U+01C5 and the upper case U+01C4.
    try std.testing.expectEqual(@as(u21, 0x1c5), to_title(0x1c6));
    try std.testing.expectEqual(@as(u21, 0x1c4), to_upper(0x1c6));
    try std.testing.expectEqual(@as(u21, 0xc5), to_upper(0xe5));
    try std.testing.expectEqual(@as(u21, 0x3a9), to_upper(0x3c9));
    try std.testing.expectEqual(@as(u21, 0x3c3), to_lower(0x3a3));
    try std.testing.expectEqual(@as(u21, 0x1fbc), to_upper(0x1fb3));
    try std.testing.expectEqual(@as(u21, 0x24d0), to_lower(0x24b6));
    try std.testing.expectEqual(@as(u21, 0x10d0), to_title(0x10d0));
    try std.testing.expect(is_letter(0x4e2d) and !is_cased(0x4e2d));
    try std.testing.expect(!is_printable(0x200b));
}
