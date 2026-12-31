//! The methods of a string that cut it into parts.
const std = @import("std");
const arguments_module = @import("../run/arguments.zig");
const characters = @import("../value/characters.zig");
const evaluator_module = @import("../run/evaluator.zig");
const letters = @import("../value/letters.zig");
const list_module = @import("../value/list.zig");
const message = @import("../run/message.zig");
const object = @import("../value/object.zig");
const search = @import("../value/search.zig");
const value_module = @import("../value/value.zig");

const Arguments = arguments_module.Arguments;
const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Value = value_module.Value;

inline fn receiver(arguments: *const Arguments) []const u8 {
    return arguments.receiver.cast(object.String).text();
}

/// The parts of a text, as strings in a new list.
const Parts = struct {
    evaluator: *Evaluator,
    list: *object.List,

    fn init(evaluator: *Evaluator) Error!Parts {
        return .{ .evaluator = evaluator, .list = try list_module.create_with_capacity(&evaluator.heap, 0) };
    }

    fn add(parts: Parts, text: []const u8) Error!void {
        const heap = &parts.evaluator.heap;
        try list_module.append(heap, parts.list, try characters.string_of(heap, text));
    }

    fn finish(parts: Parts) Value {
        return .from_object(parts.list);
    }

    /// Puts the parts in the order of the text, after a method that cut from its end.
    fn finish_reversed(parts: Parts) Value {
        std.mem.reverse(Value, parts.list.slice());
        return .from_object(parts.list);
    }
};

const Options = struct {
    /// Null for white space.
    separator: ?[]const u8,
    max: usize,
};

fn read_options(evaluator: *Evaluator, arguments: *const Arguments) Error!Options {
    try arguments.expect(evaluator, 0, 2);
    const max = if (arguments.positional.len > 1) try arguments.integer(evaluator, 1) else -1;
    var options: Options = .{ .separator = null, .max = if (max < 0) std.math.maxInt(usize) else @intCast(max) };
    const separator = arguments.optional(0) orelse return options;
    if (separator == .none) return options;
    const string = separator.as(object.String) orelse
        return evaluator.fail("{f}: got {f} for {f}, want {f}", .{ message.function(arguments.name()), message.got(separator.type_name()), message.argument_phrase(0, "separator"), message.want("string") });
    if (string.len == 0) return evaluator.fail("{f}: empty {f}", .{ message.function(arguments.name()), message.argument_phrase(0, "separator") });
    options.separator = string.text();
    return options;
}

pub fn split(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    const options = try read_options(evaluator, arguments);
    const parts: Parts = try .init(evaluator);
    var rest = receiver(arguments);
    if (options.separator) |separator| {
        while (try search.find(evaluator, rest, separator)) |at| {
            if (parts.list.len == options.max) break;
            try parts.add(rest[0..at]);
            rest = rest[at + separator.len ..];
        }
        try parts.add(rest);
        return parts.finish();
    }
    rest = rest[count_run(rest, true)..];
    while (rest.len > 0 and parts.list.len != options.max) {
        const word = count_run(rest, false);
        try parts.add(rest[0..word]);
        rest = rest[word..];
        rest = rest[count_run(rest, true)..];
    }
    // The part after the last cut keeps the space at its end.
    if (rest.len > 0) try parts.add(rest);
    return parts.finish();
}

pub fn rsplit(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    const options = try read_options(evaluator, arguments);
    const parts: Parts = try .init(evaluator);
    var rest = receiver(arguments);
    if (options.separator) |separator| {
        while (try search.find_last(evaluator, rest, separator)) |at| {
            if (parts.list.len == options.max) break;
            try parts.add(rest[at + separator.len ..]);
            rest = rest[0..at];
        }
        try parts.add(rest);
        return parts.finish_reversed();
    }
    rest = rest[0 .. rest.len - count_run_last(rest, true)];
    while (rest.len > 0 and parts.list.len != options.max) {
        const word = count_run_last(rest, false);
        try parts.add(rest[rest.len - word ..]);
        rest = rest[0 .. rest.len - word];
        rest = rest[0 .. rest.len - count_run_last(rest, true)];
    }
    if (rest.len > 0) try parts.add(rest);
    return parts.finish_reversed();
}

/// The bytes at the start of the text that are all white space, or all other characters.
pub fn count_run(text: []const u8, is_space: bool) usize {
    var at: usize = 0;
    while (at < text.len) {
        const found = characters.first_code_point(text[at..]);
        if (letters.is_space(found.value) != is_space) break;
        at += found.len;
    }
    return at;
}

pub fn count_run_last(text: []const u8, is_space: bool) usize {
    var end = text.len;
    while (end > 0) {
        const found = characters.last_code_point(text[0..end]);
        if (letters.is_space(found.value) != is_space) break;
        end -= found.len;
    }
    return text.len - end;
}

pub fn splitlines(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    try arguments.expect(evaluator, 0, 1);
    const keeps_ends = try arguments.boolean(evaluator, 0);
    const parts: Parts = try .init(evaluator);
    var rest = receiver(arguments);
    while (std.mem.findScalar(u8, rest, '\n')) |at| {
        try parts.add(if (keeps_ends) rest[0 .. at + 1] else rest[0..at]);
        rest = rest[at + 1 ..];
    }
    if (rest.len > 0) try parts.add(rest);
    return parts.finish();
}

pub fn partition(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    return cut(evaluator, arguments, false);
}

pub fn rpartition(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    return cut(evaluator, arguments, true);
}

fn cut(evaluator: *Evaluator, arguments: *const Arguments, is_last: bool) Error!Value {
    try arguments.expect(evaluator, 1, 1);
    const separator = try arguments.string(evaluator, 0);
    if (separator.len == 0) return evaluator.fail("{f}: empty {f}", .{ message.function(arguments.name()), message.argument_phrase(0, "separator") });
    const text = receiver(arguments);
    const heap = &evaluator.heap;
    const found = if (is_last) try search.find_last(evaluator, text, separator) else try search.find(evaluator, text, separator);
    const at = found orelse {
        const empty = characters.empty();
        const items: [3]Value = if (is_last) .{ empty, empty, arguments.receiver } else .{ arguments.receiver, empty, empty };
        return .from_object(try heap.new_tuple(&items));
    };
    const before = try characters.string_of(heap, text[0..at]);
    const after = try characters.string_of(heap, text[at + separator.len ..]);
    return .from_object(try heap.new_tuple(&.{ before, arguments.positional[0], after }));
}
