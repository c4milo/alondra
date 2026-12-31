//! The methods of a string. Those that split it are in `string_split.zig`, those about upper and lower case
//! in `string_case.zig`, and `format` in `string_format.zig`.
const std = @import("std");
const arguments_module = @import("../run/arguments.zig");
const characters = @import("../value/characters.zig");
const evaluator_module = @import("../run/evaluator.zig");
const iteration = @import("../value/iteration.zig");
const letters = @import("../value/letters.zig");
const limits = @import("../limits.zig");
const message = @import("../run/message.zig");
const object = @import("../value/object.zig");
const search = @import("../value/search.zig");
const string_case = @import("string_case.zig");
const string_format = @import("string_format.zig");
const string_split = @import("string_split.zig");
const text_builder = @import("../value/text_builder.zig");
const value_module = @import("../value/value.zig");

const Arguments = arguments_module.Arguments;
const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Value = value_module.Value;

inline fn receiver(arguments: *const Arguments) []const u8 {
    return arguments.receiver.cast(object.String).text();
}

/// The receiver when `text` is all of it, or else a new string.
fn part_of(evaluator: *Evaluator, arguments: *const Arguments, text: []const u8) Error!Value {
    if (text.len == receiver(arguments).len) return arguments.receiver;
    return characters.string_of(&evaluator.heap, text);
}

fn view(evaluator: *Evaluator, arguments: *const Arguments, unit: object.StringView.Unit, is_ordinal: bool) Error!Value {
    try arguments.expect(evaluator, 0, 0);
    const text = receiver(arguments);
    return .from_object(try evaluator.heap.create(object.StringView, 0, .{
        .unit = unit,
        .is_ordinal = is_ordinal,
        .len = @intCast(if (unit == .byte) text.len else characters.count_code_points(text)),
        .source = arguments.receiver,
    }));
}

