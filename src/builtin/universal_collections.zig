//! The global functions that make collections or go through them.
const std = @import("std");
const arguments_module = @import("../run/arguments.zig");
const comparison = @import("../value/comparison.zig");
const evaluator_module = @import("../run/evaluator.zig");
const integer = @import("../value/integer.zig");
const iteration = @import("../value/iteration.zig");
const limits = @import("../limits.zig");
const list_module = @import("../value/list.zig");
const message = @import("../run/message.zig");
const methods = @import("methods.zig");
const methods_dict = @import("methods_dict.zig");
const object = @import("../value/object.zig");
const range_module = @import("../value/range.zig");
const sets = @import("../value/sets.zig");
const sorting = @import("../value/sorting.zig");
const value_module = @import("../value/value.zig");

const Arguments = arguments_module.Arguments;
const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Value = value_module.Value;

/// The iterable at `index` of the positional arguments.
fn iterate(evaluator: *Evaluator, arguments: *const Arguments, index: usize) Error!iteration.Iterator {
    const iterable = try arguments.iterable(evaluator, index);
    return .init(evaluator, iterable, arguments.name());
}

/// Whether some element has this truth.
fn has_element(evaluator: *Evaluator, arguments: *const Arguments, wanted: bool) Error!bool {
    try arguments.expect(evaluator, 1, 1);
    var iterator = try iterate(evaluator, arguments, 0);
    defer iterator.end();
    while (try iterator.next()) |element| {
        if (element.is_truthy() == wanted) return true;
    }
    return false;
}

/// The elements of the iterable in a new list.
fn collect(evaluator: *Evaluator, iterable: Value) Error!*object.List {
    if (iteration.slice_of(iterable)) |items| {
        try evaluator.spend(items.len);
        return (try list_module.create(&evaluator.heap, items)).cast(object.List);
    }
    var iterator: iteration.Iterator = try .init(evaluator, iterable, "list");
    defer iterator.end();
    const elements = try list_module.create_with_capacity(&evaluator.heap, iterator.len());
    while (try iterator.next()) |element| try list_module.append(&evaluator.heap, elements, element);
    return elements;
}

pub const functions = struct {
    pub fn all(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        return .from_bool(!try has_element(evaluator, arguments, false));
    }

    pub fn any(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        return .from_bool(try has_element(evaluator, arguments, true));
    }

    pub fn dict(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        const made = try evaluator.heap.create(object.Dict, 0, .{});
        try methods_dict.update_dict(evaluator, made, arguments);
        return .from_object(made);
    }

    pub fn dir(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        const value = arguments.positional[0];
        const names = try list_module.create_with_capacity(&evaluator.heap, 0);
        if (value.as(object.Structure)) |structure| {
            try list_module.extend(&evaluator.heap, names, structure.names());
        } else for (methods.names_of(value.kind())) |name| {
            try list_module.append(&evaluator.heap, names, .from_object(try evaluator.intern(name)));
        }
        try sorting.sort(evaluator, Value, names.slice(), false);
        return .from_object(names);
    }

    pub fn enumerate(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 2);
        const start = if (arguments.positional.len > 1) try arguments.integer(evaluator, 1) else 0;
        var iterator = try iterate(evaluator, arguments, 0);
        defer iterator.end();
        const pairs = try list_module.create_with_capacity(&evaluator.heap, iterator.len());
        while (try iterator.next()) |element| {
            const number = try integer.from_i64(&evaluator.heap, std.math.add(i64, start, pairs.len) catch return evaluator.fail("{f}: a number has more than 64 bits", .{message.function("enumerate")}));
            const pair = try evaluator.heap.new_tuple_buffer(2);
            pair.slice()[0] = number;
            pair.slice()[1] = element;
            pairs.items[pairs.len] = .from_object(pair);
            pairs.len += 1;
        }
        return .from_object(pairs);
    }

    pub fn len(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        const value = arguments.positional[0];
        const count = iteration.count(value) orelse return evaluator.fail("{f}: value of type {f} has no len", .{ message.function("len"), message.argument(0, value.type_name()) });
        return integer.from_u64(&evaluator.heap, count);
    }

    pub fn list(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 0, 1);
        const iterable = arguments.optional(0) orelse return list_module.create(&evaluator.heap, &.{});
        _ = try arguments.iterable(evaluator, 0);
        return .from_object(try collect(evaluator, iterable));
    }

    pub fn max(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        return find_extreme(evaluator, arguments, .greater);
    }

    pub fn min(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        return find_extreme(evaluator, arguments, .less);
    }

    pub fn range(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 3);
        return .from_object(try evaluator.heap.create(object.Range, 0, try range_module.from_arguments(evaluator, arguments.positional)));
    }

    pub fn reversed(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        const iterable = try arguments.iterable(evaluator, 0);
        const elements = try collect(evaluator, iterable);
        std.mem.reverse(Value, elements.slice());
        return .from_object(elements);
    }

    pub fn set(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 0, 1);
        const made = try sets.create(evaluator, 0);
        const iterable = arguments.optional(0) orelse return .from_object(made);
        _ = try arguments.iterable(evaluator, 0);
        try sets.add_all(evaluator, made, iterable, "set");
        return .from_object(made);
    }

    pub fn sorted(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        const iterable, const key, const reverse = try arguments.bind(evaluator, &.{ "iterable", "key?", "reverse?" });
        if (!iteration.is_iterable(iterable)) return evaluator.fail("{f}: for parameter {f}: got {f}, want {f}", .{ message.function("sorted"), message.numbered_parameter("iterable", 0), message.got(iterable.type_name()), message.want("iterable") });
        if (reverse != .unbound and !reverse.is_bool()) return evaluator.fail("{f}: for parameter {f}: got {f}, want {f}", .{ message.function("sorted"), message.numbered_parameter("reverse", 2), message.got(reverse.type_name()), message.want("bool") });
        const elements = try collect(evaluator, iterable);
        const is_reversed = reverse == .true;
        if (key == .unbound or key == .none) {
            try sorting.sort(evaluator, Value, elements.slice(), is_reversed);
            return .from_object(elements);
        }
        try sort_by_key(evaluator, elements.slice(), key, is_reversed);
        return .from_object(elements);
    }

    pub fn tuple(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 0, 1);
        const iterable = arguments.optional(0) orelse return .from_object(try evaluator.heap.new_tuple(&.{}));
        if (iterable.is_kind(.tuple)) return iterable;
        _ = try arguments.iterable(evaluator, 0);
        if (iteration.slice_of(iterable)) |items| return .from_object(try evaluator.heap.new_tuple(items));
        var iterator: iteration.Iterator = try .init(evaluator, iterable, "tuple");
        defer iterator.end();
        const made = try evaluator.heap.new_tuple_buffer(iterator.len());
        for (made.slice()) |*slot| slot.* = (try iterator.next()).?;
        return .from_object(made);
    }

    pub fn zip(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        if (arguments.names.len > 0) return evaluator.fail("{f} does not accept keyword arguments", .{message.function("zip")});
        const columns = arguments.positional;
        var positions: [limits.parameters_max]u64 = @splat(0);
        if (columns.len > positions.len) return evaluator.fail("{f}: more than {d} arguments", .{ message.function("zip"), positions.len });
        const rows = try count_rows(evaluator, columns);
        try evaluator.spend(rows *| columns.len);
        const made = try list_module.create_with_capacity(&evaluator.heap, rows);
        for (0..rows) |_| {
            const row = try evaluator.heap.new_tuple_buffer(columns.len);
            for (row.slice(), columns, positions[0..columns.len]) |*slot, column, *position| {
                slot.* = (try iteration.next(evaluator, column, position)).?;
            }
            try list_module.append(&evaluator.heap, made, .from_object(row));
        }
        return .from_object(made);
    }
};

