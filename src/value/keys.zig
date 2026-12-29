//! The operations on the keys of a dict or a set: to hash, find and add them.
//!
//! Equal keys have equal hashes, even an integer and a float, such as `1` and `1.0`. The hash has no random
//! seed. The hash of a function is its address, but a file cannot see it: a table keeps the order of insertion.
const std = @import("std");
const comparison = @import("comparison.zig");
const evaluator_module = @import("../run/evaluator.zig");
const integer = @import("integer.zig");
const limits = @import("../limits.zig");
const object = @import("object.zig");
const table_module = @import("table.zig");
const value_module = @import("value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Table = table_module.Table;
const Value = value_module.Value;

/// 2^64 divided by the golden ratio, made odd: a multiplication by it spreads near numbers.
pub const hash_multiplier: u64 = 0x9e3779b97f4a7c15;

inline fn mix(word: u64) u32 {
    const product = @as(u128, word) * hash_multiplier;
    return @truncate(@as(u64, @truncate(product)) ^ @as(u64, @truncate(product >> 64)));
}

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
        .function, .builtin, .bound_method => mix(key.bits()),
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
    var cursor = table.first(hashed);
    while (table.next(hashed, &cursor)) |position| {
        const other = table.entries[position].key;
        if (other == key) return position;
        if (key.is_small() and other.is_small()) continue;
        if (other != .unbound and try comparison.is_equal(evaluator, other, key)) return position;
    }
    return null;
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
    try table.append(&evaluator.heap, hashed, key, value);
}

/// Puts every entry of another table. The other table can be this one, which then does not change.
pub fn put_all(evaluator: *Evaluator, table: *Table, other: *const Table) Error!void {
    try evaluator.spend(other.count);
    for (other.all()) |entry| {
        if (entry.key != .unbound) try put_hashed(evaluator, table, entry.hash, entry.key, entry.value);
    }
}

/// Adds the key when the table does not hold it, and returns whether it was added.
pub fn add(evaluator: *Evaluator, table: *Table, key: Value) Error!bool {
    const hashed = try hash(evaluator, key);
    if (try find(evaluator, table, hashed, key) != null) return false;
    try table.append(&evaluator.heap, hashed, key, .none);
    return true;
}
