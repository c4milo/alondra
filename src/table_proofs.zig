//! The proofs of the hash table behind a dict and a set (`zig build prove -Dsapo`).
const limits = @import("limits.zig");
const sapo = @import("sapo");
const table_module = @import("value/table.zig");
const value_module = @import("value/value.zig");

const Heap = @import("value/heap.zig").Heap;
const Entry = table_module.Entry;
const Place = table_module.Place;
const Table = table_module.Table;
const Value = value_module.Value;

/// The capacity of the smallest table with an index.
const capacity = 2 * table_module.linear_max;
const Places = [2 * capacity]Place;

/// A table with an index of any content. Each place is empty or leads to an entry. One place or more is empty, because
/// an index has twice as many places as its table has entries.
fn any_indexed_table(entries: *[capacity]Entry, places: *Places) Table {
    const len = sapo.any(u32);
    sapo.assume(len <= capacity);
    for (places) |*place| {
        place.* = sapo.any(Place);
        sapo.assume(place.position <= len);
    }
    const empty = sapo.any(usize);
    sapo.assume(empty < places.len and places[empty].position == 0);
    return .{ .entries = entries, .places = places, .len = len, .count = len, .capacity = capacity };
}

/// A lookup ends, and gives only positions of entries, for any hash and from any place of the index.
pub fn proof_a_lookup_stays_in_the_index() void {
    var entries: [capacity]Entry = undefined;
    var places: Places = undefined;
    const table = any_indexed_table(&entries, &places);
    const hash = sapo.any(u32);
    var cursor: Table.Cursor = .{ .next = sapo.any(u32) };
    sapo.assume(cursor.next < places.len);
    const position = table.next(hash, &cursor) orelse return;
    sapo.assert(position < table.len, "the position is that of an entry");
    sapo.assert(cursor.next < places.len, "the lookup goes on in the index");
}
pub const proof_a_lookup_stays_in_the_index_options: sapo.Options = .{ .unwind = 2 * capacity + 1 };

/// The fast lookup reads only places of the index, and gives only positions of entries.
pub fn proof_a_near_lookup_stays_in_the_index() void {
    var entries: [capacity]Entry = undefined;
    var places: Places = undefined;
    const table = any_indexed_table(&entries, &places);
    switch (table.find_near(sapo.any(u32))) {
        .entry => |position| sapo.assert(position < table.len, "the position is that of an entry"),
        .absent => {},
        .far => sapo.assert(false, "a small index has an empty place near"),
    }
}
pub const proof_a_near_lookup_stays_in_the_index_options: sapo.Options = .{ .unwind = 2 * capacity + 1 };

/// A new entry changes exactly one place of the index, which leads to that entry afterwards. The place was empty, or it
/// led to a removed entry with the same hash.
pub fn proof_a_new_entry_takes_a_free_place() void {
    var entries: [capacity]Entry = undefined;
    for (&entries) |*entry| entry.key = @enumFromInt(sapo.any(u64));
    var places: Places = undefined;
    var table = any_indexed_table(&entries, &places);
    sapo.assume(table.len < capacity);
    const before = places;
    const hash = sapo.any(u32);
    var heap: Heap = undefined;
    _ = table.append(&heap, hash, .from_small(1), .none) catch return sapo.assert(false, "the table has space");
    var changed: usize = 0;
    for (places, before) |place, old| changed += @intFromBool(place != old);
    sapo.assert(changed == 1, "one place changes");
    const index = sapo.any(usize);
    sapo.assume(index < places.len and places[index] != before[index]);
    const old = before[index];
    const was_removed = old.position != 0 and old.hash == hash and entries[old.position - 1].key == .unbound;
    sapo.assert(old.position == 0 or was_removed, "the place was free");
    sapo.assert(places[index] == Place{ .hash = hash, .position = table.len }, "the place leads to the new entry");
}
pub const proof_a_new_entry_takes_a_free_place_options: sapo.Options = .{
    .unwind = 2 * capacity + 1,
    .stubs = &.{sapo.stub_private("value.table.Table.grow", refuse_growth)},
};

