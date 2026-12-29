//! The hash table behind a dict and a set. It keeps its entries in the order of their insertion, so an
//! iteration gives the same order in every run and on every host.
//!
//! The entries lie in one array. A table of up to `linear_max` entries has nothing else: a lookup compares
//! the hashes one by one. A larger one has an index too, an open-addressed array of positions.
//!
//! The table knows nothing of what its keys mean. The caller gives the hash, and `keys.zig` compares.
const std = @import("std");
const heap_module = @import("heap.zig");
const limits = @import("../limits.zig");
const object = @import("object.zig");
const value_module = @import("value.zig");

const Heap = heap_module.Heap;
const Value = value_module.Value;

pub const Entry = extern struct {
    /// `unbound` in an entry that was removed.
    key: Value,
    value: Value,
    hash: u32,
    padding: u32 = 0,
};

/// The entries of a table that needs no index.
pub const linear_max = 8;
pub const capacity_first = 4;

/// One place of the index. It holds the hash too, so most lookups read only the entry that they want.
pub const Place = packed struct(u64) {
    hash: u32,
    /// The position of the entry plus one. Zero is an empty place.
    position: u32,

    const empty: Place = .{ .hash = 0, .position = 0 };
};

pub const Table = extern struct {
    entries: [*]Entry = undefined,
    places: [*]Place = undefined,
    /// The entries that are in use or were removed.
    len: u32 = 0,
    /// The entries that are in use.
    count: u32 = 0,
    capacity: u32 = 0,
    padding: u32 = 0,

    /// Every entry, including the removed ones, whose key is `unbound`.
    pub inline fn all(table: *const Table) []Entry {
        return table.entries[0..table.len];
    }

    inline fn is_linear(table: *const Table) bool {
        return table.capacity <= linear_max;
    }

    inline fn place_mask(table: *const Table) u32 {
        std.debug.assert(std.math.isPowerOfTwo(table.capacity));
        return table.capacity * 2 - 1;
    }

    /// Where a lookup of `hash` starts. The caller compares the key of each entry that `next` gives.
    pub inline fn first(table: *const Table, hash: u32) Cursor {
        return .{ .next = if (table.is_linear()) 0 else hash & table.place_mask() };
    }

    pub const Cursor = struct { next: u32 };

    /// The position of the next entry with this hash, or null when no other has it.
    pub inline fn next(table: *const Table, hash: u32, cursor: *Cursor) ?u32 {
        if (table.is_linear()) return table.next_linear(hash, cursor);
        const mask = table.place_mask();
        // At least half of the places are empty, so the loop ends.
        for (0..mask + 1) |_| {
            const place = table.places[cursor.next];
            if (place.position == 0) return null;
            cursor.next = (cursor.next + 1) & mask;
            if (place.hash != hash) continue;
            std.debug.assert(place.position <= table.len);
            return place.position - 1;
        }
        unreachable;
    }

    inline fn next_linear(table: *const Table, hash: u32, cursor: *Cursor) ?u32 {
        for (table.entries[cursor.next..table.len], cursor.next..) |*entry, position| {
            if (entry.hash != hash) continue;
            cursor.next = @intCast(position + 1);
            return @intCast(position);
        }
        return null;
    }

    /// The position of the string with this text. It needs no evaluator, so the compiler uses it too.
    pub fn find_text(table: *const Table, hash: u32, text: []const u8) ?u32 {
        var cursor = table.first(hash);
        while (table.next(hash, &cursor)) |position| {
            const string = table.entries[position].key.as(object.String) orelse continue;
            if (std.mem.eql(u8, string.text(), text)) return position;
        }
        return null;
    }

    /// Adds the string, whose hash is known, or changes its value.
    pub fn put_string(table: *Table, heap: *Heap, string: *object.String, value: Value) Heap.Error!void {
        std.debug.assert(string.hash != 0);
        if (table.find_text(string.hash, string.text())) |position| {
            table.entries[position].value = value;
            return;
        }
        try table.append(heap, string.hash, .from_object(string), value);
    }

    /// Adds a key that the table does not hold.
    pub fn append(table: *Table, heap: *Heap, hash: u32, key: Value, value: Value) Heap.Error!void {
        std.debug.assert(key != .unbound);
        if (table.len == table.capacity) try table.grow(heap);
        std.debug.assert(table.count <= table.len);
        std.debug.assert(table.len < table.capacity);
        const position = table.len;
        table.entries[position] = .{ .key = key, .value = value, .hash = hash };
        table.len += 1;
        table.count += 1;
        if (!table.is_linear()) table.write_place(hash, position);
    }

    pub fn remove(table: *Table, position: u32) void {
        std.debug.assert(position < table.len);
        std.debug.assert(table.entries[position].key != .unbound);
        // The place in the index stays. It leads to this entry, which no longer equals any key.
        table.entries[position].key = .unbound;
        table.entries[position].value = .unbound;
        table.count -= 1;
        if (table.count == 0) table.clear();
    }

    /// The oldest entry, or null in an empty table.
    pub fn first_position(table: *const Table) ?u32 {
        for (table.all(), 0..) |*entry, position| {
            if (entry.key != .unbound) return @intCast(position);
        }
        return null;
    }

    pub fn clear(table: *Table) void {
        table.len = 0;
        table.count = 0;
        table.clear_places();
    }

    fn clear_places(table: *Table) void {
        if (table.capacity == 0 or table.is_linear()) return;
        for (table.places[0 .. table.place_mask() + 1]) |*place| place.* = .empty;
    }

    /// Makes room for `more` entries, so that the next appends need no other block.
    pub fn reserve(table: *Table, heap: *Heap, more: usize) Heap.Error!void {
        if (table.count + more <= table.capacity) return;
        try table.move(heap, table.count + more);
    }

    fn grow(table: *Table, heap: *Heap) Heap.Error!void {
        // When many entries are removed, the others move together and the table keeps its block.
        if (table.count < table.capacity / 2) return table.compact();
        try table.move(heap, @as(usize, table.capacity) * 2);
    }

    fn move(table: *Table, heap: *Heap, wanted: usize) Heap.Error!void {
        if (wanted > limits.elements_max) return error.HeapFull;
        const capacity = std.math.ceilPowerOfTwoAssert(usize, @max(wanted, capacity_first));
        std.debug.assert(capacity > table.count);
        const entries = try heap.allocate_array(Entry, capacity);
        // The table changes only when it has both blocks, because a host can read it after a full heap.
        const places: []Place = if (capacity > linear_max) try heap.allocate_array(Place, capacity * 2) else &.{};
        const old = table.all();
        table.entries = entries.ptr;
        table.places = places.ptr;
        table.capacity = @intCast(capacity);
        table.take(old);
    }

    fn compact(table: *Table) void {
        table.take(table.all());
    }

    /// Writes the entries of `old` that are in use from the start of the array. `old` can be that array.
    fn take(table: *Table, old: []Entry) void {
        table.clear_places();
        var len: u32 = 0;
        for (old) |entry| {
            if (entry.key == .unbound) continue;
            table.entries[len] = entry;
            if (!table.is_linear()) table.write_place(entry.hash, len);
            len += 1;
        }
        std.debug.assert(len == table.count);
        table.len = len;
    }

    fn write_place(table: *Table, hash: u32, position: u32) void {
        const mask = table.place_mask();
        var at = hash & mask;
        for (0..mask + 1) |_| {
            if (table.places[at].position == 0) break;
            at = (at + 1) & mask;
        }
        std.debug.assert(table.places[at].position == 0);
        table.places[at] = .{ .hash = hash, .position = position + 1 };
    }
};

