//! The proofs of indexes and slices (`zig build prove -Dsapo`).
const sapo = @import("sapo");
const subscript = @import("run/subscript.zig");

/// An index of any size names an element, or nothing.
pub fn proof_an_index_lies_in_the_collection() void {
    const index = sapo.any(i64);
    const len = any_len();
    const position = subscript.position_within(index, len) orelse
        return sapo.assert(index >= len or index < -len, "only an index outside is refused");
    sapo.assert(position < len, "the position is inside");
    const from_start = if (index < 0) @as(i128, index) + len else index;
    sapo.assert(position == from_start, "a negative index counts from the end");
}

/// A range can have as many elements as an `i64` can count.
fn any_len() i64 {
    const len = sapo.any(i64);
    sapo.assume(len >= 0);
    return len;
}

/// What `a[start:stop:step]` chooses, with any bounds, or without them.
fn any_selection(len: i64) subscript.Selection {
    const step = sapo.any(i64);
    sapo.assume(step != 0);
    return subscript.select_between(len, sapo.any(?i64), sapo.any(?i64), step);
}

/// The first position of a slice lies in the collection, for any length, bounds and step.
pub fn proof_a_slice_starts_in_its_collection() void {
    const len = any_len();
    const selection = any_selection(len);
    sapo.assert(selection.len <= len, "a slice has no more elements than its collection");
    if (selection.len == 0) return;
    sapo.assert(selection.start >= 0 and selection.start < len, "the first position is inside");
}

/// The elements of the collections below.
const elements_max = 6;

/// A copy reads and writes only elements of the two sequences, for any bounds and any step.
pub fn proof_a_slice_copies_its_elements() void {
    var storage: [elements_max]u8 = undefined;
    const source = sapo.any_slice(u8, &storage);
    const selection = any_selection(@intCast(source.len));
    var target: [elements_max]u8 = undefined;
    subscript.copy(u8, target[0..selection.len], source, selection);
    const index = sapo.any(usize);
    sapo.assume(index < selection.len);
    const position = selection.start + @as(i128, index) * selection.step;
    sapo.assert(position >= 0 and position < source.len, "each position is inside");
    sapo.assert(target[index] == source[@intCast(position)], "each element is the right one");
}
pub const proof_a_slice_copies_its_elements_options: sapo.Options = .{ .unwind = elements_max + 1, .copy_len_max = elements_max };
