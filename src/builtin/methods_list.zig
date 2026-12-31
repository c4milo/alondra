//! The methods of a list.
const arguments_module = @import("../run/arguments.zig");
const comparison = @import("../value/comparison.zig");
const evaluator_module = @import("../run/evaluator.zig");
const iteration = @import("../value/iteration.zig");
const list_module = @import("../value/list.zig");
const message = @import("../run/message.zig");
const object = @import("../value/object.zig");
const operators = @import("../run/operators.zig");
const subscript = @import("../run/subscript.zig");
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
        const iterable = try arguments.iterable(evaluator, 0);
        try list_module.check_mutable(evaluator, receiver(arguments), "extend");
        try operators.extend(evaluator, receiver(arguments), iterable);
        return .none;
    }

    pub fn index(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 3);
        const list = receiver(arguments);
        const start, const end = try arguments.bounds(evaluator, 1, list.len);
        const found = try comparison.find_in_slice(evaluator, list.items[start..end], arguments.positional[0]);
        return .from_small(@intCast(start + (found orelse return evaluator.fail("{f}: {f} not in list", .{ message.function("index"), message.argument_phrase(0, "value") }))));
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
        const position = subscript.position_within(at, list.len) orelse {
            if (list.len == 0) return evaluator.fail("{f}: {f} {d} out of range: empty list", .{ message.function("pop"), message.argument_phrase(0, "index"), at });
            return evaluator.fail("{f}: {f} {d} out of range [{d}:{d}]", .{ message.function("pop"), message.argument_phrase(0, "list index"), at, -@as(i64, list.len), list.len - 1 });
        };
        try list_module.check_mutable(evaluator, list, "pop from");
        return list_module.remove(list, position);
    }

    pub fn remove(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        const list = receiver(arguments);
        try list_module.check_mutable(evaluator, list, "remove from");
        const found = try comparison.find_in_slice(evaluator, list.slice(), arguments.positional[0]);
        _ = list_module.remove(list, found orelse return evaluator.fail("{f}: {f} not found", .{ message.function("remove"), message.argument_phrase(0, "element") }));
        return .none;
    }
};
