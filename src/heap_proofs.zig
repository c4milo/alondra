//! The proofs of the heap and of `TextBuilder`, for a block of any size at any address (`zig build prove -Dsapo`).
//!
//! A new heap is valid. The proofs of `allocate`, `allocate_scratch`, `extend`, `shrink` and `freeze` start from any
//! valid heap and require a valid heap after the call, so these calls keep it valid in any order. `release_scratch`
//! is proved only directly after its `allocate_scratch`, and `allocate_scratch` only for bytes and limbs. The proofs
//! compute with addresses only, except the last one, which writes two strings to a small block.
const std = @import("std");
const limits = @import("limits.zig");
const object = @import("value/object.zig");
const sapo = @import("sapo");
const table = @import("value/table.zig");

const Heap = @import("value/heap.zig").Heap;
const TextBuilder = @import("value/text_builder.zig").TextBuilder;

/// No program has memory above this address.
const address_max = 1 << 62;
/// More bytes than any object needs. The largest one is the array of the entries of a table.
const allocation_bytes_max = limits.elements_max * 64;

/// The objects end before the scratch memory starts, both lie in the block, and the next object starts on 8 bytes.
fn is_valid(heap: *const Heap) bool {
    const start = @intFromPtr(heap.memory.ptr);
    return start <= heap.mutable_start and heap.mutable_start <= heap.end and heap.end <= heap.scratch_start and
        heap.scratch_start <= start + heap.memory.len and heap.end % 8 == 0 and heap.mutable_start % 8 == 0;
}

fn any_memory() []align(Heap.block_alignment) u8 {
    const address = sapo.any(usize);
    const len = sapo.any(usize);
    sapo.assume(address != 0 and address % Heap.block_alignment == 0);
    sapo.assume(address < address_max and len < address_max);
    return @as([*]align(Heap.block_alignment) u8, @ptrFromInt(address))[0..len];
}

fn any_heap() Heap {
    const heap: Heap = .{
        .memory = any_memory(),
        .end = sapo.any(usize),
        .scratch_start = sapo.any(usize),
        .mutable_start = sapo.any(usize),
    };
    sapo.assume(is_valid(&heap));
    return heap;
}

fn any_len(max: usize) usize {
    const len = sapo.any(usize);
    sapo.assume(len <= max);
    return len;
}

pub fn proof_a_new_heap_is_valid() void {
    const memory = any_memory();
    var heap: Heap = .init(memory);
    sapo.assert(is_valid(&heap), "the heap is valid");
    sapo.assert(heap.used_bytes() == 0, "the heap is empty");
}

/// A new object lies after all the others and before the scratch memory.
pub fn proof_an_object_overlaps_nothing() void {
    var heap = any_heap();
    const before = heap;
    const len = any_len(allocation_bytes_max);
    const start = @intFromPtr(heap.allocate(len) catch {
        sapo.assert(before.scratch_start - before.end < len + 8, "the heap was full");
        return sapo.assert(heap.end == before.end, "a refusal changes nothing");
    });
    sapo.assert(is_valid(&heap), "the heap stays valid");
    sapo.assert(start >= before.end and start % 8 == 0, "the object starts after the others");
    sapo.assert(start + len <= heap.end, "the object ends inside the used memory");
    sapo.assert(heap.scratch_start == before.scratch_start, "the scratch memory stays");
}

/// The product of a count and a size does not overflow for any array that the limits allow.
pub fn proof_an_array_holds_each_item() void {
    var heap = any_heap();
    const before = heap.end;
    const len = any_len(limits.elements_max);
    const items = heap.allocate_array(table.Entry, len) catch return;
    sapo.assert(items.len == len and @intFromPtr(items.ptr) == before, "the array is the new block");
    sapo.assert(before + len * @sizeOf(table.Entry) <= heap.end, "the last item ends inside it");
}

/// Scratch memory lies after the objects, and before the scratch memory that was there.
fn check_scratch(comptime Item: type) void {
    var heap = any_heap();
    const before = heap;
    const len = any_len(limits.elements_max);
    const items = heap.allocate_scratch(Item, len) catch
        return sapo.assert(heap.scratch_start == before.scratch_start, "a refusal changes nothing");
    const start = @intFromPtr(items.ptr);
    sapo.assert(is_valid(&heap), "the heap stays valid");
    sapo.assert(items.len == len and start % @alignOf(Item) == 0, "each item is on its alignment");
    sapo.assert(start >= heap.end and start + len * @sizeOf(Item) <= before.scratch_start, "it overlaps nothing");
    heap.release_scratch(before.scratch_start);
    sapo.assert(heap.scratch_start == before.scratch_start and heap.end == before.end, "all of it comes back");
}

