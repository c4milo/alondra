//! A stable merge sort of values. A comparison can fail, which ends the sort.
const std = @import("std");
const comparison = @import("comparison.zig");
const evaluator_module = @import("../run/evaluator.zig");
const value_module = @import("value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Value = value_module.Value;

/// A value with the key that decides its place.
pub const Keyed = struct { key: Value, value: Value };

/// Runs of this length are sorted by insertion.
const run_len = 12;

/// Sorts `Value`s by themselves, or `Keyed`s by their keys. Equal ones keep their order, also when the
/// greatest comes first.
pub fn sort(evaluator: *Evaluator, comptime Item: type, items: []Item, is_reversed: bool) Error!void {
    const sorter: Sorter(Item) = .{ .evaluator = evaluator, .is_reversed = is_reversed };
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
        try sorter.merge_all(source, target, len);
        std.mem.swap([]Item, &source, &target);
    }
    if (source.ptr != items.ptr) @memcpy(items, source);
}

fn Sorter(comptime Item: type) type {
    return struct {
        evaluator: *Evaluator,
        is_reversed: bool,

        const Self = @This();

        inline fn key_of(item: Item) Value {
            return if (Item == Value) item else item.key;
        }

        /// Whether `right` must come before `left`, which stands before it now.
        inline fn is_out_of_order(sorter: Self, left: Item, right: Item) Error!bool {
            return comparison.compare(sorter.evaluator, if (sorter.is_reversed) .greater else .less, key_of(right), key_of(left));
        }

        fn insert_all(sorter: Self, items: []Item) Error!void {
            for (1..@max(items.len, 1)) |i| {
                const item = items[i];
                var at = i;
                while (at > 0) : (at -= 1) {
                    if (!try sorter.is_out_of_order(items[at - 1], item)) break;
                    items[at] = items[at - 1];
                }
                items[at] = item;
            }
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
                if (takes_right) r += 1 else l += 1;
            }
            @memcpy(target[l + r ..][0 .. left.len - l], left[l..]);
            @memcpy(target[left.len + r ..][0 .. right.len - r], right[r..]);
        }
    };
}