pub const methods = struct {
    pub const capitalize = string_case.capitalize;
    pub const isalnum = string_case.isalnum;
    pub const isalpha = string_case.isalpha;
    pub const isdigit = string_case.isdigit;
    pub const islower = string_case.islower;
    pub const isspace = string_case.isspace;
    pub const istitle = string_case.istitle;
    pub const isupper = string_case.isupper;
    pub const lower = string_case.lower;
    pub const title = string_case.title;
    pub const upper = string_case.upper;
    pub const format = string_format.format;
    pub const partition = string_split.partition;
    pub const rpartition = string_split.rpartition;
    pub const rsplit = string_split.rsplit;
    pub const split = string_split.split;
    pub const splitlines = string_split.splitlines;

    pub fn codepoint_ords(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        return view(evaluator, arguments, .codepoint, true);
    }

    pub fn codepoints(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        return view(evaluator, arguments, .codepoint, false);
    }

    pub fn elem_ords(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        return view(evaluator, arguments, .byte, true);
    }

    pub fn elems(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        return view(evaluator, arguments, .byte, false);
    }

    pub fn count(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 3);
        const wanted = try arguments.string(evaluator, 0);
        const start, const end = try arguments.bounds(evaluator, 1, receiver(arguments).len);
        const text = receiver(arguments)[start..end];
        // An empty text lies before each code point, and at the end.
        const found = if (wanted.len == 0) characters.count_code_points(text) + 1 else try search.count(evaluator, text, wanted);
        return .from_small(@intCast(found));
    }

    pub fn endswith(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        return has_affix(evaluator, arguments, false);
    }

    pub fn startswith(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        return has_affix(evaluator, arguments, true);
    }

    pub fn find(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        return .from_small(try find_text(evaluator, arguments, false) orelse -1);
    }

    pub fn index(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        return .from_small(try find_text(evaluator, arguments, false) orelse return evaluator.fail("{f}: {f} not found", .{ message.function("index"), message.argument_phrase(0, "substring") }));
    }

    pub fn rfind(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        return .from_small(try find_text(evaluator, arguments, true) orelse -1);
    }

    pub fn rindex(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        return .from_small(try find_text(evaluator, arguments, true) orelse return evaluator.fail("{f}: {f} not found", .{ message.function("rindex"), message.argument_phrase(0, "substring") }));
    }

    pub fn join(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        const iterable = try arguments.iterable(evaluator, 0);
        if (iteration.slice_of(iterable)) |items| return join_items(evaluator, receiver(arguments), items);
        // The text of another iterable can take room in the heap while the result grows there. So the
        // elements come first.
        const items = try evaluator.heap.new_tuple_buffer(iteration.count(iterable).?);
        var iterator: iteration.Iterator = try .init(evaluator, iterable, "join");
        defer iterator.end();
        for (items.slice()) |*item| item.* = (try iterator.next()).?;
        return join_items(evaluator, receiver(arguments), items.slice());
    }

    pub fn lstrip(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        return trim(evaluator, arguments, true, false);
    }

    pub fn rstrip(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        return trim(evaluator, arguments, false, true);
    }

    pub fn strip(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        return trim(evaluator, arguments, true, true);
    }

    pub fn removeprefix(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        const text = receiver(arguments);
        const prefix = try arguments.string(evaluator, 0);
        return part_of(evaluator, arguments, if (std.mem.startsWith(u8, text, prefix)) text[prefix.len..] else text);
    }

    pub fn removesuffix(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 1, 1);
        const text = receiver(arguments);
        const suffix = try arguments.string(evaluator, 0);
        return part_of(evaluator, arguments, if (std.mem.endsWith(u8, text, suffix)) text[0 .. text.len - suffix.len] else text);
    }

    pub fn replace(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 2, 3);
        const old = try arguments.string(evaluator, 0);
        const new = try arguments.string(evaluator, 1);
        const given = if (arguments.positional.len > 2) try arguments.integer(evaluator, 2) else -1;
        const max: usize = if (given < 0) std.math.maxInt(usize) else @intCast(given);
        if (old.len == 0) return insert_between(evaluator, receiver(arguments), new, max);
        var builder: text_builder.TextBuilder = .init(&evaluator.heap);
        var rest = receiver(arguments);
        var replaced: usize = 0;
        while (try search.find(evaluator, rest, old)) |at| : (replaced += 1) {
            if (replaced == max) break;
            try builder.append(rest[0..at]);
            try builder.append(new);
            rest = rest[at + old.len ..];
        }
        if (replaced == 0) return arguments.receiver;
        try builder.append(rest);
        return .from_object(try builder.finish());
    }
};

/// `replace` with nothing as the old text: the new one goes before each code point, and at the end.
fn insert_between(evaluator: *Evaluator, text: []const u8, new: []const u8, max: usize) Error!Value {
    var builder: text_builder.TextBuilder = .init(&evaluator.heap);
    var at: usize = 0;
    var inserted: usize = 0;
    while (at < text.len and inserted < max) : (inserted += 1) {
        const len = characters.first_code_point(text[at..]).len;
        try builder.append(new);
        try builder.append(text[at..][0..len]);
        at += len;
    }
    try builder.append(if (inserted < max) new else text[at..]);
    return .from_object(try builder.finish());
}

fn find_text(evaluator: *Evaluator, arguments: *const Arguments, is_last: bool) Error!?i64 {
    try arguments.expect(evaluator, 1, 3);
    const wanted = try arguments.string(evaluator, 0);
    const start, const end = try arguments.bounds(evaluator, 1, receiver(arguments).len);
    const text = receiver(arguments)[start..end];
    const found = if (is_last) try search.find_last(evaluator, text, wanted) else try search.find(evaluator, text, wanted);
    return if (found) |at| @intCast(start + at) else null;
}

