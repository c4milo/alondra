//! Finds the first of several bytes in a text, with vectors of 16 bytes.
const builtin = @import("builtin");
const std = @import("std");

/// x86-64 and AArch64 CPUs always have vectors of 16 bytes.
pub const block_len = 16;
const Block = @Vector(block_len, u8);

/// The position of the first byte that is one of `wanted`, an array, or null.
pub fn find_any(text: []const u8, wanted: anytype) ?usize {
    var at: usize = 0;
    while (at + block_len <= text.len) : (at += block_len) {
        const block: Block = text[at..][0..block_len].*;
        var is_wanted: @Vector(block_len, bool) = @splat(false);
        inline for (wanted) |wanted_byte| is_wanted |= block == @as(Block, @splat(wanted_byte));
        const mask: u16 = @bitCast(is_wanted);
        if (mask != 0) return at + first_set(mask);
    }
    for (text[at..], at..) |byte, position| {
        inline for (wanted) |wanted_byte| {
            if (byte == wanted_byte) return position;
        }
    }
    return null;
}

/// The lowest position in the mask. A big-endian CPU puts the first byte of a block in the highest bit.
inline fn first_set(mask: u16) usize {
    return if (builtin.cpu.arch.endian() == .big) @clz(mask) else @ctz(mask);
}

test "a search with vectors finds what std.mem.findAny finds" {
    const wanted = [_]u8{ '"', '\n' };
    // Two blocks and some bytes after them.
    const longest = 2 * block_len + 3;
    for (0..longest) |position| {
        var text: [longest]u8 = @splat('a');
        text[longest - 1] = '"';
        text[position] = '\n';
        for (0..longest + 1) |len| {
            try std.testing.expectEqual(std.mem.findAny(u8, text[0..len], &wanted), find_any(text[0..len], wanted));
        }
    }
}
