//! A stack of items in the scratch memory, for lists whose length the parser learns only at their end.
//! Lists nest, so an inner one uses the room above an outer one.
const std = @import("std");
const heap_module = @import("../value/heap.zig");

const Heap = heap_module.Heap;

pub fn Stack(comptime Item: type) type {
    return struct {
        items: []Item = &.{},
        len: usize = 0,

        const Self = @This();
        const capacity_first = 64;

        pub fn push(stack: *Self, heap: *Heap, item: Item) Heap.Error!void {
            if (stack.len == stack.items.len) try stack.grow(heap);
            stack.items[stack.len] = item;
            stack.len += 1;
        }

        fn grow(stack: *Self, heap: *Heap) Heap.Error!void {
            const larger = try heap.allocate_scratch(Item, @max(capacity_first, stack.items.len * 2));
            @memcpy(larger[0..stack.len], stack.items[0..stack.len]);
            stack.items = larger;
        }

        pub fn all(stack: *const Self) []Item {
            return stack.items[0..stack.len];
        }

        /// The items in memory that outlives the compilation.
        pub fn keep(stack: *const Self, heap: *Heap) Heap.Error![]Item {
            const kept = try heap.allocate_array(Item, stack.len);
            @memcpy(kept, stack.all());
            return kept;
        }

        /// Takes the items above `mark`, an earlier `len`, as a list of their own.
        pub fn take(stack: *Self, heap: *Heap, mark: usize) Heap.Error![]Item {
            std.debug.assert(mark <= stack.len);
            const taken = try heap.allocate_scratch(Item, stack.len - mark);
            @memcpy(taken, stack.items[mark..stack.len]);
            stack.len = mark;
            return taken;
        }
    };
}

test "an inner list leaves the outer one" {
    var memory: [4096]u8 align(Heap.block_alignment) = undefined;
    var heap: Heap = .init(&memory);
    var stack: Stack(u32) = .{};
    for (0..70) |i| try stack.push(&heap, @intCast(i));
    const mark = stack.len;
    try stack.push(&heap, 100);
    try std.testing.expectEqualSlices(u32, &.{100}, try stack.take(&heap, mark));
    try std.testing.expectEqual(@as(usize, 70), (try stack.take(&heap, 0)).len);
}
