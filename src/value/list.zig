//! Lists: how they are made and how they grow. The functions here do not check that the list may change. Their
//! caller calls `check_mutable` first.
const std = @import("std");
const evaluator_module = @import("../run/evaluator.zig");
const heap_module = @import("heap.zig");
const limits = @import("../limits.zig");
const object = @import("object.zig");
const value_module = @import("value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Heap = heap_module.Heap;
const List = object.List;
const Value = value_module.Value;

const capacity_first = 4;

pub fn create(heap: *Heap, items: []const Value) Heap.Error!Value {
    const list = try create_buffer(heap, items.len);
    for (list.slice(), items) |*slot, item| slot.* = item;
    return .from_object(list);
}

/// A list whose elements the caller writes before any other code sees it.
pub fn create_buffer(heap: *Heap, len: usize) Heap.Error!*List {
    const list = try create_with_capacity(heap, len);
    list.len = list.capacity;
    return list;
}

/// An empty list with room for `capacity` elements.
pub fn create_with_capacity(heap: *Heap, capacity: usize) Heap.Error!*List {
    if (capacity > limits.elements_max) return error.HeapFull;
    // The elements follow the list itself, so a new list takes one block.
    const list = try heap.create(List, capacity * @sizeOf(Value), .{ .capacity = @intCast(capacity) });
    list.items = @ptrFromInt(@intFromPtr(list) + @sizeOf(List));
    return list;
}

pub inline fn append(heap: *Heap, list: *List, value: Value) Heap.Error!void {
    if (list.len == list.capacity) try grow(heap, list, 1);
    std.debug.assert(list.len < list.capacity);
    list.items[list.len] = value;
    list.len += 1;
}

pub fn extend(heap: *Heap, list: *List, items: []const Value) Heap.Error!void {
    // `items` can be the elements of this same list. `grow` leaves the old block as it is, so they stay valid.
    if (list.len + items.len > list.capacity) try grow(heap, list, items.len);
    std.debug.assert(list.len + items.len <= list.capacity);
    for (list.items[list.len..][0..items.len], items) |*slot, item| slot.* = item;
    list.len += @intCast(items.len);
}

fn grow(heap: *Heap, list: *List, more: usize) Heap.Error!void {
    @branchHint(.unlikely);
    std.debug.assert(list.len <= list.capacity);
    std.debug.assert(list.len + more > list.capacity);
    const wanted = @max(list.len + more, @as(usize, list.capacity) * 2, capacity_first);
    if (wanted > limits.elements_max) return error.HeapFull;
    const block_end = @intFromPtr(list.items + list.capacity);
    // When nothing was made after the elements, they stay in place and their block gets longer.
    if (list.capacity > 0 and heap.extend(block_end, (wanted - list.capacity) * @sizeOf(Value))) {
        list.capacity = @intCast(wanted);
        return;
    }
    const items = try heap.allocate_array(Value, wanted);
    @memcpy(items[0..list.len], list.slice());
    list.items = items.ptr;
    list.capacity = @intCast(wanted);
}

/// Puts the value before the element at `index`.
pub fn insert(heap: *Heap, list: *List, index: usize, value: Value) Heap.Error!void {
    std.debug.assert(index <= list.len);
    try append(heap, list, value);
    const items = list.slice();
    @memmove(items[index + 1 ..], items[index .. items.len - 1]);
    items[index] = value;
}

pub fn remove(list: *List, index: usize) Value {
    std.debug.assert(index < list.len);
    const items = list.slice();
    const removed = items[index];
    @memmove(items[index .. items.len - 1], items[index + 1 ..]);
    list.len -= 1;
    return removed;
}

/// Fails when the list is frozen, or when a loop goes through it. `verb` completes "cannot … list".
pub inline fn check_mutable(evaluator: *Evaluator, list: *const List, verb: []const u8) Error!void {
    if (list.iterators == 0 and evaluator.is_mutable(list)) return;
    return refuse_change(evaluator, list, verb);
}

fn refuse_change(evaluator: *Evaluator, list: *const List, verb: []const u8) Error {
    if (!evaluator.is_mutable(list)) return evaluator.fail("cannot {s} frozen list", .{verb});
    return evaluator.fail("cannot {s} list during iteration", .{verb});
}

test "a list grows and changes in the middle" {
    var memory: [4096]u8 align(Heap.block_alignment) = undefined;
    var heap: Heap = .init(&memory);
    const list = (try create(&heap, &.{ .none, .true })).cast(List);
    for (0..20) |i| try append(&heap, list, .from_small(@intCast(i)));
    try insert(&heap, list, 1, .false);
    try std.testing.expectEqual(@as(u32, 23), list.len);
    try std.testing.expectEqual(Value.false, remove(list, 1));
    try extend(&heap, list, list.slice());
    try std.testing.expectEqual(@as(u32, 44), list.len);
    try std.testing.expectEqual(@as(i64, 19), list.items[43].small());
}
