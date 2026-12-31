//! The operations on the keys of a dict or a set: to hash, find and add them.
//!
//! Equal keys have equal hashes, even an integer and a float, such as `1` and `1.0`. The hash has no random
//! seed, so a file can choose keys that all start at one place of a table. A lookup or an insertion that passes many
//! places therefore counts steps. These must not differ between two runs, so no hash comes from an address. The one
//! exception is a `Native`, which is only a pointer of the host.
const std = @import("std");
const comparison = @import("comparison.zig");
const evaluator_module = @import("../run/evaluator.zig");
const integer = @import("integer.zig");
const limits = @import("../limits.zig");
const object = @import("object.zig");
const table_module = @import("table.zig");
const table_scan = @import("table_scan.zig");
const value_module = @import("value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Table = table_module.Table;
const Value = value_module.Value;

/// 2^64 divided by the golden ratio, made odd: a multiplication by it spreads near numbers.
pub const hash_multiplier: u64 = 0x9e3779b97f4a7c15;

inline fn mix(word: u64) u32 {
    const product = @as(u128, word) * hash_multiplier;
    const folded = @as(u64, @truncate(product)) ^ @as(u64, @truncate(product >> 64));
    // After one multiplication, the integers from 0 to 500,000 leave runs of 700 full places in a table.
    return @truncate((folded *% hash_multiplier) >> 32);
}

/// The places of a table that count as one step. They have the 64 bytes of text that count as one.
const step_places = 8;

pub fn hash_text(text: []const u8) u32 {
    const hashed: u32 = @truncate(std.hash.Wyhash.hash(0, text));
    // Zero says that a string has no hash yet.
    return if (hashed == 0) 1 else hashed;
}

pub inline fn hash_string(string: *object.String) u32 {
    // Two threads that share a frozen string can both compute this. They write the same word.
    const known = @atomicLoad(u32, &string.hash, .monotonic);
    if (known != 0) return known;
    return hash_string_first(string);
}

fn hash_string_first(string: *object.String) u32 {
    const hashed = hash_text(string.text());
    @atomicStore(u32, &string.hash, hashed, .monotonic);
    return hashed;
}

/// The hash of a key, or a failure when its type cannot be a key.
pub inline fn hash(evaluator: *Evaluator, key: Value) Error!u32 {
    if (key.as(object.String)) |string| return hash_string(string);
    if (key.is_small()) return mix(key.bits());
    return hash_other(evaluator, key, 0);
}

fn hash_other(evaluator: *Evaluator, key: Value, depth: usize) Error!u32 {
    if (!key.is_object()) return mix(key.bits());
    return switch (key.header().kind) {
        .string => hash_string(key.cast(object.String)),
        .bytes => hash_bytes(evaluator, key.cast(object.Bytes).text()),
        .integer => mix(@bitCast(integer.to_f64_nearest(key))),
        .float => hash_float(key.cast(object.Float).number),
        .tuple => hash_tuple(evaluator, key.cast(object.Tuple), depth),
        // The same file puts the same object at the same distance from the start of the heap.
        .function, .bound_method => mix(key.bits() -% @intFromPtr(evaluator.heap.memory.ptr)),
        // The program can hold this object outside the heap.
        .builtin => hash_text(key.cast(object.Builtin).name()),
        .native => mix(@intFromPtr(key.cast(object.Native).pointer)),
        .handle => mix(key.cast(object.Handle).index),
        .range => hash_range(key.cast(object.Range)),
        .structure => hash_structure(evaluator, key.cast(object.Structure), depth),
        else => evaluator.fail("unhashable type: {s}", .{key.type_name()}),
    };
}

/// A bytes value does not keep its hash, so one that a tuple holds many times is hashed each time.
fn hash_bytes(evaluator: *Evaluator, bytes: []const u8) Error!u32 {
    try evaluator.spend_bytes(bytes.len);
    return hash_text(bytes) +% 1;
}

/// Two ranges with the same elements are equal, so the hash reads only what decides the elements.
fn hash_range(range: *const object.Range) u32 {
    var state = mix(@bitCast(range.len));
    if (range.len > 0) state = mix(state ^ @as(u64, @bitCast(range.start)));
    if (range.len > 1) state = mix(state ^ @as(u64, @bitCast(range.step)));
    return state;
}

fn hash_float(number: f64) u32 {
    // A float that equals an integer of 63 bits has the hash of that integer.
    if (integer.small_from_f64(number)) |small| return mix(small.bits());
    // Every NaN equals every other one.
    if (std.math.isNan(number)) return mix(@bitCast(std.math.nan(f64)));
    return mix(@bitCast(number));
}

fn hash_items(evaluator: *Evaluator, items: []const Value, seed: u32, depth: usize) Error!u32 {
    if (depth == limits.value_depth_max) return evaluator.fail("the key exceeded maximum recursion depth", .{});
    try evaluator.spend(items.len);
    var state: u64 = seed;
    for (items) |item| {
        const one = if (item.is_small()) mix(item.bits()) else try hash_other(evaluator, item, depth + 1);
        state = (state ^ one) *% hash_multiplier;
        state ^= state >> 32;
    }
    return @truncate(state);
}

fn hash_tuple(evaluator: *Evaluator, tuple: *object.Tuple, depth: usize) Error!u32 {
    return hash_items(evaluator, tuple.slice(), tuple.len, depth);
}

fn hash_structure(evaluator: *Evaluator, structure: *object.Structure, depth: usize) Error!u32 {
    const names = try hash_items(evaluator, structure.names(), structure.len, depth);
    return hash_items(evaluator, structure.values(), names, depth);
}

/// The position of `key` in the table, or null.
pub inline fn find(evaluator: *Evaluator, table: *const Table, hashed: u32, key: Value) Error!?u32 {
    switch (table.find_near(hashed)) {
        .absent => return null,
        .entry => |position| {
            const other = table.entries[position].key;
            if (other == key) return position;
            const can_equal = other != .unbound and !(key.is_small() and other.is_small());
            if (can_equal and try comparison.is_equal(evaluator, other, key)) return position;
        },
        .far => {},
    }
    return find_far(evaluator, table, hashed, key);
}

/// As `find`, for a lookup that passes many places or several keys with the same hash. It counts them as steps.
fn find_far(evaluator: *Evaluator, table: *const Table, hashed: u32, key: Value) Error!?u32 {
    @branchHint(.cold);
    var cursor = table.first(hashed);
    var compared: usize = 0;
    const found = while (table.next(hashed, &cursor)) |position| {
        const other = table.entries[position].key;
        if (other == key) break position;
        if (key.is_small() and other.is_small()) continue;
        compared += table_module.comparison_places;
        if (other != .unbound and try comparison.is_equal(evaluator, other, key)) break position;
    } else null;
    try spend_places(evaluator, table.count_passed(hashed, cursor, compared));
    return found;
}

/// The position of the string with this text, or null. A key that is not a string never equals it.
pub fn find_text(evaluator: *Evaluator, table: *const Table, hashed: u32, text: []const u8) Error!?u32 {
    const found = table.find_text_counted(hashed, text);
    try spend_places(evaluator, found.places);
    return found.position;
}

/// Counts the places that an operation passed after the uncounted ones.
inline fn spend_places(evaluator: *Evaluator, places: usize) Error!void {
    if (places >= step_places) try evaluator.spend(places / step_places);
}

/// As `spend_places`, for a function that cannot fail for the steps. A run without steps fails at its next one.
pub fn deduct_places(evaluator: *Evaluator, places: usize) void {
    evaluator.steps_left -|= places / step_places;
}

/// Adds a key that the table does not hold.
pub inline fn append(evaluator: *Evaluator, table: *Table, hashed: u32, key: Value, value: Value) Error!void {
    try spend_places(evaluator, try table.append(&evaluator.heap, hashed, key, value));
}

/// Adds a new string, whose hash is `hashed`, and returns it.
pub fn append_string(evaluator: *Evaluator, table: *Table, hashed: u32, string: *object.String) Error!*object.String {
    string.hash = hashed;
    try append(evaluator, table, hashed, .from_object(string), .none);
    return string;
}

/// The value of `key`, or null.
pub inline fn get(evaluator: *Evaluator, table: *const Table, key: Value) Error!?Value {
    const position = try find(evaluator, table, try hash(evaluator, key), key) orelse return null;
    return table.entries[position].value;
}

/// Adds the key or changes its value. The caller has checked that the table may change.
pub inline fn put(evaluator: *Evaluator, table: *Table, key: Value, value: Value) Error!void {
    return put_hashed(evaluator, table, try hash(evaluator, key), key, value);
}

/// As `put`, for a key whose hash the caller has.
pub fn put_hashed(evaluator: *Evaluator, table: *Table, hashed: u32, key: Value, value: Value) Error!void {
    if (try find(evaluator, table, hashed, key)) |position| {
        table.entries[position].value = value;
        return;
    }
    try append(evaluator, table, hashed, key, value);
}

/// Puts every entry of another table. The other table can be this one, which then does not change.
pub fn put_all(evaluator: *Evaluator, table: *Table, other: *const Table) Error!void {
    try table_scan.spend_entries(evaluator, other);
    for (other.all()) |entry| {
        if (entry.key != .unbound) try put_hashed(evaluator, table, entry.hash, entry.key, entry.value);
    }
}

/// Adds the key when the table does not hold it, and returns whether it was added.
pub fn add(evaluator: *Evaluator, table: *Table, key: Value) Error!bool {
    const hashed = try hash(evaluator, key);
    if (try find(evaluator, table, hashed, key) != null) return false;
    try append(evaluator, table, hashed, key, .none);
    return true;
}

test "the hash of a function does not depend on its address" {
    var hashes: [2][2]u32 = undefined;
    var evaluators: [2]Evaluator = undefined;
    for (&evaluators, &hashes) |*evaluator, *pair| {
        try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20 });
        const module = try evaluator.evaluate("test.star", "def f(): pass\ng = [].append\n");
        pair.* = .{ try hash(evaluator, module.get("f").?), try hash(evaluator, module.get("g").?) };
    }
    defer for (&evaluators) |*evaluator| evaluator.deinit(std.testing.allocator);
    try std.testing.expect(evaluators[0].heap.memory.ptr != evaluators[1].heap.memory.ptr);
    try std.testing.expectEqual(hashes[0], hashes[1]);
    const builtin: object.Builtin = .init("len", undefined);
    try std.testing.expectEqual(hash_text("len"), try hash(&evaluators[0], .from_object(&builtin)));
}