pub fn proof_scratch_bytes_overlap_nothing() void {
    check_scratch(u8);
}

pub fn proof_scratch_limbs_overlap_nothing() void {
    check_scratch(std.math.big.Limb);
}

/// Only the last block grows, and never into the scratch memory.
pub fn proof_a_block_grows_only_into_free_memory() void {
    var heap = any_heap();
    const before = heap;
    const block_end = sapo.any(usize);
    const more = sapo.any(usize);
    sapo.assume(more % 8 == 0);
    const is_longer = heap.extend(block_end, more);
    sapo.assert(is_valid(&heap), "the heap stays valid");
    if (!is_longer) return sapo.assert(heap.end == before.end, "a refusal changes nothing");
    sapo.assert(block_end == before.end and heap.end == before.end + more, "the last block got longer");
}

/// A last block that gets shorter keeps the bytes before its new end.
pub fn proof_a_block_shrinks_to_its_new_end() void {
    var heap = any_heap();
    const before = heap;
    const block_end = sapo.any(usize);
    sapo.assume(block_end >= heap.mutable_start and block_end <= heap.end);
    heap.shrink(block_end);
    sapo.assert(is_valid(&heap), "the heap stays valid");
    sapo.assert(heap.end >= block_end and heap.end <= before.end, "the kept bytes stay used");
}

/// An object is mutable exactly when it was made after the last freeze.
pub fn proof_a_freeze_covers_each_object() void {
    var heap = any_heap();
    const address = sapo.any(usize);
    sapo.assume(address != 0);
    const pointer: *const anyopaque = @ptrFromInt(address);
    const is_new = address >= heap.mutable_start and address < heap.end;
    sapo.assert(heap.is_mutable(pointer) == is_new, "only the new objects are mutable");
    heap.freeze();
    sapo.assert(is_valid(&heap), "the heap stays valid");
    sapo.assert(!heap.is_mutable(pointer), "nothing is mutable after a freeze");
}

/// The bytes that a builder gives out follow the ones before them, and end before the scratch memory.
pub fn proof_a_text_grows_only_into_free_memory() void {
    var heap = any_heap();
    var builder: TextBuilder = .init(&heap);
    // Any text that earlier calls can leave: an empty one, or one that fits.
    builder.len = sapo.any(usize);
    const first = builder.start + @sizeOf(object.String);
    sapo.assume(builder.len <= limits.string_bytes_max);
    sapo.assume(builder.len == 0 or first + builder.len <= heap.scratch_start);
    const before = builder.len;
    const len = sapo.any(usize);
    const bytes = builder.reserve(len) catch return sapo.assert(builder.len == before, "a refusal changes nothing");
    sapo.assert(@intFromPtr(bytes.ptr) == first + before and bytes.len == len, "the bytes follow the text");
    sapo.assert(first + builder.len <= heap.scratch_start, "the text ends before the scratch memory");
    sapo.assert(builder.len <= limits.string_bytes_max, "the text has the size of a string");
}

/// The bytes of a string in the last proof.
const text_bytes_max = 9;

/// A second string leaves the bytes of the first one as they are.
pub fn proof_a_string_keeps_its_bytes() void {
    var memory: [64]u8 align(Heap.block_alignment) = undefined;
    var heap: Heap = .init(&memory);
    var storage: [2][text_bytes_max]u8 = undefined;
    const first_text = sapo.any_slice(u8, &storage[0]);
    const second_text = sapo.any_slice(u8, &storage[1]);
    const first = heap.new_string(first_text) catch return sapo.assert(false, "the block has space");
    const second = heap.new_string(second_text) catch return sapo.assert(false, "the block has space");
    check_text(first, first_text);
    check_text(second, second_text);
}
pub const proof_a_string_keeps_its_bytes_options: sapo.Options = .{ .copy_len_max = text_bytes_max };

fn check_text(string: *const object.String, expected: []const u8) void {
    const text = string.text();
    sapo.assert(text.len == expected.len, "the length is the same");
    const index = sapo.any(usize);
    sapo.assume(index < expected.len);
    sapo.assert(text[index] == expected[index], "each byte is the same");
}
