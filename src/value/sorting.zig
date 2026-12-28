//! A stable merge sort of values. A comparison can fail, which ends the sort.
const std = @import("std");
const comparison = @import("comparison.zig");
const evaluator_module = @import("../run/evaluator.zig");
const object = @import("object.zig");
const value_module = @import("value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Value = value_module.Value;

/// A value with the key that decides its place.
pub const Keyed = struct { key: Value, value: Value };

/// Runs of this length are sorted by insertion.
const run_len = 12;

/// Sorts `Value`s by themselves, or `Keyed`s by their keys. Equal ones keep their order, even when
/// `is_reversed` puts the greatest first.
pub fn sort(evaluator: *Evaluator, comptime Item: type, items: []Item, is_reversed: bool) Error!void {
    // Most sequences hold only small integers or only strings. Their comparisons are faster and cannot fail.
    switch (find_order(Item, items)) {
        inline else => |order| return sort_by(evaluator, Item, order, items, is_reversed),
    }
}

/// How the keys of one sequence compare: integers of 63 bits, strings, or all others.
const Order = enum { small, text, any };

fn find_order(comptime Item: type, items: []const Item) Order {
    if (items.len == 0) return .any;
    const first = key_of(Item, items[0]);
    const order: Order = if (first.is_small()) .small else if (first.is_kind(.string)) .text else return .any;
    for (items) |item| {
        const key = key_of(Item, item);
        if (!(if (order == .small) key.is_small() else key.is_kind(.string))) return .any;
    }
    return order;
}

inline fn key_of(comptime Item: type, item: Item) Value {
    return if (Item == Value) item else item.key;
}

fn sort_by(evaluator: *Evaluator, comptime Item: type, comptime order: Order, items: []Item, is_reversed: bool) Error!void {
    const sorter: Sorter(Item, order) = .{ .evaluator = evaluator, .is_reversed = is_reversed };
    try evaluator.spend(items.len);
    var start: usize = 0;
    while (start < items.len) : (start += run_len) {
        try sorter.insert_all(items[start..@min(start + run_len, items.len)]);
    }
    if (items.len <= run_len) return;
    const mark = evaluator.heap.scratch_start;
    defer evaluator.heap.release_scratch(mark);
    const other = try evaluator.heap.allocate_scratch(Item, items.len);
    var source = items;
    var target = other;
    var len: usize = run_len;
    while (len < items.len) : (len *= 2) {
        try evaluator.spend(items.len);
        try sorter.merge_all(source, target, len);
        std.mem.swap([]Item, &source, &target);
    }
    if (source.ptr != items.ptr) @memcpy(items, source);
}

inline fn is_less(evaluator: *Evaluator, comptime order: Order, left: Value, right: Value) Error!bool {
    return switch (order) {
        .small => left.small() < right.small(),
        .text => try comparison.order_text(evaluator, left.cast(object.String).text(), right.cast(object.String).text()) == .lt,
        .any => comparison.compare(evaluator, .less, left, right),
    };
}

fn Sorter(comptime Item: type, comptime order: Order) type {
    return struct {
        evaluator: *Evaluator,
        is_reversed: bool,

        const Self = @This();

        /// Whether `right` must come before `left`, which stands before it now.
        inline fn is_out_of_order(sorter: Self, left: Item, right: Item) Error!bool {
            const keys = [2]Value{ key_of(Item, right), key_of(Item, left) };
            return is_less(sorter.evaluator, order, keys[@intFromBool(sorter.is_reversed)], keys[@intFromBool(!sorter.is_reversed)]);
        }

        fn insert_all(sorter: Self, items: []Item) Error!void {
            for (1..@max(items.len, 1)) |i| try sorter.insert_last(items[0 .. i + 1]);
        }

        /// Moves the last item to its place among the others, which are sorted.
        fn insert_last(sorter: Self, items: []Item) Error!void {
            var at = items.len - 1;
            const item = items[at];
            while (at > 0 and try sorter.is_out_of_order(items[at - 1], item)) : (at -= 1) items[at] = items[at - 1];
            items[at] = item;
        }

        /// Merges each pair of sorted runs of `len` items.
        fn merge_all(sorter: Self, source: []const Item, target: []Item, len: usize) Error!void {
            var start: usize = 0;
            while (start < source.len) : (start += 2 * len) {
                const middle = @min(start + len, source.len);
                const end = @min(start + 2 * len, source.len);
                try sorter.merge(source[start..middle], source[middle..end], target[start..end]);
            }
        }

        fn merge(sorter: Self, left: []const Item, right: []const Item, target: []Item) Error!void {
            var l: usize = 0;
            var r: usize = 0;
            while (l < left.len and r < right.len) {
                const takes_right = try sorter.is_out_of_order(left[l], right[r]);
                target[l + r] = if (takes_right) right[r] else left[l];
                // An add of one or zero avoids a branch that the CPU could not predict.
                r += @intFromBool(takes_right);
                l += @intFromBool(!takes_right);
            }
            @memcpy(target[l + r ..][0 .. left.len - l], left[l..]);
            @memcpy(target[left.len + r ..][0 .. right.len - r], right[r..]);
        }
    };
}
