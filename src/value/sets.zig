//! The operations on sets. In a result, the elements of the left set come first, and the elements of each set
//! keep their order.
const evaluator_module = @import("../run/evaluator.zig");
const iteration = @import("iteration.zig");
const keys = @import("keys.zig");
const object = @import("object.zig");
const table_scan = @import("table_scan.zig");
const value_module = @import("value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Set = object.Set;
const Value = value_module.Value;

pub fn create(evaluator: *Evaluator, capacity: usize) Error!*Set {
    const set = try evaluator.heap.create(Set, 0, .{});
    if (capacity > 0) try set.table.reserve(&evaluator.heap, capacity);
    return set;
}

/// The value as a set: itself, or a new one with its elements.
pub fn from_iterable(evaluator: *Evaluator, iterable: Value, what: []const u8) Error!*Set {
    if (iterable.as(Set)) |set| return set;
    const set = try create(evaluator, 0);
    try add_all(evaluator, set, iterable, what);
    return set;
}

pub fn add_all(evaluator: *Evaluator, set: *Set, iterable: Value, what: []const u8) Error!void {
    var iterator: iteration.Iterator = try .init(evaluator, iterable, what);
    defer iterator.end();
    while (try iterator.next()) |element| _ = try keys.add(evaluator, &set.table, element);
}

pub fn copy(evaluator: *Evaluator, set: *const Set, capacity: usize) Error!*Set {
    try table_scan.spend_entries(evaluator, &set.table);
    const result = try create(evaluator, set.table.count + capacity);
    for (set.table.all()) |*entry| {
        if (entry.key != .unbound) try keys.append(evaluator, &result.table, entry.hash, entry.key, .none);
    }
    return result;
}

pub fn unite(evaluator: *Evaluator, left: *const Set, right: *const Set) Error!*Set {
    const result = try copy(evaluator, left, right.table.count);
    try keys.put_all(evaluator, &result.table, &right.table);
    return result;
}

pub fn intersect(evaluator: *Evaluator, left: *const Set, right: *const Set) Error!*Set {
    return select(evaluator, left, right, true);
}

pub fn subtract(evaluator: *Evaluator, left: *const Set, right: *const Set) Error!*Set {
    return select(evaluator, left, right, false);
}

/// The elements that only one of the two has.
pub fn exclude(evaluator: *Evaluator, left: *const Set, right: *const Set) Error!*Set {
    const result = try select(evaluator, left, right, false);
    try add_selected(evaluator, result, right, left, false);
    return result;
}

fn select(evaluator: *Evaluator, left: *const Set, right: *const Set, is_wanted_in_right: bool) Error!*Set {
    const result = try create(evaluator, 0);
    try add_selected(evaluator, result, left, right, is_wanted_in_right);
    return result;
}

fn add_selected(evaluator: *Evaluator, result: *Set, source: *const Set, other: *const Set, is_wanted_in_other: bool) Error!void {
    try table_scan.spend_entries(evaluator, &source.table);
    for (source.table.all()) |*entry| {
        if (entry.key == .unbound) continue;
        const is_found = try keys.find(evaluator, &other.table, entry.hash, entry.key) != null;
        if (is_found == is_wanted_in_other) try keys.append(evaluator, &result.table, entry.hash, entry.key, .none);
    }
}

/// Whether every element of `left` is in `right`.
pub fn is_subset(evaluator: *Evaluator, left: *const Set, right: *const Set) Error!bool {
    if (left.table.count > right.table.count) return false;
    try table_scan.spend_entries(evaluator, &left.table);
    for (left.table.all()) |*entry| {
        if (entry.key == .unbound) continue;
        if (try keys.find(evaluator, &right.table, entry.hash, entry.key) == null) return false;
    }
    return true;
}
