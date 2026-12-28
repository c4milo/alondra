//! A stack of items in the scratch memory, for lists whose length the parser learns only at their end.
//! Lists nest, so an inner one uses the room above an outer one.
const std = @import("std");
const heap_module = @import("../value/heap.zig");

const Heap = heap_module.Heap;

pub fn Pile(comptime Item: type) type {
    return struct {
        items: []Item = &.{},
        len: usize = 0,

        const Self = @This();
        const capacity_first = 64;

        pub fn push(pile: *Self, heap: *Heap, item: Item) Heap.Error!void {
            if (pile.len == pile.items.len) try pile.grow(heap);
            pile.items[pile.len] = item;
            pile.len += 1;
        }

        fn grow(pile: *Self, heap: *Heap) Heap.Error!void {
            const larger = try heap.allocate_scratch(Item, @max(capacity_first, pile.items.len * 2));
            @memcpy(larger[0..pile.len], pile.items[0..pile.len]);
            pile.items = larger;
        }

        pub fn all(pile: *const Self) []Item {
            return pile.items[0..pile.len];
        }

        /// The items in memory that outlives the compilation.
        pub fn keep(pile: *const Self, heap: *Heap) Heap.Error![]Item {
            const kept = try heap.allocate_array(Item, pile.len);
            @memcpy(kept, pile.all());
            return kept;
        }

        /// Takes the items above `mark`, an earlier `len`, as a list of their own.
        pub fn take(pile: *Self, heap: *Heap, mark: usize) Heap.Error![]Item {
            const taken = try heap.allocate_scratch(Item, pile.len - mark);
            @memcpy(taken, pile.items[mark..pile.len]);
            pile.len = mark;
            return taken;
        }
    };
}

test "an inner list leaves the outer one" {
    var memory: [4096]u8 align(Heap.block_alignment) = undefined;
    var heap: Heap = .init(&memory);
    var pile: Pile(u32) = .{};
    for (0..70) |i| try pile.push(&heap, @intCast(i));
    const mark = pile.len;
    try pile.push(&heap, 100);
    try std.testing.expectEqualSlices(u32, &.{100}, try pile.take(&heap, mark));
    try std.testing.expectEqual(@as(usize, 70), (try pile.take(&heap, 0)).len);
}
