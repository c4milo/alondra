//! Goes through the elements of a value and counts them, for loops, built-in functions and the host. An
//! iteration locks a list, a dict or a set, so that nothing changes it meanwhile.
const std = @import("std");
const characters = @import("characters.zig");
const evaluator_module = @import("../run/evaluator.zig");
const heap_module = @import("heap.zig");
const integer = @import("integer.zig");
const message = @import("../run/message.zig");
const object = @import("object.zig");
const table_module = @import("table.zig");
const table_scan = @import("table_scan.zig");
const value_module = @import("value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Value = value_module.Value;

/// The removed entries of a table that an iteration passes before it counts them.
const block_entries = 1024;

/// Whether a loop can go through the value.
pub fn is_iterable(value: Value) bool {
    return switch (value.kind()) {
        .list, .tuple, .dict, .set, .range, .string_view => true,
        else => false,
    };
}

/// Refuses changes of the collection until `unlock`.
pub inline fn lock(value: Value) void {
    if (iterators_of(value)) |iterators| iterators.* += 1;
}

pub inline fn unlock(value: Value) void {
    if (iterators_of(value)) |iterators| iterators.* -= 1;
}

inline fn iterators_of(value: Value) ?*u32 {
    if (value.as(object.List)) |list| return &list.iterators;
    if (value.as(object.Dict)) |dict| return &dict.iterators;
    if (value.as(object.Set)) |set| return &set.iterators;
    return null;
}

/// The next element, or null after the last. `position` starts at zero. What it counts depends on the type:
/// elements, entries of a table, or bytes. `loop_next` in `run/dispatch_loops.zig` steps through a list itself.
pub inline fn next(evaluator: *Evaluator, iterable: Value, position: *u64) Error!?Value {
    if (iterable.as(object.List)) |list| return next_of(list.slice(), position);
    return next_other(evaluator, iterable, position);
}

fn next_other(evaluator: *Evaluator, iterable: Value, position: *u64) Error!?Value {
    return switch (iterable.header().kind) {
        .list => next_of(iterable.cast(object.List).slice(), position),
        .tuple => next_of(iterable.cast(object.Tuple).slice(), position),
        .dict => next_key(evaluator, &iterable.cast(object.Dict).table, position),
        .set => next_key(evaluator, &iterable.cast(object.Set).table, position),
        .range => next_of_range(&evaluator.heap, iterable.cast(object.Range), position),
        .string_view => characters.next_of_view(&evaluator.heap, iterable.cast(object.StringView), position),
        else => unreachable,
    };
}

inline fn next_of(items: []const Value, position: *u64) ?Value {
    const index = position.*;
    if (index >= items.len) return null;
    position.* = index + 1;
    return items[index];
}

fn next_key(evaluator: *Evaluator, table: *const table_module.Table, position: *u64) Error!?Value {
    var at = position.*;
    while (at < table.len) {
        const end = @min(at + block_entries, table.len);
        const start = at;
        while (at < end and table.entries[at].key == .unbound) at += 1;
        try table_scan.spend_removed(evaluator, at - start);
        if (at == end) continue;
        position.* = at + 1;
        return table.entries[at].key;
    }
    return null;
}

fn next_of_range(heap: *heap_module.Heap, range: *const object.Range, position: *u64) heap_module.Heap.Error!?Value {
    const index: i64 = @intCast(position.*);
    if (index >= range.len) return null;
    position.* += 1;
    return try integer.from_i64(heap, range.at(index));
}

/// What `len` returns, or null for a type without a length.
pub fn count(value: Value) ?usize {
    return switch (value.kind()) {
        .string => value.cast(object.String).len,
        .bytes => value.cast(object.Bytes).len,
        .list => value.cast(object.List).len,
        .tuple => value.cast(object.Tuple).len,
        .dict => value.cast(object.Dict).table.count,
        .set => value.cast(object.Set).table.count,
        .range => @intCast(value.cast(object.Range).len),
        .string_view => value.cast(object.StringView).len,
        else => null,
    };
}

/// The iteration of Zig code over a value. It locks the collection until `end`.
pub const Iterator = struct {
    evaluator: *Evaluator,
    iterable: Value,
    position: u64 = 0,

    /// `what` starts the message of the failure when the value is not iterable.
    pub fn init(evaluator: *Evaluator, value: Value, what: []const u8) Error!Iterator {
        if (!is_iterable(value)) return evaluator.fail("{f}: got {f}, want {f}", .{ message.function(what), message.got(value.type_name()), message.want("iterable") });
        lock(value);
        return .{ .evaluator = evaluator, .iterable = value };
    }

    pub inline fn next(iterator: *Iterator) Error!?Value {
        try iterator.evaluator.spend(1);
        return iteration_next(iterator.evaluator, iterator.iterable, &iterator.position);
    }

    pub fn end(iterator: *Iterator) void {
        unlock(iterator.iterable);
    }

    /// The number of all the elements, before and after the position.
    pub fn len(iterator: *const Iterator) usize {
        return count(iterator.iterable).?;
    }
};

const iteration_next = next;

/// The elements of a list or a tuple, or null for another value.
pub fn slice_of(value: Value) ?[]const Value {
    if (value.as(object.List)) |list| return list.slice();
    if (value.as(object.Tuple)) |tuple| return tuple.slice();
    return null;
}
