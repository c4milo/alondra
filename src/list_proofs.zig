//! The proofs of the changes of a list, for lists of up to `len_max` elements (`zig build prove -Dsapo`).
const list_module = @import("value/list.zig");
const object = @import("value/object.zig");
const sapo = @import("sapo");
const value_module = @import("value/value.zig");

const Heap = @import("value/heap.zig").Heap;
const List = object.List;
const Value = value_module.Value;

const len_max = 4;
const options: sapo.Options = .{ .unwind = 2 * len_max + 2, .copy_len_max = len_max };

/// The words of the elements, and one more on each side that no change may touch.
const Elements = [len_max + 2]u64;

/// A list of up to `len_max` elements, which lie in `words` between the first and the last word.
fn any_list(words: *Elements) List {
    words.* = sapo.any(Elements);
    const len = sapo.any(u32);
    sapo.assume(len <= len_max);
    return .{ .len = len, .capacity = len_max, .items = @ptrCast(words[1..]) };
}

fn any_index(len: usize) usize {
    const index = sapo.any(usize);
    sapo.assume(index < len);
    return index;
}

fn any_value() Value {
    return @enumFromInt(sapo.any(u64));
}

/// An insertion moves each element at or after the index by one place, and writes nothing outside the list.
pub fn proof_an_insertion_moves_the_elements_after_it() void {
    var words: Elements = undefined;
    var list = any_list(&words);
    sapo.assume(list.len < len_max);
    const before = words;
    const index = any_index(list.len + 1);
    const value = any_value();
    var heap: Heap = undefined;
    list_module.insert(&heap, &list, index, value) catch return sapo.assert(false, "the list has space");
    const place = any_index(words.len);
    const expected = if (place == index + 1)
        value.bits()
    else if (place > index + 1 and place <= list.len)
        before[place - 1]
    else
        before[place];
    sapo.assert(words[place] == expected, "each element is in its place");
}
pub const proof_an_insertion_moves_the_elements_after_it_options: sapo.Options = .{
    .unwind = options.unwind,
    .copy_len_max = len_max,
    .stubs = &.{sapo.stub_private("value.list.grow", refuse_growth)},
};

/// The list of that proof has space for one more element, so `grow` must not run.
fn refuse_growth(heap: *Heap, list: *List, more: usize) Heap.Error!void {
    _ = .{ heap, list, more };
    return error.HeapFull;
}

/// A removal gives the element, and moves the ones after it.
pub fn proof_a_removal_closes_the_gap() void {
    var words: Elements = undefined;
    var list = any_list(&words);
    const before = words;
    const len = list.len;
    const index = any_index(len);
    const removed = list_module.remove(&list, index);
    sapo.assert(removed.bits() == before[index + 1] and list.len == len - 1, "the element leaves the list");
    const place = any_index(words.len);
    const has_moved = place > index and place <= list.len;
    sapo.assert(words[place] == before[if (has_moved) place + 1 else place], "each other element is in its place");
}
pub const proof_a_removal_closes_the_gap_options = options;

/// A full list that is not the last block moves to a new one, with its elements.
pub fn proof_a_full_list_moves_with_its_elements() void {
    var words: Elements = undefined;
    var list = any_list(&words);
    sapo.assume(list.len == len_max);
    var memory: [2 * len_max]u64 align(Heap.block_alignment) = undefined;
    var heap: Heap = .init(@ptrCast(&memory));
    const value = any_value();
    list_module.append(&heap, &list, value) catch return sapo.assert(false, "the heap has space");
    sapo.assert(list.len == len_max + 1 and list.capacity == 2 * len_max, "the list has twice the space");
    sapo.assert(@intFromPtr(list.items) == @intFromPtr(&memory) and heap.used_bytes() == @sizeOf(@TypeOf(memory)), "it fills the new block");
    const index = any_index(list.len);
    sapo.assert(memory[index] == if (index == len_max) value.bits() else words[index + 1], "each element moved");
}
pub const proof_a_full_list_moves_with_its_elements_options = options;

/// `a.extend(a)` reads the elements of a full list while the list moves.
pub fn proof_a_full_list_extends_itself() void {
    var words: Elements = sapo.any(Elements);
    var list: List = .{ .len = len_max, .capacity = len_max, .items = @ptrCast(words[1..]) };
    var memory: [2 * len_max]u64 align(Heap.block_alignment) = undefined;
    var heap: Heap = .init(@ptrCast(&memory));
    list_module.extend(&heap, &list, list.slice()) catch return sapo.assert(false, "the heap has space");
    sapo.assert(list.len == 2 * len_max and list.capacity == 2 * len_max, "the list has twice the elements");
    const index = any_index(memory.len);
    sapo.assert(memory[index] == words[1 + index % len_max], "each element is right");
}
pub const proof_a_full_list_extends_itself_options: sapo.Options = .{
    .unwind = options.unwind,
    .copy_len_max = len_max,
    // This proof takes 907 MiB when it holds. When the code is wrong, it needs more than the limit of build/prove.zig.
    .memory_mib = 2048,
};
