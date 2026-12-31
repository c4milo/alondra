//! The methods of a dict.
const arguments_module = @import("../run/arguments.zig");
const evaluator_module = @import("../run/evaluator.zig");
const iteration = @import("../value/iteration.zig");
const keys_module = @import("../value/keys.zig");
const list_module = @import("../value/list.zig");
const message = @import("../run/message.zig");
const object = @import("../value/object.zig");
const subscript = @import("../run/subscript.zig");
const table_scan = @import("../value/table_scan.zig");
const value_module = @import("../value/value.zig");

const Arguments = arguments_module.Arguments;
const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Value = value_module.Value;

inline fn receiver(arguments: *const Arguments) *object.Dict {
    return arguments.receiver.cast(object.Dict);
}

pub const methods = struct {
    pub fn clear(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 0, 0);
        try subscript.check_mutable(evaluator, receiver(arguments), "clear");
        receiver(arguments).table.clear();
        return .none;
    }

    pub fn get(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 2);
        const found = try keys_module.get(evaluator, &receiver(arguments).table, arguments.positional[0]);
        return found orelse arguments.optional(1) orelse .none;
    }

    pub fn items(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        return list_entries(evaluator, arguments, .pair);
    }

    pub fn keys(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        return list_entries(evaluator, arguments, .key);
    }

    pub fn pop(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 2);
        const table = &receiver(arguments).table;
        try subscript.check_mutable(evaluator, receiver(arguments), "delete from");
        const key = arguments.positional[0];
        if (try keys_module.find(evaluator, table, try keys_module.hash(evaluator, key), key)) |position| {
            const value = table.entries[position].value;
            table.remove(position);
            return value;
        }
        return arguments.optional(1) orelse evaluator.fail("{f}: {f}", .{ message.function("pop"), message.argument_phrase(0, "missing key") });
    }

    /// Takes the first entry.
    pub fn popitem(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 0, 0);
        const table = &receiver(arguments).table;
        try subscript.check_mutable(evaluator, receiver(arguments), "delete from");
        const position = table.first_position() orelse return evaluator.fail("{f}: empty dict", .{message.function("popitem")});
        const entry = table.entries[position];
        const pair = try evaluator.heap.new_tuple(&.{ entry.key, entry.value });
        table.remove(position);
        return .from_object(pair);
    }

    pub fn setdefault(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 2);
        const table = &receiver(arguments).table;
        const key = arguments.positional[0];
        const hash = try keys_module.hash(evaluator, key);
        if (try keys_module.find(evaluator, table, hash, key)) |position| return table.entries[position].value;
        try subscript.check_mutable(evaluator, receiver(arguments), "insert into");
        const value = arguments.optional(1) orelse .none;
        try keys_module.append(evaluator, table, hash, key, value);
        return value;
    }

    pub fn update(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try update_dict(evaluator, receiver(arguments), arguments);
        return .none;
    }

    pub fn values(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        return list_entries(evaluator, arguments, .value);
    }
};

fn list_entries(evaluator: *Evaluator, arguments: *const Arguments, comptime part: enum { key, value, pair }) Error!Value {
    try arguments.expect(evaluator, 0, 0);
    const heap = &evaluator.heap;
    const table = &receiver(arguments).table;
    try table_scan.spend_entries(evaluator, table);
    const list = try list_module.create_with_capacity(heap, table.count);
    for (table.all()) |entry| {
        if (entry.key == .unbound) continue;
        try list_module.append(heap, list, switch (part) {
            .key => entry.key,
            .value => entry.value,
            .pair => .from_object(try heap.new_tuple(&.{ entry.key, entry.value })),
        });
    }
    return .from_object(list);
}

/// Adds what `dict(…)` and `update(…)` take: a dict or an iterable of pairs, and named arguments.
pub fn update_dict(evaluator: *Evaluator, dict: *object.Dict, arguments: *const Arguments) Error!void {
    const name = arguments.name();
    if (arguments.positional.len > 1) return evaluator.fail("{f}: got {d} arguments, want at most 1", .{ message.function(name), arguments.positional.len });
    try subscript.check_mutable(evaluator, dict, "insert into");
    if (arguments.optional(0)) |source| try add_source(evaluator, dict, source, name);
    for (arguments.names, arguments.named) |key, value| try keys_module.put(evaluator, &dict.table, key, value);
}

fn add_source(evaluator: *Evaluator, dict: *object.Dict, source: Value, name: []const u8) Error!void {
    if (source.as(object.Dict)) |other| return keys_module.put_all(evaluator, &dict.table, &other.table);
    var iterator: iteration.Iterator = try .init(evaluator, source, name);
    defer iterator.end();
    var index: usize = 0;
    while (try iterator.next()) |pair| : (index += 1) {
        if (!iteration.is_iterable(pair)) {
            return evaluator.fail("{f}: dictionary update sequence element #{d} is not iterable ({s})", .{ message.function(name), index, pair.type_name() });
        }
        const count = iteration.count(pair).?;
        if (count != 2) return evaluator.fail("{f}: dictionary update sequence element #{d} has length {d}, want 2", .{ message.function(name), index, count });
        var position: u64 = 0;
        const key = (try iteration.next(evaluator, pair, &position)).?;
        const value = (try iteration.next(evaluator, pair, &position)).?;
        try keys_module.put(evaluator, &dict.table, key, value);
    }
}
