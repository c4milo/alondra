//! `x[i]`, `x[i] = y` and `x[a:b:c]`.
const std = @import("std");
const characters = @import("../value/characters.zig");
const evaluator_module = @import("evaluator.zig");
const integer = @import("../value/integer.zig");
const iteration = @import("../value/iteration.zig");
const keys = @import("../value/keys.zig");
const list_module = @import("../value/list.zig");
const message = @import("message.zig");
const object = @import("../value/object.zig");
const range_module = @import("../value/range.zig");
const value_module = @import("../value/value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Value = value_module.Value;

pub fn get(evaluator: *Evaluator, collection: Value, key: Value) Error!Value {
    if (collection.as(object.Dict)) |dict| {
        return try keys.get(evaluator, &dict.table, key) orelse {
            const ending: []const u8 = " not in dict";
            return evaluator.fail_value("key ", key, ending);
        };
    }
    switch (collection.kind()) {
        .list, .tuple, .string, .bytes, .range => {},
        .string_view => if (collection.cast(object.StringView).unit == .codepoint) return refuse_index(evaluator, collection, key),
        else => return refuse_index(evaluator, collection, key),
    }
    const index = try position_of(evaluator, collection, key);
    return switch (collection.kind()) {
        .list => collection.cast(object.List).items[index],
        .tuple => collection.cast(object.Tuple).slice()[index],
        .string => characters.one_byte(collection.cast(object.String).text()[index]),
        .bytes => .from_small(collection.cast(object.Bytes).text()[index]),
        .range => integer.from_i64(&evaluator.heap, collection.cast(object.Range).at(@intCast(index))),
        .string_view => byte_of_view(collection.cast(object.StringView), index),
        else => unreachable,
    };
}

fn refuse_index(evaluator: *Evaluator, collection: Value, key: Value) Error {
    return evaluator.fail("unhandled index operation {s}[{s}]", .{ collection.type_name(), key.type_name() });
}

fn byte_of_view(view: *const object.StringView, index: usize) Value {
    const byte = view.text()[index];
    return if (view.is_ordinal) .from_small(byte) else characters.one_byte(byte);
}

/// The place that an index names. A negative one counts from the end.
fn position_of(evaluator: *Evaluator, collection: Value, key: Value) Error!usize {
    const type_name = collection.type_name();
    if (key.kind() != .integer) return evaluator.fail("{f}: got {f}, want {f}", .{ message.phrase(type_name, " index"), message.got(key.type_name()), message.want("int") });
    const len: i64 = @intCast(iteration.count(collection).?);
    const index = integer.to_i64(key) orelse return evaluator.fail("{s} index: the number is out of range", .{type_name});
    if (position_within(index, len)) |position| return position;
    if (len == 0) return evaluator.fail("index {d} out of range: empty {s}", .{ index, type_name });
    return evaluator.fail("{s} index {d} out of range [{d}:{d}]", .{ type_name, index, -len, len - 1 });
}

/// The place of `index` in a collection of `len` elements, or null when it lies outside.
pub fn position_within(index: i64, len: i64) ?usize {
    const position = if (index < 0) index + len else index;
    return if (position >= 0 and position < len) @intCast(position) else null;
}

pub fn store(evaluator: *Evaluator, collection: Value, key: Value, value: Value) Error!void {
    if (collection.as(object.Dict)) |dict| return store_key(evaluator, dict, key, value);
    const list = collection.as(object.List) orelse
        return evaluator.fail("{s} value does not support item assignment", .{collection.type_name()});
    try list_module.check_mutable(evaluator, list, "assign to element of");
    if (key.is_small()) {
        const position: u64 = @bitCast(key.small());
        if (position < list.len) {
            list.items[position] = value;
            return;
        }
    }
    list.items[try position_of(evaluator, collection, key)] = value;
}

pub fn store_key(evaluator: *Evaluator, dict: *object.Dict, key: Value, value: Value) Error!void {
    try check_mutable(evaluator, dict, "insert into");
    return keys.put(evaluator, &dict.table, key, value);
}

/// Fails when the dict or the set is frozen, or when a loop goes through it. `verb` completes
/// "cannot … hash table".
pub inline fn check_mutable(evaluator: *Evaluator, collection: anytype, verb: []const u8) Error!void {
    if (collection.iterators == 0 and evaluator.is_mutable(collection)) return;
    if (!evaluator.is_mutable(collection)) return evaluator.fail("cannot {s} frozen hash table", .{verb});
    return evaluator.fail("cannot {s} hash table during iteration", .{verb});
}

// Slices.

/// The positions `start`, `start + step`, and so on, `len` of them.
pub const Selection = struct { start: i64, step: i64, len: usize };

pub fn slice(evaluator: *Evaluator, collection: Value, start: Value, stop: Value, step: Value) Error!Value {
    const heap = &evaluator.heap;
    switch (collection.kind()) {
        .list, .tuple, .string, .bytes, .range => {},
        else => return evaluator.fail("invalid slice operand {s}", .{collection.type_name()}),
    }
    const selection = try select(evaluator, @intCast(iteration.count(collection).?), start, stop, step);
    switch (collection.kind()) {
        .list => {
            const list = try list_module.create_buffer(heap, selection.len);
            copy(Value, list.slice(), collection.cast(object.List).slice(), selection);
            return .from_object(list);
        },
        .tuple => {
            const tuple = try heap.new_tuple_buffer(selection.len);
            copy(Value, tuple.slice(), collection.cast(object.Tuple).slice(), selection);
            return .from_object(tuple);
        },
        .string => return slice_string(heap, collection.cast(object.String).text(), selection),
        .bytes => {
            const bytes = try heap.new_bytes_buffer(selection.len);
            copy(u8, @constCast(bytes.text()), collection.cast(object.Bytes).text(), selection);
            return .from_object(bytes);
        },
        .range => {
            const range = range_module.slice(collection.cast(object.Range), selection.start, @intCast(selection.len), selection.step);
            return .from_object(try heap.create(object.Range, 0, range));
        },
        else => unreachable,
    }
}

fn slice_string(heap: anytype, text: []const u8, selection: Selection) Error!Value {
    if (selection.step == 1) return characters.string_of(heap, text[@intCast(selection.start)..][0..selection.len]);
    if (selection.len == 0) return characters.empty();
    const string = try heap.new_string_buffer(selection.len);
    copy(u8, @constCast(string.text()), text, selection);
    return .from_object(string);
}

pub fn copy(comptime Item: type, target: []Item, source: []const Item, selection: Selection) void {
    if (selection.step == 1) return @memcpy(target, source[@intCast(selection.start)..][0..selection.len]);
    var at = selection.start;
    for (target, 0..) |*slot, i| {
        slot.* = source[@intCast(at)];
        // The last step can lead out of the source.
        if (i + 1 < target.len) at += selection.step;
    }
}

fn select(evaluator: *Evaluator, len: i64, start_value: Value, stop_value: Value, step_value: Value) Error!Selection {
    const step = try bound(evaluator, step_value, "slice step") orelse 1;
    if (step == 0) return evaluator.fail("zero is not a valid slice step", .{});
    const start = try bound(evaluator, start_value, "start index");
    const stop = try bound(evaluator, stop_value, "end index");
    return select_between(len, start, stop, step);
}

/// The positions that the bounds choose from `len` elements. The step is not zero.
pub fn select_between(len: i64, start_given: ?i64, stop_given: ?i64, step: i64) Selection {
    if (step > 0) {
        const start = clamp(start_given orelse 0, len, 0, len);
        const stop = clamp(stop_given orelse len, len, 0, len);
        return .{ .start = start, .step = step, .len = count(stop - start, step) };
    }
    const start = if (start_given) |given| clamp(given, len, -1, len - 1) else len - 1;
    const stop = if (stop_given) |given| clamp(given, len, -1, len - 1) else -1;
    return .{ .start = start, .step = step, .len = count(start - stop, 0 -| step) };
}

fn bound(evaluator: *Evaluator, value: Value, what: []const u8) Error!?i64 {
    if (value == .none) return null;
    if (value.kind() != .integer) return evaluator.fail("{f}: got {f}, want {f}", .{ message.phrase("invalid ", what), message.got(value.type_name()), message.want("int") });
    // A number beyond 64 bits lies outside every collection, on the side of its sign.
    const is_negative = integer.order(value, .from_small(0)) == .lt;
    return integer.to_i64(value) orelse if (is_negative) std.math.minInt(i64) else std.math.maxInt(i64);
}

/// Where a sequence of `len` elements starts or ends, for a method that takes the bounds of a part of it. The bound is the
/// argument at `index`.
pub fn position_in(evaluator: *Evaluator, name: []const u8, value: ?Value, index: usize, what: []const u8, len: usize, default: usize) Error!usize {
    const known = value orelse return default;
    if (known != .none and known.kind() != .integer) return evaluator.fail("{f}: {f}: got {f}, want {f}", .{ message.function(name), message.of_argument(index, message.phrase("invalid ", what)), message.got(known.type_name()), message.want("int") });
    const given = try bound(evaluator, known, what) orelse return default;
    return @intCast(clamp(given, @intCast(len), 0, @intCast(len)));
}

fn clamp(given: i64, len: i64, low: i64, high: i64) i64 {
    const position = if (given < 0) given + len else given;
    return @max(low, @min(position, high));
}

fn count(distance: i64, step: i64) usize {
    return if (distance <= 0) 0 else @intCast(@divFloor(distance - 1, step) + 1);
}
