//! The proofs of the code points of a text that need not be UTF-8 (`zig build prove -Dsapo`).
const characters = @import("value/characters.zig");
const sapo = @import("sapo");

/// One byte more than the longest code point, so the text can go on after it.
const len_max = 5;
const options: sapo.Options = .{ .unwind = len_max + 1 };

/// What the callers rely on: a loop that goes on by `len` bytes ends, and stays inside the text.
fn check(found: characters.CodePoint, text: []const u8) void {
    sapo.assert(found.len >= 1 and found.len <= text.len, "the code point lies inside the text");
    sapo.assert(found.value <= 0x10ffff, "it is a code point of Unicode");
}

pub fn proof_the_first_code_point_lies_in_the_text() void {
    var storage: [len_max]u8 = undefined;
    const text = sapo.any_slice(u8, &storage);
    sapo.assume(text.len > 0);
    check(characters.first_code_point(text), text);
}
pub const proof_the_first_code_point_lies_in_the_text_options = options;

/// `first_code_point` reads the last code point the same from its start, and no longer code point ends the text.
pub fn proof_the_last_code_point_lies_in_the_text() void {
    var storage: [len_max]u8 = undefined;
    const text = sapo.any_slice(u8, &storage);
    sapo.assume(text.len > 0);
    const last = characters.last_code_point(text);
    check(last, text);
    const from_its_start = characters.first_code_point(text[text.len - last.len ..]);
    sapo.assert(from_its_start.value == last.value and from_its_start.len == last.len, "it reads the same from its start");
    const len = sapo.any(usize);
    sapo.assume(len >= 1 and len <= text.len);
    const other = characters.first_code_point(text[text.len - len ..]);
    sapo.assert(other.len != len or len <= last.len, "no longer code point ends the text");
}
pub const proof_the_last_code_point_lies_in_the_text_options = options;
