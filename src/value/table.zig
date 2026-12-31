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

/// The places of the index that a lookup or an insertion can pass before the caller counts steps. At most half of the
/// places are in use, so ordinary keys almost never pass so many. Keys that a file chooses for their hashes do.
pub const places_uncounted_max = 128;
/// The places that a comparison of two keys with the same hash counts as.
pub const comparison_places = 8;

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
    /// Every entry before this position was removed. Later ones can be removed too.
    removed_len: u32 = 0,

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

    pub const Near = union(enum) { entry: u32, absent, far };

    /// The first entry with this hash, when a lookup finds it or an empty place before it has passed the uncounted
    /// places. Otherwise the lookup has to go far, and the caller must count its places.
    pub inline fn find_near(table: *const Table, hash: u32) Near {
        var cursor = table.first(hash);
        if (table.is_linear()) return if (table.next_linear(hash, &cursor)) |position| .{ .entry = position } else .absent;
        const mask = table.place_mask();
        for (0..places_uncounted_max) |_| {
            const place = table.places[cursor.next];
            if (place.position == 0) return .absent;
            if (place.hash == hash) return .{ .entry = place.position - 1 };
            cursor.next = (cursor.next + 1) & mask;
        }
        return .far;
    }

    /// The places that a lookup of `hash` has passed after the uncounted ones. `compared` is the places that its comparisons
    /// count as.
    pub inline fn count_passed(table: *const Table, hash: u32, cursor: Cursor, compared: usize) usize {
        const passed = if (table.is_linear()) 0 else (cursor.next -% hash) & table.place_mask();
        return (passed + compared) -| places_uncounted_max;
    }

    inline fn next_linear(table: *const Table, hash: u32, cursor: *Cursor) ?u32 {
        for (table.entries[cursor.next..table.len], cursor.next..) |*entry, position| {
            if (entry.hash != hash) continue;
            cursor.next = @intCast(position + 1);
            return @intCast(position);
        }
        return null;
    }

    /// The position of the string with this text. It counts no steps, so it is only for a table whose keys the host
    /// chooses. `keys.find_text` is for the others.
    pub fn find_text(table: *const Table, hash: u32, text: []const u8) ?u32 {
        return table.find_text_counted(hash, text).position;
    }

    pub const Found = struct {
        position: ?u32,
        /// The places that the lookup passed after the uncounted ones.
        places: usize,
    };

    /// As `find_text`, with the work that it took.
    pub fn find_text_counted(table: *const Table, hash: u32, text: []const u8) Found {
        var cursor = table.first(hash);
        var compared: usize = 0;
        const position = while (table.next(hash, &cursor)) |position| {
            compared += comparison_places;
            const string = table.entries[position].key.as(object.String) orelse continue;
            if (std.mem.eql(u8, string.text(), text)) break position;
            compared += text.len / @sizeOf(Place);
        } else null;
        return .{ .position = position, .places = table.count_passed(hash, cursor, compared) };
    }

    /// Adds the string, whose hash is known, or changes its value. As `find_text`, it counts no steps.
    pub fn put_string(table: *Table, heap: *Heap, string: *object.String, value: Value) Heap.Error!void {
        std.debug.assert(string.hash != 0);
        if (table.find_text(string.hash, string.text())) |position| {
            table.entries[position].value = value;
            return;
        }
        _ = try table.append(heap, string.hash, .from_object(string), value);
    }

    /// Adds a key that the table does not hold. It returns the places that it passed after the uncounted ones of each entry
    /// that it wrote. `keys.append` counts them as steps.
    pub fn append(table: *Table, heap: *Heap, hash: u32, key: Value, value: Value) Heap.Error!usize {
        std.debug.assert(key != .unbound);
        const grown = if (table.len == table.capacity) try table.grow(heap) else 0;
        std.debug.assert(table.count <= table.len);
        std.debug.assert(table.len < table.capacity);
        const position = table.len;
        table.entries[position] = .{ .key = key, .value = value, .hash = hash };
        table.len += 1;
        table.count += 1;
        return if (table.is_linear()) grown else grown + table.write_new_place(hash, position);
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

    /// The oldest entry, or null in an empty table. It passes each removed entry once, so to remove every entry of a
    /// table in this order takes linear time.
    pub fn first_position(table: *Table) ?u32 {
        for (table.all()[table.removed_len..]) |*entry| {
            if (entry.key != .unbound) return table.removed_len;
            table.removed_len += 1;
        }
        return null;
    }

    pub fn clear(table: *Table) void {
        // A large table can have few entries, many times. Then this takes the time of the entries, not of the capacity.
        if (table.len > table.capacity / 8) {
            table.clear_places();
        } else if (!table.is_linear()) {
            for (table.all()) |*entry| table.clear_places_from(entry.hash);
        }
        table.len = 0;
        table.count = 0;
        table.removed_len = 0;
    }

    /// Empties the places from the first one of `hash` up to an empty one. The place of an entry with this hash is one of
    /// them, or an earlier call has emptied it.
    fn clear_places_from(table: *Table, hash: u32) void {
        const mask = table.place_mask();
        var at = hash & mask;
        for (0..mask + 1) |_| {
            if (table.places[at].position == 0) return;
            table.places[at] = .empty;
            at = (at + 1) & mask;
        }
    }

    fn clear_places(table: *Table) void {
        if (table.capacity == 0 or table.is_linear()) return;
        for (table.places[0 .. table.place_mask() + 1]) |*place| place.* = .empty;
    }

    /// Makes room for `more` entries, so that the next appends need no other block. It counts no
    /// places, because each caller reserves an empty table.
    pub fn reserve(table: *Table, heap: *Heap, more: usize) Heap.Error!void {
        if (table.count + more <= table.capacity) return;
        _ = try table.move(heap, table.count + more);
    }

    fn grow(table: *Table, heap: *Heap) Heap.Error!usize {
        // When many entries are removed, the others move together and the table keeps its block.
        if (table.count < table.capacity / 2) return table.compact();
        return table.move(heap, @as(usize, table.capacity) * 2);
    }

    fn move(table: *Table, heap: *Heap, wanted: usize) Heap.Error!usize {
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
        return table.take(old);
    }

    fn compact(table: *Table) usize {
        return table.take(table.all());
    }

    /// Writes the entries of `old` that are in use from the start of the array. `old` can be that array.
    /// Returns the places that it passed after the uncounted ones of each entry.
    fn take(table: *Table, old: []Entry) usize {
        table.clear_places();
        var passed_places: usize = 0;
        var len: u32 = 0;
        for (old) |entry| {
            if (entry.key == .unbound) continue;
            table.entries[len] = entry;
            if (!table.is_linear()) passed_places += table.write_place(entry.hash, len);
            len += 1;
        }
        std.debug.assert(len == table.count);
        table.len = len;
        table.removed_len = 0;
        return passed_places;
    }

    /// Writes the place of an entry into an index that has no place of a removed one. Returns the places that it passed
    /// after the uncounted ones.
    fn write_place(table: *Table, hash: u32, position: u32) u32 {
        const mask = table.place_mask();
        var at = hash & mask;
        for (0..mask + 1) |_| {
            if (table.places[at].position == 0) break;
            at = (at + 1) & mask;
        }
        std.debug.assert(table.places[at].position == 0);
        table.places[at] = .{ .hash = hash, .position = position + 1 };
        return ((at -% hash) & mask) -| places_uncounted_max;
    }

    /// As `write_place`, but the entry can take the place of a removed one with the same hash. So a key that a file
    /// removes and adds many times keeps one place.
    fn write_new_place(table: *Table, hash: u32, position: u32) u32 {
        const mask = table.place_mask();
        var at = hash & mask;
        for (0..mask + 1) |_| {
            if (table.can_take_place(table.places[at], hash)) break;
            at = (at + 1) & mask;
        }
        std.debug.assert(table.can_take_place(table.places[at], hash));
        table.places[at] = .{ .hash = hash, .position = position + 1 };
        return ((at -% hash) & mask) -| places_uncounted_max;
    }

    inline fn can_take_place(table: *const Table, place: Place, hash: u32) bool {
        return place.position == 0 or (place.hash == hash and table.entries[place.position - 1].key == .unbound);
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
    for (0..100) |i| _ = try table.append(&heap, @intCast(i % 7), .from_small(@intCast(i)), .none);
    for (0..100) |i| {
        if (i % 3 != 0) table.remove(find_small(&table, @intCast(i % 7), @intCast(i)).?);
    }
    for (100..200) |i| _ = try table.append(&heap, @intCast(i % 7), .from_small(@intCast(i)), .none);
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

test "an insertion returns the places that it passes after the uncounted ones" {
    var memory: [64 << 10]u8 align(Heap.block_alignment) = undefined;
    var heap: Heap = .init(&memory);
    var table: Table = .{};
    try table.reserve(&heap, 512);
    // Every key starts at the place 0, and each one passes the places of those before it.
    for (0..512) |i| {
        const passed = try table.append(&heap, @intCast(i << 16), .from_small(@intCast(i)), .none);
        try std.testing.expectEqual(i -| places_uncounted_max, passed);
    }
    // The table grows, and writes every entry again.
    const again = 384 * 383 / 2;
    try std.testing.expectEqual(again + 384, try table.append(&heap, 512 << 16, .from_small(512), .none));
}

test "a near lookup finds the first entry that the complete lookup finds" {
    var memory: [64 << 10]u8 align(Heap.block_alignment) = undefined;
    var heap: Heap = .init(&memory);
    var table: Table = .{};
    // The table starts without an index. The keys have 40 hashes near each other, and later ones are removed too.
    for (0..400) |i| {
        _ = try table.append(&heap, @intCast((i * 7) % 40), .from_small(@intCast(i)), .none);
        if (i % 3 == 2) table.remove(@intCast(table.len - 2));
        for (0..50) |hash| {
            var cursor = table.first(@intCast(hash));
            const expected = table.next(@intCast(hash), &cursor);
            switch (table.find_near(@intCast(hash))) {
                .entry => |position| try std.testing.expectEqual(expected, position),
                .absent => try std.testing.expectEqual(expected, null),
                .far => try std.testing.expect(table.count_passed(@intCast(hash), cursor, 1) > 0),
            }
        }
    }
}

test "a key that is removed and added many times keeps one place" {
    var memory: [32 << 10]u8 align(Heap.block_alignment) = undefined;
    var heap: Heap = .init(&memory);
    var table: Table = .{};
    for (0..100) |i| _ = try table.append(&heap, @intCast(i), .from_small(@intCast(i)), .none);
    for (0..1000) |_| {
        table.remove(find_small(&table, 5, 5).?);
        _ = try table.append(&heap, 5, .from_small(5), .none);
        var used: usize = 0;
        for (table.places[0 .. table.place_mask() + 1]) |place| used += @intFromBool(place.position != 0);
        try std.testing.expectEqual(@as(usize, 100), used);
    }
}

test "a cleared table has only empty places" {
    var memory: [32 << 10]u8 align(Heap.block_alignment) = undefined;
    var heap: Heap = .init(&memory);
    var table: Table = .{};
    try table.reserve(&heap, 256);
    // The first number has a clear that follows the entries, and the second one that empties the whole index.
    for ([_]u32{ 30, 200 }) |len| {
        // The places of the entries touch each other and go past the end of the index.
        for (0..len) |i| _ = try table.append(&heap, @intCast(500 + (i * 7) % 13), .from_small(@intCast(i)), .none);
        table.remove(3);
        table.clear();
        for (table.places[0 .. table.place_mask() + 1]) |place| try std.testing.expectEqual(Place.empty, place);
        try std.testing.expectEqual(@as(?u32, null), table.first_position());
    }
}

test "the oldest entry is the first one that is not removed" {
    var memory: [16 << 10]u8 align(Heap.block_alignment) = undefined;
    var heap: Heap = .init(&memory);
    var table: Table = .{};
    for (0..20) |i| _ = try table.append(&heap, @intCast(i), .from_small(@intCast(i)), .none);
    table.remove(1);
    try std.testing.expectEqual(@as(?u32, 0), table.first_position());
    table.remove(0);
    try std.testing.expectEqual(@as(?u32, 2), table.first_position());
    // A compaction moves the entries to the start.
    for (2..18) |position| table.remove(@intCast(position));
    for (20..33) |i| _ = try table.append(&heap, @intCast(i), .from_small(@intCast(i)), .none);
    try std.testing.expectEqual(@as(i64, 18), table.entries[table.first_position().?].key.small());
}

test "a table that loses as many keys as it gets needs no more room" {
    var memory: [8 << 10]u8 align(Heap.block_alignment) = undefined;
    var heap: Heap = .init(&memory);
    var table: Table = .{};
    for (0..20) |i| _ = try table.append(&heap, @intCast(i), .from_small(@intCast(i)), .none);
    for (20..10_000) |i| {
        table.remove(find_small(&table, @intCast(i - 20), @intCast(i - 20)).?);
        _ = try table.append(&heap, @intCast(i), .from_small(@intCast(i)), .none);
    }
    try std.testing.expectEqual(@as(u32, 20), table.count);
}
