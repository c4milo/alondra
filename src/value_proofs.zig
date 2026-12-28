//! The proofs of the words of values, for every small integer and every address of an object (`zig build prove -Dsapo`).
const sapo = @import("sapo");

const Value = @import("value/value.zig").Value;

/// A small integer comes back as it went in, and no other kind of value has its word.
pub fn proof_a_small_integer_comes_back() void {
    const number: i64 = sapo.any(i63);
    const value: Value = .from_small(number);
    sapo.assert(value.small() == number, "the integer is the same");
    sapo.assert(value.is_small() and !value.is_object(), "the word is an integer");
    sapo.assert(value.kind() == .integer, "its kind needs no object");
}

/// The address of an object is never read as an integer, as a constant or as a variable without a value.
pub fn proof_a_pointer_is_only_a_pointer() void {
    const address = sapo.any(u64);
    sapo.assume(address != 0 and address % 8 == 0);
    const value: Value = .from_object(@as(*align(8) const anyopaque, @ptrFromInt(address)));
    sapo.assert(value.is_object() and !value.is_small(), "the word is a pointer");
    sapo.assert(value != .unbound and value != .none and !value.is_bool(), "the word is no constant");
    sapo.assert(@intFromPtr(value.header()) == address, "the address is the same");
}

/// `are_small` is true only when both words are integers, so the fast paths never compute with an address.
pub fn proof_two_small_integers_are_both_integers() void {
    const left: Value = @enumFromInt(sapo.any(u64));
    const right: Value = @enumFromInt(sapo.any(u64));
    sapo.assert(Value.are_small(left, right) == (left.is_small() and right.is_small()), "both are integers");
}
