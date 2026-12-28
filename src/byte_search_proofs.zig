//! The proof of the search with vectors, for every text of up to `len_max` bytes and every three
//! wanted bytes (`zig build prove -Dsapo`).
const byte_search = @import("syntax/byte_search.zig");
const sapo = @import("sapo");

const block_len = byte_search.block_len;
/// Two blocks, and some bytes after them.
const len_max = 2 * block_len + 3;

/// The search gives the first wanted byte, or null when there is none. It reads no byte outside the text.
pub fn proof_a_search_finds_the_first_wanted_byte() void {
    var storage: [len_max]u8 = undefined;
    const text = sapo.any_slice(u8, &storage);
    const wanted = sapo.any([3]u8);
    const found = byte_search.find_any(text, wanted);
    if (found) |position| {
        sapo.assert(position < text.len, "the position is inside the text");
        sapo.assert(is_wanted(text[position], wanted), "the byte is a wanted one");
    }
    const other = sapo.any(usize);
    sapo.assume(other < found orelse text.len);
    sapo.assert(!is_wanted(text[other], wanted), "no wanted byte comes before it");
}
pub const proof_a_search_finds_the_first_wanted_byte_options: sapo.Options = .{ .unwind = block_len + 1 };

fn is_wanted(byte: u8, wanted: [3]u8) bool {
    return byte == wanted[0] or byte == wanted[1] or byte == wanted[2];
}
