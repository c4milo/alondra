//! The binary and the unary operators for every pair of types. The comparisons are in `value/comparison.zig`.
const std = @import("std");
const evaluator_module = @import("evaluator.zig");
const integer = @import("../value/integer.zig");
const interpolation = @import("../builtin/interpolation.zig");
const iteration = @import("iteration.zig");
const keys = @import("../value/keys.zig");
const limits = @import("../limits.zig");
const list_module = @import("../value/list.zig");
const object = @import("../value/object.zig");
const sets = @import("../value/sets.zig");
const subscript = @import("subscript.zig");
const value_module = @import("../value/value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Value = value_module.Value;

pub const Operator = enum {
    add,
    subtract,
    multiply,
    divide,
    floor_divide,
    modulo,
    bit_and,
    bit_or,
    bit_xor,
    shift_left,
    shift_right,

    fn text(operator: Operator) []const u8 {
        return switch (operator) {
            .add => "+",
            .subtract => "-",
            .multiply => "*",
            .divide => "/",
            .floor_divide => "//",
            .modulo => "%",
            .bit_and => "&",
            .bit_or => "|",
            .bit_xor => "^",
            .shift_left => "<<",
            .shift_right => ">>",
        };
    }
};

fn unknown(evaluator: *Evaluator, operator: Operator, left: Value, right: Value) Error {
    return evaluator.fail("unknown binary op: {s} {s} {s}", .{ left.type_name(), operator.text(), right.type_name() });
}

/// `left ∘ right`.
pub fn calculate(evaluator: *Evaluator, comptime operator: Operator, left: Value, right: Value) Error!Value {
    const left_kind = left.kind();
    const right_kind = right.kind();
    if (is_number(left_kind) and is_number(right_kind)) return calculate_numbers(evaluator, operator, left, right);
    const result = switch (operator) {
        .add => if (left_kind == right_kind) try join(evaluator, left, right) else null,
        .multiply => try repeat_either(evaluator, left, right),
        .modulo => if (left.as(object.String)) |format| try interpolation.interpolate(evaluator, format.text(), right) else null,
        .bit_or, .bit_and, .bit_xor, .subtract => try calculate_collections(evaluator, operator, left, right),
        else => null,
    };
    return result orelse unknown(evaluator, operator, left, right);
}

fn is_number(kind: object.Kind) bool {
    return kind == .integer or kind == .float;
}

fn calculate_numbers(evaluator: *Evaluator, comptime operator: Operator, left: Value, right: Value) Error!Value {
    const is_float = left.is_kind(.float) or right.is_kind(.float);
    if (is_float or operator == .divide) return calculate_floats(evaluator, operator, left, right);
    return switch (operator) {
        .add => integer.calculate(evaluator, .add, left, right),
        .subtract => integer.calculate(evaluator, .subtract, left, right),
        .multiply => integer.calculate(evaluator, .multiply, left, right),
        .bit_and => integer.calculate(evaluator, .bit_and, left, right),
        .bit_or => integer.calculate(evaluator, .bit_or, left, right),
        .bit_xor => integer.calculate(evaluator, .bit_xor, left, right),
        .shift_left => integer.shift_left(evaluator, left, right),
        .shift_right => integer.shift_right(evaluator, left, right),
        .floor_divide => if (is_zero(right)) evaluator.fail("floored division by zero", .{}) else (try integer.divide_floor(evaluator, left, right)).quotient,
        .modulo => if (is_zero(right)) evaluator.fail("integer modulo by zero", .{}) else (try integer.divide_floor(evaluator, left, right)).remainder,
        .divide => unreachable,
    };
}

fn is_zero(value: Value) bool {
    return value == comptime Value.from_small(0);
}

/// The number as a float, or a failure when it is an integer beyond every float.
pub fn to_f64(evaluator: *Evaluator, value: Value) Error!f64 {
    if (value.as(object.Float)) |float| return float.number;
    const number = integer.to_f64_nearest(value);
    if (std.math.isInf(number)) return evaluator.fail("int too large to convert to float", .{});
    return number;
}

fn calculate_floats(evaluator: *Evaluator, comptime operator: Operator, left: Value, right: Value) Error!Value {
    const a = try to_f64(evaluator, left);
    const b = try to_f64(evaluator, right);
    const number = switch (operator) {
        .add => a + b,
        .subtract => a - b,
        .multiply => a * b,
        .divide => if (b == 0) return evaluator.fail("floating-point division by zero", .{}) else a / b,
        .floor_divide => if (b == 0) return evaluator.fail("floored division by zero", .{}) else @floor(a / b),
        .modulo => if (b == 0) return evaluator.fail("floating-point modulo by zero", .{}) else modulo_f64(a, b),
        else => return unknown(evaluator, operator, left, right),
    };
    return evaluator.heap.new_float(number);
}

/// The remainder with the sign of the divisor.
fn modulo_f64(left: f64, right: f64) f64 {
    const remainder = @rem(left, right);
    return if (remainder != 0 and (remainder < 0) != (right < 0)) remainder + right else remainder;
}

// Sequences.

fn join(evaluator: *Evaluator, left: Value, right: Value) Error!?Value {
    const heap = &evaluator.heap;
    switch (left.kind()) {
        .string => return try join_strings(evaluator, left.cast(object.String), right.cast(object.String)),
        .bytes => {
            const first = left.cast(object.Bytes).text();
            const second = right.cast(object.Bytes).text();
            if (first.len + second.len > limits.string_bytes_max) return error.HeapFull;
            const bytes = try heap.create(object.Bytes, first.len + second.len, .{ .len = @intCast(first.len + second.len) });
            join_into(u8, @constCast(bytes.text()), first, second);
            return .from_object(bytes);
        },
        .list => {
            const first = left.cast(object.List).slice();
            const second = right.cast(object.List).slice();
            const list = try list_module.create_with_capacity(heap, first.len + second.len);
            list.len = list.capacity;
            join_into(Value, list.slice(), first, second);
            return .from_object(list);
        },
        .tuple => {
            const first = left.cast(object.Tuple).slice();
            const second = right.cast(object.Tuple).slice();
            const tuple = try heap.new_tuple_buffer(first.len + second.len);
            join_into(Value, tuple.slice(), first, second);
            return .from_object(tuple);
        },
        else => return null,
    }
}

fn join_strings(evaluator: *Evaluator, left: *object.String, right: *object.String) Error!Value {
    if (left.len == 0) return .from_object(right);
    if (right.len == 0) return .from_object(left);
    const string = try evaluator.heap.new_string_buffer(@as(usize, left.len) + right.len);
    join_into(u8, @constCast(string.text()), left.text(), right.text());
    return .from_object(string);
}

fn join_into(comptime Item: type, target: []Item, first: []const Item, second: []const Item) void {
    @memcpy(target[0..first.len], first);
    @memcpy(target[first.len..], second);
}

fn repeat_either(evaluator: *Evaluator, left: Value, right: Value) Error!?Value {
    if (right.kind() == .integer) return repeat(evaluator, left, right);
    if (left.kind() == .integer) return repeat(evaluator, right, left);
    return null;
}

fn repeat(evaluator: *Evaluator, sequence: Value, count: Value) Error!?Value {
    const len = switch (sequence.kind()) {
        .string, .bytes, .list, .tuple => iteration.count(sequence).?,
        else => return null,
    };
    const times: usize = @max(0, integer.to_i64(count) orelse return evaluator.fail_value("repeat count ", count, " too large"));
    const is_text = sequence.is_kind(.string) or sequence.is_kind(.bytes);
    const total = std.math.mul(usize, len, times) catch std.math.maxInt(usize);
    if (times > limits.string_bytes_max and len > 0) return evaluator.fail("repeat count {d} too large", .{times});
    if (total > @as(usize, if (is_text) limits.string_bytes_max else limits.elements_max)) {
        return evaluator.fail("excessive repeat ({d} * {d} elements)", .{ len, times });
    }
    const heap = &evaluator.heap;
    switch (sequence.kind()) {
        .string => {
            const string = try heap.new_string_buffer(total);
            fill(u8, @constCast(string.text()), sequence.cast(object.String).text());
            return .from_object(string);
        },
        .bytes => {
            const bytes = try heap.create(object.Bytes, total, .{ .len = @intCast(total) });
            fill(u8, @constCast(bytes.text()), sequence.cast(object.Bytes).text());
            return .from_object(bytes);
        },
        .list => {
            const list = try list_module.create_with_capacity(heap, total);
            list.len = @intCast(total);
            fill(Value, list.slice(), sequence.cast(object.List).slice());
            return .from_object(list);
        },
        .tuple => {
            const tuple = try heap.new_tuple_buffer(total);
            fill(Value, tuple.slice(), sequence.cast(object.Tuple).slice());
            return .from_object(tuple);
        },
        else => unreachable,
    }
}

fn fill(comptime Item: type, target: []Item, source: []const Item) void {
    if (target.len == 0) return;
    if (source.len == 1) return @memset(target, source[0]);
    // Each copy doubles what is there, so many repeats need few copies.
    @memcpy(target[0..source.len], source);
    var done = source.len;
    while (done < target.len) {
        const more = @min(done, target.len - done);
        @memcpy(target[done..][0..more], target[0..more]);
        done += more;
    }
}

// Dicts and sets.

fn calculate_collections(evaluator: *Evaluator, comptime operator: Operator, left: Value, right: Value) Error!?Value {
    if (left.as(object.Set)) |set| {
        const other = right.as(object.Set) orelse return null;
        return .from_object(switch (operator) {
            .bit_or => try sets.unite(evaluator, set, other),
            .bit_and => try sets.intersect(evaluator, set, other),
            .subtract => try sets.subtract(evaluator, set, other),
            .bit_xor => try sets.exclude(evaluator, set, other),
            else => comptime unreachable,
        });
    }
    if (operator != .bit_or) return null;
    const dict = left.as(object.Dict) orelse return null;
    const other = right.as(object.Dict) orelse return null;
    const result = try evaluator.heap.create(object.Dict, 0, .{});
    try result.table.reserve(&evaluator.heap, dict.table.count + other.table.count);
    try add_entries(evaluator, result, dict);
    try add_entries(evaluator, result, other);
    return .from_object(result);
}

/// Gives the dict the entries of another one.
pub fn add_entries(evaluator: *Evaluator, dict: *object.Dict, other: *const object.Dict) Error!void {
    // A dict that gets its own entries stays as it is.
    for (other.table.all()) |entry| {
        if (entry.key != .unbound) try keys.put_hashed(evaluator, &dict.table, entry.hash, entry.key, entry.value);
    }
}

/// `left ∘= right`. A list, a dict or a set changes in place, and other values give a new one.
pub fn change(evaluator: *Evaluator, comptime operator: Operator, left: Value, right: Value) Error!Value {
    const is_changed = switch (operator) {
        .add => try add_to_list(evaluator, left, right),
        .bit_or => try add_to_dict(evaluator, left, right) or try change_set(evaluator, operator, left, right),
        .bit_and, .bit_xor, .subtract => try change_set(evaluator, operator, left, right),
        else => false,
    };
    return if (is_changed) left else calculate(evaluator, operator, left, right);
}

fn add_to_list(evaluator: *Evaluator, left: Value, right: Value) Error!bool {
    const list = left.as(object.List) orelse return false;
    if (!iteration.is_iterable(right)) return false;
    try list_module.check_mutable(evaluator, list, "apply += to");
    try extend(evaluator, list, right);
    return true;
}

fn add_to_dict(evaluator: *Evaluator, left: Value, right: Value) Error!bool {
    const dict = left.as(object.Dict) orelse return false;
    const other = right.as(object.Dict) orelse return false;
    try subscript.check_mutable(evaluator, dict, "apply |= to");
    try add_entries(evaluator, dict, other);
    return true;
}

fn change_set(evaluator: *Evaluator, comptime operator: Operator, left: Value, right: Value) Error!bool {
    const set = left.as(object.Set) orelse return false;
    if (!right.is_kind(.set)) return false;
    try subscript.check_mutable(evaluator, set, "apply " ++ comptime operator.text() ++ "= to");
    const result = (try calculate_collections(evaluator, operator, left, right)).?;
    set.table = result.cast(object.Set).table;
    return true;
}

/// Adds every element of the iterable to the list.
pub fn extend(evaluator: *Evaluator, list: *object.List, iterable: Value) Error!void {
    if (iteration.slice_of(iterable)) |items| return list_module.extend(&evaluator.heap, list, items);
    var iterator: iteration.Iterator = try .init(evaluator, iterable, "extend");
    defer iterator.end();
    while (try iterator.next()) |element| try list_module.append(&evaluator.heap, list, element);
}

// Unary operators.

pub fn negate(evaluator: *Evaluator, value: Value) Error!Value {
    if (value.kind() == .integer) return integer.negate(evaluator, value);
    if (value.as(object.Float)) |float| return evaluator.heap.new_float(-float.number);
    return evaluator.fail("unknown unary op: - {s}", .{value.type_name()});
}

pub fn plus(evaluator: *Evaluator, value: Value) Error!Value {
    if (is_number(value.kind())) return value;
    return evaluator.fail("unknown unary op: + {s}", .{value.type_name()});
}

pub fn invert(evaluator: *Evaluator, value: Value) Error!Value {
    if (value.kind() == .integer) return integer.invert(evaluator, value);
    return evaluator.fail("unknown unary op: ~ {s}", .{value.type_name()});
}
