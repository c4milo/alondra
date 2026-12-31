//! The methods of a set.
const arguments_module = @import("../run/arguments.zig");
const evaluator_module = @import("../run/evaluator.zig");
const iteration = @import("../value/iteration.zig");
const keys = @import("../value/keys.zig");
const message = @import("../run/message.zig");
const object = @import("../value/object.zig");
const sets = @import("../value/sets.zig");
const subscript = @import("../run/subscript.zig");
const value_module = @import("../value/value.zig");

const Arguments = arguments_module.Arguments;
const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Set = object.Set;
const Value = value_module.Value;

inline fn receiver(arguments: *const Arguments) *Set {
    return arguments.receiver.cast(Set);
}

/// The one argument as a set.
fn other_set(evaluator: *Evaluator, arguments: *const Arguments) Error!*Set {
    try arguments.expect(evaluator, 1, 1);
    const iterable = try arguments.iterable(evaluator, 0);
    return sets.from_iterable(evaluator, iterable, arguments.name());
}

/// Removes the element, and returns whether it was there.
fn take(evaluator: *Evaluator, arguments: *const Arguments) Error!bool {
    try arguments.expect(evaluator, 1, 1);
    const set = receiver(arguments);
    try subscript.check_mutable(evaluator, set, "delete from");
    const element = arguments.positional[0];
    const position = try keys.find(evaluator, &set.table, try keys.hash(evaluator, element), element) orelse return false;
    set.table.remove(position);
    return true;
}

pub const methods = struct {
    pub fn add(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        try subscript.check_mutable(evaluator, receiver(arguments), "insert into");
        _ = try keys.add(evaluator, &receiver(arguments).table, arguments.positional[0]);
        return .none;
    }

    pub fn clear(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 0, 0);
        const set = receiver(arguments);
        if (set.table.count == 0) return .none;
        try subscript.check_mutable(evaluator, set, "clear");
        set.table.clear();
        return .none;
    }

    pub fn difference(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        const other = try other_set(evaluator, arguments);
        return .from_object(try sets.subtract(evaluator, receiver(arguments), other));
    }

    pub fn discard(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        _ = try take(evaluator, arguments);
        return .none;
    }

    pub fn intersection(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        const other = try other_set(evaluator, arguments);
        return .from_object(try sets.intersect(evaluator, receiver(arguments), other));
    }

    pub fn issubset(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        const other = try other_set(evaluator, arguments);
        return .from_bool(try sets.is_subset(evaluator, receiver(arguments), other));
    }

    pub fn issuperset(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        var iterator: iteration.Iterator = try .init(evaluator, try arguments.iterable(evaluator, 0), "issuperset");
        defer iterator.end();
        while (try iterator.next()) |element| {
            if (try keys.get(evaluator, &receiver(arguments).table, element) == null) return .false;
        }
        return .true;
    }

    /// Takes the first element.
    pub fn pop(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 0, 0);
        const table = &receiver(arguments).table;
        try subscript.check_mutable(evaluator, receiver(arguments), "delete from");
        const position = table.first_position() orelse return evaluator.fail("{f}: empty set", .{message.function("pop")});
        const element = table.entries[position].key;
        table.remove(position);
        return element;
    }

    pub fn remove(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        return if (try take(evaluator, arguments)) .none else evaluator.fail("{f}: {f}", .{ message.function("remove"), message.argument_phrase(0, "missing key") });
    }

    pub fn symmetric_difference(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        const other = try other_set(evaluator, arguments);
        return .from_object(try sets.exclude(evaluator, receiver(arguments), other));
    }

    pub fn @"union"(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        const result = try sets.copy(evaluator, receiver(arguments), 0);
        try add_arguments(evaluator, result, arguments);
        return .from_object(result);
    }

    pub fn update(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        if (arguments.positional.len > 0) try subscript.check_mutable(evaluator, receiver(arguments), "insert into");
        try add_arguments(evaluator, receiver(arguments), arguments);
        return .none;
    }
};

fn add_arguments(evaluator: *Evaluator, set: *Set, arguments: *const Arguments) Error!void {
    if (arguments.names.len > 0) return evaluator.fail("{f}: does not accept keyword arguments", .{message.function(arguments.name())});
    for (arguments.positional, 0..) |iterable, index| {
        if (!iteration.is_iterable(iterable)) return evaluator.fail("{f}: argument #{f} is not iterable: {s}", .{ message.function(arguments.name()), message.argument(index, index), iterable.type_name() });
        if (iterable.as(Set)) |other| {
            try keys.put_all(evaluator, &set.table, &other.table);
        } else try sets.add_all(evaluator, set, iterable, arguments.name());
    }
}