/// The table of that proof has space for one more entry, so `grow` must not run.
fn refuse_growth(table: *Table, heap: *Heap) Heap.Error!usize {
    _ = .{ table, heap };
    return error.HeapFull;
}

/// For each capacity that has an index, up to the limit, a lookup starts at a place of the index.
pub fn proof_a_lookup_starts_in_the_index_of_each_capacity() void {
    const bits = sapo.any(u5);
    const table: Table = .{ .capacity = @as(u32, 1) << bits };
    sapo.assume(table.capacity > table_module.linear_max and table.capacity <= limits.elements_max);
    const place = table.first(sapo.any(u32)).next;
    sapo.assert(place < 2 * @as(u64, table.capacity), "a lookup starts in the index");
}

/// The capacity of the smallest table, which has no index.
const small_capacity = table_module.capacity_first;

fn any_entries(entries: *[small_capacity]Entry) Table {
    const len = sapo.any(u32);
    sapo.assume(len <= small_capacity);
    var count: u32 = 0;
    for (entries, 0..) |*entry, i| {
        entry.* = .{ .key = @enumFromInt(sapo.any(u64)), .value = @enumFromInt(sapo.any(u64)), .hash = sapo.any(u32) };
        if (i < len and entry.key != .unbound) count += 1;
    }
    return .{ .entries = entries, .len = len, .count = count, .capacity = small_capacity };
}

/// A lookup in a table without an index gives only entries that have the hash.
pub fn proof_a_small_lookup_stays_in_the_entries() void {
    var entries: [small_capacity]Entry = undefined;
    const table = any_entries(&entries);
    const hash = sapo.any(u32);
    var cursor: Table.Cursor = .{ .next = sapo.any(u32) };
    sapo.assume(cursor.next <= table.len);
    const start = cursor.next;
    const position = table.next(hash, &cursor) orelse return;
    sapo.assert(position >= start and position < table.len, "the position is that of an entry");
    sapo.assert(entries[position].hash == hash, "the entry has the hash");
    sapo.assert(cursor.next == position + 1, "the lookup goes on after it");
}
pub const proof_a_small_lookup_stays_in_the_entries_options: sapo.Options = .{ .unwind = small_capacity + 1 };

/// A table without an index takes a new entry in its own array when it has space or enough removed entries. The old
/// entries keep their order, and none is lost.
pub fn proof_an_append_keeps_each_entry() void {
    var entries: [small_capacity]Entry = undefined;
    var table = any_entries(&entries);
    sapo.assume(table.len < small_capacity or table.count < small_capacity / 2);
    const before = entries;
    const old_len = table.len;
    const old_count = table.count;
    var heap: Heap = undefined;
    const key: Value = .from_small(sapo.any(i63));
    _ = table.append(&heap, sapo.any(u32), key, .none) catch return sapo.assert(false, "the table has space");
    sapo.assert(table.len <= small_capacity and table.count == old_count + 1, "the table has one entry more");
    sapo.assert(entries[table.len - 1].key == key, "the last entry is the new one");
    const old = sapo.any(usize);
    sapo.assume(old < old_len and before[old].key != .unbound);
    var place: usize = old;
    if (old_len == small_capacity) {
        place = 0;
        for (before[0..old]) |entry| place += @intFromBool(entry.key != .unbound);
    }
    sapo.assert(place < table.len - 1 and entries[place].key == before[old].key, "each old key is in its place");
    const is_same = entries[place].value == before[old].value and entries[place].hash == before[old].hash;
    sapo.assert(is_same, "each old key has its value and its hash");
}
pub const proof_an_append_keeps_each_entry_options: sapo.Options = .{ .unwind = small_capacity + 1 };