/// The length of the shortest iterable.
fn count_rows(evaluator: *Evaluator, columns: []const Value) Error!usize {
    var rows: usize = if (columns.len == 0) 0 else std.math.maxInt(usize);
    for (columns, 0..) |column, index| {
        if (!iteration.is_iterable(column)) return evaluator.fail("{f}: argument #{f} is not iterable: {s}", .{ message.function("zip"), message.argument(index, index), column.type_name() });
        rows = @min(rows, iteration.count(column).?);
    }
    return rows;
}

/// Sorts by the key that the function returns for each element. It calls the function once for each, in order.
fn sort_by_key(evaluator: *Evaluator, elements: []Value, key: Value, is_reversed: bool) Error!void {
    const mark = evaluator.heap.scratch_start;
    defer evaluator.heap.release_scratch(mark);
    const keyed = try evaluator.heap.allocate_scratch(sorting.Keyed, elements.len);
    for (keyed, elements) |*pair, element| pair.* = .{ .key = try evaluator.call(key, &.{element}), .value = element };
    try sorting.sort(evaluator, sorting.Keyed, keyed, is_reversed);
    for (elements, keyed) |*element, pair| element.* = pair.value;
}

/// `max` and `min`, of one iterable or of all the positional arguments.
fn find_extreme(evaluator: *Evaluator, arguments: *const Arguments, comptime operator: comparison.Operator) Error!Value {
    const name = arguments.name();
    if (arguments.positional.len == 0) return evaluator.fail("{f} requires at least one positional argument", .{message.function(name)});
    var options = arguments.*;
    options.positional = &.{};
    const key = (try options.bind(evaluator, &.{"key?"}))[0];
    if (arguments.positional.len > 1) return find_extreme_of(evaluator, name, arguments.positional, key, operator);
    const iterable = arguments.positional[0];
    if (!iteration.is_iterable(iterable)) return evaluator.fail("{f}: {f} value is not iterable", .{ message.function(name), message.argument(0, iterable.type_name()) });
    if (iteration.slice_of(iterable)) |items| {
        iteration.lock(iterable);
        defer iteration.unlock(iterable);
        return find_extreme_of(evaluator, name, items, key, operator);
    }
    return find_extreme_of(evaluator, name, (try collect(evaluator, iterable)).slice(), key, operator);
}

fn find_extreme_of(evaluator: *Evaluator, name: []const u8, items: []const Value, key: Value, comptime operator: comparison.Operator) Error!Value {
    if (items.len == 0) return evaluator.fail("{f}: {f} is an empty sequence", .{ message.function(name), message.argument_phrase(0, "argument") });
    try evaluator.spend(items.len);
    const has_key = key != .unbound and key != .none;
    var extreme = items[0];
    var extreme_key = if (has_key) try evaluator.call(key, &.{extreme}) else extreme;
    for (items[1..]) |item| {
        const item_key = if (has_key) try evaluator.call(key, &.{item}) else item;
        if (!try comparison.compare(evaluator, operator, item_key, extreme_key)) continue;
        extreme = item;
        extreme_key = item_key;
    }
    return extreme;
}
