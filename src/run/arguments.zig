//! The arguments of one call of a function that Zig implements, and the checks that such functions share.
const std = @import("std");
const evaluator_module = @import("evaluator.zig");
const iteration = @import("../value/iteration.zig");
const message = @import("message.zig");
const object = @import("../value/object.zig");
const subscript = @import("subscript.zig");
const value_module = @import("../value/value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Value = value_module.Value;

pub const Arguments = struct {
    /// The function, for its name in a failure and for what the host gave with it.
    function: *const object.Builtin,
    /// The receiver of a method, or `unbound`.
    receiver: Value = .unbound,
    positional: []const Value,
    /// The names of the named arguments, each a string, in the order of the call.
    names: []const Value = &.{},
    named: []const Value = &.{},

    pub fn name(arguments: *const Arguments) []const u8 {
        return arguments.function.name();
    }

    /// Fails unless the call has `min` to `max` positional arguments and no named one.
    pub inline fn expect(arguments: *const Arguments, evaluator: *Evaluator, min: usize, max: usize) Error!void {
        const count = arguments.positional.len;
        if (count >= min and count <= max and arguments.names.len == 0) return;
        return arguments.refuse(evaluator, min, max);
    }

    fn refuse(arguments: *const Arguments, evaluator: *Evaluator, min: usize, max: usize) Error {
        if (arguments.names.len != 0) return evaluator.fail("{f}: unexpected keyword arguments", .{message.function(arguments.name())});
        const bound: []const u8 = if (min == max) "" else if (arguments.positional.len < min) "at least " else "at most ";
        const wanted = if (arguments.positional.len < min) min else max;
        return evaluator.fail("{f}: got {d} arguments, want {s}{d}", .{ message.function(arguments.name()), arguments.positional.len, bound, wanted });
    }

    pub inline fn optional(arguments: *const Arguments, index: usize) ?Value {
        return if (index < arguments.positional.len) arguments.positional[index] else null;
    }

    /// Puts the arguments in the order of `parameters`. A name that ends in `?` is optional, and its slot
    /// stays `unbound` when the call gives no such argument.
    pub fn bind(arguments: *const Arguments, evaluator: *Evaluator, comptime parameters: []const []const u8) Error![parameters.len]Value {
        const plain = comptime plain_names(parameters);
        const required = comptime required_count(parameters);
        var slots: [parameters.len]Value = @splat(.unbound);
        if (arguments.positional.len > slots.len) return arguments.refuse_count(evaluator, slots.len);
        for (arguments.positional, slots[0..arguments.positional.len]) |argument, *slot| slot.* = argument;
        for (arguments.names, arguments.named) |given, argument| {
            const text = given.cast(object.String).text();
            const slot = for (plain, &slots) |parameter, *slot| {
                if (std.mem.eql(u8, parameter, text)) break slot;
            } else return arguments.refuse_name(evaluator, text, &plain);
            if (slot.* != .unbound) return evaluator.fail("{f}: got multiple values for keyword argument \"{f}\"", .{ message.function(arguments.name()), message.argument_name(text) });
            slot.* = argument;
        }
        for (slots[0..required], plain[0..required]) |slot, parameter| {
            if (slot == .unbound) return evaluator.fail("{f}: missing argument for {f}", .{ message.function(arguments.name()), message.parameter(parameter) });
        }
        return slots;
    }

    fn refuse_count(arguments: *const Arguments, evaluator: *Evaluator, max: usize) Error {
        return evaluator.fail("{f}: got {d} arguments, want at most {d}", .{ message.function(arguments.name()), arguments.positional.len, max });
    }

    fn refuse_name(arguments: *const Arguments, evaluator: *Evaluator, text: []const u8, known: []const []const u8) Error {
        if (evaluator_module.nearest(text, known)) |near| {
            return evaluator.fail("{f}: unexpected keyword argument \"{f}\" (did you mean {f}?)", .{ message.function(arguments.name()), message.argument_name(text), message.suggestion(near) });
        }
        return evaluator.fail("{f}: unexpected keyword argument \"{f}\"", .{ message.function(arguments.name()), message.argument_name(text) });
    }

    /// The text of the string at `index` of the positional arguments.
    pub fn string(arguments: *const Arguments, evaluator: *Evaluator, index: usize) Error![]const u8 {
        const argument = arguments.positional[index];
        const found = argument.as(object.String) orelse return arguments.refuse_type(evaluator, index, "string");
        return found.text();
    }

    /// The integer at `index` of the positional arguments.
    pub fn integer(arguments: *const Arguments, evaluator: *Evaluator, index: usize) Error!i64 {
        const argument = arguments.positional[index];
        if (argument.is_small()) return argument.small();
        if (argument.kind() != .integer) return arguments.refuse_type(evaluator, index, "int");
        return evaluator.fail("{f}: for parameter {f}: the integer is out of range", .{ message.function(arguments.name()), message.parameter(index) });
    }

    /// The value at `index` of the positional arguments, when a loop can go through it.
    pub fn iterable(arguments: *const Arguments, evaluator: *Evaluator, index: usize) Error!Value {
        const argument = arguments.positional[index];
        return if (iteration.is_iterable(argument)) argument else arguments.refuse_type(evaluator, index, "iterable");
    }

    /// The Boolean at `index` of the positional arguments, or false when the call has none.
    pub fn boolean(arguments: *const Arguments, evaluator: *Evaluator, index: usize) Error!bool {
        const argument = arguments.optional(index) orelse return false;
        if (!argument.is_bool()) return arguments.refuse_type(evaluator, index, "bool");
        return argument == .true;
    }

    pub fn refuse_type(arguments: *const Arguments, evaluator: *Evaluator, index: usize, wanted: []const u8) Error {
        return evaluator.fail("{f}: for parameter {f}: got {f}, want {f}", .{ message.function(arguments.name()), message.parameter(index), message.got(arguments.positional[index].type_name()), message.want(wanted) });
    }

    /// The part of a sequence of `len` elements that the arguments from `index` on name, as a slice does.
    pub fn bounds(arguments: *const Arguments, evaluator: *Evaluator, index: usize, len: usize) Error!struct { usize, usize } {
        const start = try subscript.position_in(evaluator, arguments.name(), arguments.optional(index), index, "start index", len, 0);
        const end = try subscript.position_in(evaluator, arguments.name(), arguments.optional(index + 1), index + 1, "end index", len, len);
        return .{ @min(start, end), end };
    }
};

fn required_count(comptime parameters: []const []const u8) usize {
    var count: usize = 0;
    for (parameters) |parameter| {
        if (parameter[parameter.len - 1] == '?') break;
        count += 1;
    }
    return count;
}

fn plain_names(comptime parameters: []const []const u8) [parameters.len][]const u8 {
    var plain: [parameters.len][]const u8 = undefined;
    for (parameters, &plain) |parameter, *name| name.* = std.mem.trimEnd(u8, parameter, "?");
    return plain;
}