fn find_small(table: *const Table, hash: u32, small: i64) ?u32 {
    var cursor = table.first(hash);
    while (table.next(hash, &cursor)) |position| {
        if (table.entries[position].key == Value.from_small(small)) return position;
    }
    return null;
}

test "a table keeps its order through growth and removals" {
    var memory: [64 << 10]u8 align(Heap.block_alignment) = undefined;
    var heap: Heap = .init(&memory);
    var table: Table = .{};
    // Few different hashes, so many keys share one.
    for (0..100) |i| try table.append(&heap, @intCast(i % 7), .from_small(@intCast(i)), .none);
    for (0..100) |i| {
        if (i % 3 != 0) table.remove(find_small(&table, @intCast(i % 7), @intCast(i)).?);
    }
    for (100..200) |i| try table.append(&heap, @intCast(i % 7), .from_small(@intCast(i)), .none);
    var last: i64 = -1;
    for (table.all()) |entry| {
        if (entry.key == .unbound) continue;
        try std.testing.expect(entry.key.small() > last);
        last = entry.key.small();
    }
    try std.testing.expectEqual(@as(u32, 134), table.count);
    try std.testing.expect(find_small(&table, 1, 1) == null);
    try std.testing.expect(find_small(&table, 3, 3) != null);
    try std.testing.expect(find_small(&table, 199 % 7, 199) != null);
}

test "a table that loses as many keys as it gets needs no more room" {
    var memory: [8 << 10]u8 align(Heap.block_alignment) = undefined;
    var heap: Heap = .init(&memory);
    var table: Table = .{};
    for (0..20) |i| try table.append(&heap, @intCast(i), .from_small(@intCast(i)), .none);
    for (20..10_000) |i| {
        table.remove(find_small(&table, @intCast(i - 20), @intCast(i - 20)).?);
        try table.append(&heap, @intCast(i), .from_small(@intCast(i)), .none);
    }
    try std.testing.expectEqual(@as(u32, 20), table.count);
}
