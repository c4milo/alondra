//! The methods of a dict.
const arguments_module = @import("../run/arguments.zig");
const evaluator_module = @import("../run/evaluator.zig");
const iteration = @import("../run/iteration.zig");
const keys_module = @import("../value/keys.zig");
const list_module = @import("../value/list.zig");
const object = @import("../value/object.zig");
const subscript = @import("../run/subscript.zig");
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
        try arguments.expect(evaluator, 0, 0);
        const table = &receiver(arguments).table;
        const list = try list_module.create_with_capacity(&evaluator.heap, table.count);
        for (table.all()) |entry| {
            if (entry.key == .unbound) continue;
            const pair = try evaluator.heap.new_tuple_buffer(2);
            pair.slice()[0] = entry.key;
            pair.slice()[1] = entry.value;
            try list_module.append(&evaluator.heap, list, .from_object(pair));
        }
        return .from_object(list);
    }

    pub fn keys(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 0, 0);
        const table = &receiver(arguments).table;
        const list = try list_module.create_with_capacity(&evaluator.heap, table.count);
        for (table.all()) |entry| {
            if (entry.key != .unbound) try list_module.append(&evaluator.heap, list, entry.key);
        }
        return .from_object(list);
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
        return arguments.optional(1) orelse evaluator.fail("pop: missing key", .{});
    }

    /// Takes the first entry.
    pub fn popitem(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 0, 0);
        const table = &receiver(arguments).table;
        try subscript.check_mutable(evaluator, receiver(arguments), "delete from");
        const position = table.first_position() orelse return evaluator.fail("popitem: empty dict", .{});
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
        try table.append(&evaluator.heap, hash, key, value);
        return value;
    }

    pub fn update(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try update_dict(evaluator, receiver(arguments), arguments);
        return .none;
    }

    pub fn values(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 0, 0);
        const table = &receiver(arguments).table;
        const list = try list_module.create_with_capacity(&evaluator.heap, table.count);
        for (table.all()) |entry| {
            if (entry.key != .unbound) try list_module.append(&evaluator.heap, list, entry.value);
        }
        return .from_object(list);
    }
};

/// Adds what `dict(…)` and `update(…)` take: a dict or an iterable of pairs, and named arguments.
pub fn update_dict(evaluator: *Evaluator, dict: *object.Dict, arguments: *const Arguments) Error!void {
    const name = arguments.name();
    if (arguments.positional.len > 1) return evaluator.fail("{s}: got {d} arguments, want at most 1", .{ name, arguments.positional.len });
    try subscript.check_mutable(evaluator, dict, "insert into");
    if (arguments.optional(0)) |source| try add_source(evaluator, dict, source, name);
    for (arguments.names, arguments.named) |key, value| try keys_module.put(evaluator, &dict.table, key, value);
}

fn add_source(evaluator: *Evaluator, dict: *object.Dict, source: Value, name: []const u8) Error!void {
    if (source.as(object.Dict)) |other| {
        for (other.table.all()) |entry| {
            if (entry.key != .unbound) try keys_module.put_hashed(evaluator, &dict.table, entry.hash, entry.key, entry.value);
        }
        return;
    }
    var iterator: iteration.Iterator = try .init(evaluator, source, name);
    defer iterator.end();
    var index: usize = 0;
    while (try iterator.next()) |pair| : (index += 1) {
        if (!iteration.is_iterable(pair)) {
            return evaluator.fail("{s}: dictionary update sequence element #{d} is not iterable ({s})", .{ name, index, pair.type_name() });
        }
        const count = iteration.count(pair).?;
        if (count != 2) return evaluator.fail("{s}: dictionary update sequence element #{d} has length {d}, want 2", .{ name, index, count });
        var position: u64 = 0;
        const key = (try iteration.next(&evaluator.heap, pair, &position)).?;
        const value = (try iteration.next(&evaluator.heap, pair, &position)).?;
        try keys_module.put(evaluator, &dict.table, key, value);
    }
}