fn has_affix(evaluator: *Evaluator, arguments: *const Arguments, is_prefix: bool) Error!Value {
    try arguments.expect(evaluator, 1, 3);
    const start, const end = try arguments.bounds(evaluator, 1, receiver(arguments).len);
    const text = receiver(arguments)[start..end];
    const wanted = arguments.positional[0];
    if (wanted.as(object.String)) |affix| return .from_bool(is_affix(text, affix.text(), is_prefix));
    const affixes = wanted.as(object.Tuple) orelse
        return evaluator.fail("{f}: got {f}, want {f}", .{ message.function(arguments.name()), message.of_argument(0, message.got(wanted.type_name())), message.want("string or tuple of string") });
    for (affixes.slice(), 0..) |item, i| {
        const affix = item.as(object.String) orelse
            return evaluator.fail("{f}: want {f}, got {f}, for element {d}", .{ message.function(arguments.name()), message.want("string"), message.of_argument(0, message.got(item.type_name())), i });
        try evaluator.spend(1);
        try evaluator.spend_bytes(@min(affix.len, text.len));
        if (is_affix(text, affix.text(), is_prefix)) return .true;
    }
    return .false;
}

fn is_affix(text: []const u8, affix: []const u8, is_prefix: bool) bool {
    return if (is_prefix) std.mem.startsWith(u8, text, affix) else std.mem.endsWith(u8, text, affix);
}

/// Joins strings into one, whose length is known before the first copy.
fn join_items(evaluator: *Evaluator, separator: []const u8, items: []const Value) Error!Value {
    if (items.len == 0) return characters.empty();
    var len: usize = separator.len * (items.len - 1);
    for (items) |item| {
        const string = item.as(object.String) orelse return evaluator.fail("{f}: in list, want {f}, got {f}", .{ message.function("join"), message.want("string"), message.got(item.type_name()) });
        len += string.len;
    }
    if (len > limits.string_bytes_max) return error.HeapFull;
    const result = try evaluator.heap.new_string_buffer(len);
    const target = @constCast(result.text());
    var at: usize = 0;
    for (items, 0..) |item, i| {
        if (i > 0) at += copy_to(target[at..], separator);
        at += copy_to(target[at..], item.cast(object.String).text());
    }
    std.debug.assert(at == len);
    return .from_object(result);
}

inline fn copy_to(target: []u8, source: []const u8) usize {
    @memcpy(target[0..source.len], source);
    return source.len;
}

fn trim(evaluator: *Evaluator, arguments: *const Arguments, is_left: bool, is_right: bool) Error!Value {
    try arguments.expect(evaluator, 0, 1);
    const given = arguments.optional(0) orelse Value.none;
    // No characters, or none given, stands for white space.
    const wanted = if (given == .none) "" else try arguments.string(evaluator, 0);
    const text = receiver(arguments);
    if (wanted.len == 0) {
        const start = if (is_left) string_split.count_run(text, true) else 0;
        const end = if (is_right) text.len - string_split.count_run_last(text[start..], true) else text.len;
        return part_of(evaluator, arguments, text[start..end]);
    }
    const start = if (is_left) try count_trimmed(evaluator, text, wanted) else 0;
    const end = if (is_right) text.len - try count_trimmed_last(evaluator, text[start..], wanted) else text.len;
    return part_of(evaluator, arguments, text[start..end]);
}

fn is_trimmed(evaluator: *Evaluator, code_point: u21, wanted: []const u8) Error!bool {
    try evaluator.spend(wanted.len);
    var iterator: characters.Iterator = .{ .text = wanted };
    while (iterator.next()) |found| {
        if (found.value == code_point) return true;
    }
    return false;
}

fn count_trimmed(evaluator: *Evaluator, text: []const u8, wanted: []const u8) Error!usize {
    var at: usize = 0;
    while (at < text.len) {
        const found = characters.first_code_point(text[at..]);
        if (!try is_trimmed(evaluator, found.value, wanted)) break;
        at += found.len;
    }
    return at;
}

fn count_trimmed_last(evaluator: *Evaluator, text: []const u8, wanted: []const u8) Error!usize {
    var end = text.len;
    while (end > 0) {
        const found = characters.last_code_point(text[0..end]);
        if (!try is_trimmed(evaluator, found.value, wanted)) break;
        end -= found.len;
    }
    return text.len - end;
}
