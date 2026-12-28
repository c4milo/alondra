//! The methods of a list.
const arguments_module = @import("../run/arguments.zig");
const comparison = @import("../value/comparison.zig");
const evaluator_module = @import("../run/evaluator.zig");
const iteration = @import("../run/iteration.zig");
const list_module = @import("../value/list.zig");
const object = @import("../value/object.zig");
const operators = @import("../run/operators.zig");
const value_module = @import("../value/value.zig");

const Arguments = arguments_module.Arguments;
const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Value = value_module.Value;

inline fn receiver(arguments: *const Arguments) *object.List {
    return arguments.receiver.cast(object.List);
}

pub const methods = struct {
    pub fn append(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        const list = receiver(arguments);
        try list_module.check_mutable(evaluator, list, "append to");
        try list_module.append(&evaluator.heap, list, arguments.positional[0]);
        return .none;
    }

    pub fn clear(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 0, 0);
        try list_module.check_mutable(evaluator, receiver(arguments), "clear");
        receiver(arguments).len = 0;
        return .none;
    }

    pub fn extend(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        const iterable = arguments.positional[0];
        if (!iteration.is_iterable(iterable)) return arguments.refuse_type(evaluator, 0, "iterable");
        try list_module.check_mutable(evaluator, receiver(arguments), "extend");
        try operators.extend(evaluator, receiver(arguments), iterable);
        return .none;
    }

    pub fn index(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 3);
        const list = receiver(arguments);
        const start, const end = try arguments.bounds(evaluator, 1, list.len);
        for (list.items[start..end], start..) |item, position| {
            if (try comparison.is_equal(evaluator, item, arguments.positional[0])) return .from_small(@intCast(position));
        }
        return evaluator.fail("index: value not in list", .{});
    }

    pub fn insert(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 2, 2);
        const list = receiver(arguments);
        const at = try arguments.integer(evaluator, 0);
        try list_module.check_mutable(evaluator, list, "insert into");
        const position = @max(0, if (at < 0) at + list.len else @min(at, list.len));
        try list_module.insert(&evaluator.heap, list, @intCast(position), arguments.positional[1]);
        return .none;
    }

    pub fn pop(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 0, 1);
        const list = receiver(arguments);
        const at = if (arguments.positional.len == 0) @as(i64, list.len) - 1 else try arguments.integer(evaluator, 0);
        const position = if (at < 0) at + list.len else at;
        if (position < 0 or position >= list.len) {
            if (list.len == 0) return evaluator.fail("pop: index {d} out of range: empty list", .{at});
            return evaluator.fail("pop: list index {d} out of range [{d}:{d}]", .{ at, -@as(i64, list.len), list.len - 1 });
        }
        try list_module.check_mutable(evaluator, list, "pop from");
        return list_module.remove(list, @intCast(position));
    }

    pub fn remove(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        const list = receiver(arguments);
        try list_module.check_mutable(evaluator, list, "remove from");
        for (list.slice(), 0..) |item, position| {
            if (!try comparison.is_equal(evaluator, item, arguments.positional[0])) continue;
            _ = list_module.remove(list, position);
            return .none;
        }
        return evaluator.fail("remove: element not found", .{});
    }
};
