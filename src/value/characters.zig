//! The parts of a text: its bytes and its code points. Each string of one byte is a constant of the program, so
//! a loop over the characters of an ASCII text needs no memory for them.
const std = @import("std");
const stdx = @import("stdx");
const heap_module = @import("heap.zig");
const integer = @import("integer.zig");
const keys = @import("keys.zig");
const object = @import("object.zig");
const value_module = @import("value.zig");

const Heap = heap_module.Heap;
const Value = value_module.Value;

const OneByte = extern struct {
    string: object.String align(8),
    byte: u8,
    padding: [3]u8 = @splat(0),
};

const one_byte_strings: [256]OneByte = blk: {
    @setEvalBranchQuota(1_000_000);
    var strings: [256]OneByte = undefined;
    for (&strings, 0..) |*string, i| {
        const byte: u8 = @intCast(i);
        // The hash is there from the start, because nothing may write to these.
        string.* = .{ .string = .{ .len = 1, .hash = keys.hash_text(&.{byte}) }, .byte = byte };
    }
    break :blk strings;
};

const empty_string: object.String align(8) = .{ .len = 0, .hash = keys.hash_text("") };

pub fn one_byte(byte: u8) Value {
    return .from_object(&one_byte_strings[byte].string);
}

pub fn empty() Value {
    return .from_object(&empty_string);
}

/// A string object with this text. An empty one or one of one byte is a constant of the program.
pub fn string_of(heap: *Heap, text: []const u8) Heap.Error!Value {
    if (text.len == 0) return empty();
    if (text.len == 1) return one_byte(text[0]);
    return .from_object(try heap.new_string(text));
}

/// Whether each character is ASCII. The loop never stops early, so that the compiler can use vectors.
pub fn is_ascii(text: []const u8) bool {
    var bits: u8 = 0;
    for (text) |byte| bits |= byte;
    return bits < 0x80;
}

pub const CodePoint = struct { value: u21, len: usize };

/// The code point that a text starts with. A byte that starts none counts as U+FFFD.
pub fn first_code_point(text: []const u8) CodePoint {
    const invalid: CodePoint = .{ .value = std.unicode.replacement_character, .len = 1 };
    if (text[0] < 0x80) return .{ .value = text[0], .len = 1 };
    const len = std.unicode.utf8ByteSequenceLength(text[0]) catch return invalid;
    if (len > text.len) return invalid;
    const code_point = std.unicode.utf8Decode(text[0..len]) catch return invalid;
    return .{ .value = code_point, .len = len };
}

/// Whether UTF-8 has this byte only after the first byte of a code point.
pub fn is_continuation_byte(byte: u8) bool {
    return byte & 0xc0 == 0x80;
}

/// The code point that a text ends with, by the same rules.
pub fn last_code_point(text: []const u8) CodePoint {
    // A code point has four bytes at most, and each byte after its first is a continuation byte.
    for (1..@min(text.len, 4) + 1) |len| {
        if (is_continuation_byte(text[text.len - len])) continue;
        const found = first_code_point(text[text.len - len ..]);
        if (found.len == len) return found;
        break;
    }
    return .{ .value = std.unicode.replacement_character, .len = 1 };
}

/// Goes through the code points of a text.
pub const Iterator = struct {
    text: []const u8,
    /// Where the next one starts.
    at: usize = 0,

    pub fn next(iterator: *Iterator) ?CodePoint {
        if (iterator.at >= iterator.text.len) return null;
        const found = first_code_point(iterator.text[iterator.at..]);
        iterator.at += found.len;
        return found;
    }
};

pub fn count_code_points(text: []const u8) usize {
    var count: usize = 0;
    var iterator: Iterator = .{ .text = text };
    while (iterator.next()) |_| count += 1;
    return count;
}

/// The next element of a view. `position` counts bytes.
pub fn next_of_view(heap: *Heap, view: *const object.StringView, position: *u64) Heap.Error!?Value {
    const text = view.text();
    const at: usize = @intCast(position.*);
    if (at >= text.len) return null;
    if (view.unit == .byte) {
        position.* += 1;
        return if (view.is_ordinal) .from_small(text[at]) else one_byte(text[at]);
    }
    const code_point = first_code_point(text[at..]);
    position.* += code_point.len;
    if (view.is_ordinal) return .from_small(code_point.value);
    if (code_point.value == std.unicode.replacement_character) return try string_of(heap, "\u{fffd}");
    return try string_of(heap, text[at..][0..code_point.len]);
}

test "a text falls into code points" {
    try std.testing.expectEqual(@as(usize, 3), count_code_points("a\u{e9}\xff"));
    try std.testing.expectEqualStrings("a", one_byte('a').cast(object.String).text());
    try std.testing.expectEqual(@as(usize, 0), empty().cast(object.String).len);
}
