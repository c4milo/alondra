//! `==`, `<` and `in` between any two values.
const std = @import("std");
const evaluator_module = @import("../run/evaluator.zig");
const integer = @import("integer.zig");
const keys = @import("keys.zig");
const limits = @import("../limits.zig");
const object = @import("object.zig");
const search = @import("search.zig");
const table_module = @import("table.zig");
const table_scan = @import("table_scan.zig");
const value_module = @import("value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Order = std.math.Order;
const Table = table_module.Table;
const Value = value_module.Value;

/// The bytes of two texts that a comparison reads before it counts them.
const block_bytes = 512;

pub inline fn is_equal(evaluator: *Evaluator, left: Value, right: Value) Error!bool {
    if (left == right) return true;
    if (Value.are_small(left, right)) return false;
    return is_equal_other(evaluator, left, right, 0);
}

fn is_equal_other(evaluator: *Evaluator, left: Value, right: Value, depth: usize) Error!bool {
    if (left == right) return true;
    const left_kind = left.kind();
    const right_kind = right.kind();
    if (left_kind != right_kind) return is_number_equal(evaluator, left, right, left_kind, right_kind);
    if (depth == limits.value_depth_max) return too_deep(evaluator);
    return switch (left_kind) {
        .integer => try order_integers(evaluator, left, right) == .eq,
        .float => order_f64(left.cast(object.Float).number, right.cast(object.Float).number) == .eq,
        .string => is_string_equal(evaluator, left.cast(object.String), right.cast(object.String)),
        .bytes => is_text_equal(evaluator, left.cast(object.Bytes).text(), right.cast(object.Bytes).text()),
        .list => is_slice_equal(evaluator, left.cast(object.List).slice(), right.cast(object.List).slice(), depth),
        .tuple => is_slice_equal(evaluator, left.cast(object.Tuple).slice(), right.cast(object.Tuple).slice(), depth),
        .dict => is_dict_equal(evaluator, &left.cast(object.Dict).table, &right.cast(object.Dict).table, depth),
        .set => is_set_equal(evaluator, &left.cast(object.Set).table, &right.cast(object.Set).table),
        .range => is_range_equal(left.cast(object.Range), right.cast(object.Range)),
        .structure => is_structure_equal(evaluator, left.cast(object.Structure), right.cast(object.Structure), depth),
        .native => left.cast(object.Native).pointer == right.cast(object.Native).pointer,
        .handle => left.cast(object.Handle).is_equal(right.cast(object.Handle)),
        // `None` and the booleans are equal only when their words are, and a function only to itself.
        .none, .boolean, .function, .builtin, .bound_method, .string_view, .cell => false,
    };
}

/// The values nest too deep, or one holds itself.
fn too_deep(evaluator: *Evaluator) Error {
    return evaluator.fail("comparison exceeded maximum recursion depth", .{});
}

fn is_number_equal(evaluator: *Evaluator, left: Value, right: Value, left_kind: object.Kind, right_kind: object.Kind) Error!bool {
    if (left_kind == .integer and right_kind == .float) return try order_integer_float(evaluator, left, right.cast(object.Float).number) == .eq;
    if (left_kind == .float and right_kind == .integer) return try order_integer_float(evaluator, right, left.cast(object.Float).number) == .eq;
    return false;
}

/// A large integer can have hundreds of limbs, so a comparison of two takes a step.
inline fn order_integers(evaluator: *Evaluator, left: Value, right: Value) Error!Order {
    if (!Value.are_small(left, right)) try evaluator.spend(1);
    return integer.order(left, right);
}

fn is_string_equal(evaluator: *Evaluator, left: *object.String, right: *object.String) Error!bool {
    if (left.len != right.len) return false;
    // Different hashes mean different texts. A hash of zero is not known yet, and to compute it costs more than
    // to compare the texts.
    const left_hash = @atomicLoad(u32, &left.hash, .monotonic);
    const right_hash = @atomicLoad(u32, &right.hash, .monotonic);
    if (left_hash != right_hash and left_hash != 0 and right_hash != 0) return false;
    return is_text_equal(evaluator, left.text(), right.text());
}

/// Most texts that differ do so near the start, so this counts only the blocks that it reads.
fn is_text_equal(evaluator: *Evaluator, left: []const u8, right: []const u8) Error!bool {
    if (left.len != right.len) return false;
    const at = if (left.len > block_bytes) try skip_equal_blocks(evaluator, left, right) else 0;
    const end = @min(at + block_bytes, left.len);
    return std.mem.eql(u8, left[at..end], right[at..end]);
}

/// The start of the first block that differs, or of the last block when all blocks before it are equal.
fn skip_equal_blocks(evaluator: *Evaluator, left: []const u8, right: []const u8) Error!usize {
    const shared = @min(left.len, right.len);
    var at: usize = 0;
    while (shared - at > block_bytes) : (at += block_bytes) {
        if (!std.mem.eql(u8, left[at..][0..block_bytes], right[at..][0..block_bytes])) break;
        try evaluator.spend_bytes(block_bytes);
    }
    return at;
}

fn is_slice_equal(evaluator: *Evaluator, left: []const Value, right: []const Value, depth: usize) Error!bool {
    if (left.len != right.len) return false;
    // A list can hold the same list many times, so a comparison can read far more elements than the heap has.
    try evaluator.spend(left.len);
    for (left, right) |a, b| {
        if (!try is_equal_other(evaluator, a, b, depth + 1)) return false;
    }
    return true;
}

fn is_dict_equal(evaluator: *Evaluator, left: *const Table, right: *const Table, depth: usize) Error!bool {
    if (left.count != right.count) return false;
    try table_scan.spend_entries(evaluator, left);
    for (left.all(), 0..) |*entry, i| {
        if (entry.key == .unbound) continue;
        const position = try find_near(evaluator, right, entry, i) orelse return false;
        if (!try is_equal_other(evaluator, entry.value, right.entries[position].value, depth + 1)) return false;
    }
    return true;
}

fn is_set_equal(evaluator: *Evaluator, left: *const Table, right: *const Table) Error!bool {
    if (left.count != right.count) return false;
    try table_scan.spend_entries(evaluator, left);
    for (left.all(), 0..) |*entry, i| {
        if (entry.key == .unbound) continue;
        if (try find_near(evaluator, right, entry, i) == null) return false;
    }
    return true;
}

/// The position of the entry's key in another table. Two equal tables usually have the same order, so this
/// looks at the same position first.
inline fn find_near(evaluator: *Evaluator, table: *const Table, entry: *const table_module.Entry, near: usize) Error!?u32 {
    if (near < table.len and table.entries[near].key == entry.key) return @intCast(near);
    return keys.find(evaluator, table, entry.hash, entry.key);
}

fn is_range_equal(left: *const object.Range, right: *const object.Range) bool {
    if (left.len != right.len) return false;
    if (left.len == 0) return true;
    return left.start == right.start and (left.len == 1 or left.step == right.step);
}

fn is_structure_equal(evaluator: *Evaluator, left: *const object.Structure, right: *const object.Structure, depth: usize) Error!bool {
    if (left.record != right.record) return false;
    return try is_slice_equal(evaluator, left.names(), right.names(), depth) and
        try is_slice_equal(evaluator, left.values(), right.values(), depth);
}

/// The order of two texts by their bytes. This counts the bytes that are equal.
pub inline fn order_text(evaluator: *Evaluator, left: []const u8, right: []const u8) Error!Order {
    if (@min(left.len, right.len) <= block_bytes) return order_block(left, right);
    const at = try skip_equal_blocks(evaluator, left, right);
    return order_block(left[at..], right[at..]);
}

/// The order of two texts that differ in their first block, or end there.
fn order_block(left: []const u8, right: []const u8) Order {
    const shared = @min(left.len, right.len);
    var at: usize = 0;
    // Eight bytes, read as a big-endian number, have the order of that number.
    while (at + 8 <= shared) : (at += 8) {
        const first = std.mem.readInt(u64, left[at..][0..8], .big);
        const second = std.mem.readInt(u64, right[at..][0..8], .big);
        if (first != second) return std.math.order(first, second);
    }
    for (left[at..shared], right[at..shared]) |first, second| {
        if (first != second) return std.math.order(first, second);
    }
    return std.math.order(left.len, right.len);
}

test "texts have the order of their bytes" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 10 });
    defer evaluator.deinit(std.testing.allocator);
    const texts = [_][]const u8{ "", "a", "a" ** 600, "a" ** 1024, "a" ** 1024 ++ "b", "a" ** 600 ++ "b", "ab", "abcdefgh", "abcdefghi", "abcdefgi", "b", "\xff" };
    for (texts, 0..) |left, i| {
        for (texts, 0..) |right, j| try std.testing.expectEqual(std.math.order(i, j), order_text(&evaluator, left, right));
    }
}

/// The order of two floats. Every NaN equals every other one, and is greater than each number.
pub fn order_f64(left: f64, right: f64) Order {
    if (left < right) return .lt;
    if (left > right) return .gt;
    if (left == right) return .eq;
    return std.math.order(@intFromBool(std.math.isNan(left)), @intFromBool(std.math.isNan(right)));
}

/// The comparisons that need an order.
pub const Operator = enum {
    less,
    less_or_equal,
    greater,
    greater_or_equal,

    pub fn text(operator: Operator) []const u8 {
        return switch (operator) {
            .less => "<",
            .less_or_equal => "<=",
            .greater => ">",
            .greater_or_equal => ">=",
        };
    }

    pub inline fn holds(operator: Operator, found: Order) bool {
        return switch (operator) {
            .less => found == .lt,
            .less_or_equal => found != .gt,
            .greater => found == .gt,
            .greater_or_equal => found != .lt,
        };
    }
};

/// `left < right` and its siblings, or a failure when values of their types have no order.
pub fn compare(evaluator: *Evaluator, operator: Operator, left: Value, right: Value) Error!bool {
    if (Value.are_small(left, right)) return operator.holds(std.math.order(left.small(), right.small()));
    return operator.holds(try order_other(evaluator, operator, left, right, 0));
}

fn order_other(evaluator: *Evaluator, operator: Operator, left: Value, right: Value, depth: usize) Error!Order {
    const left_kind = left.kind();
    const right_kind = right.kind();
    if (left_kind != right_kind) return order_numbers(evaluator, operator, left, right);
    if (depth == limits.value_depth_max) return too_deep(evaluator);
    return switch (left_kind) {
        .integer => order_integers(evaluator, left, right),
        .float => order_f64(left.cast(object.Float).number, right.cast(object.Float).number),
        .string => order_text(evaluator, left.cast(object.String).text(), right.cast(object.String).text()),
        .bytes => order_text(evaluator, left.cast(object.Bytes).text(), right.cast(object.Bytes).text()),
        .boolean => std.math.order(@intFromBool(left == .true), @intFromBool(right == .true)),
        .list => order_slices(evaluator, operator, left.cast(object.List).slice(), right.cast(object.List).slice(), depth),
        .tuple => order_slices(evaluator, operator, left.cast(object.Tuple).slice(), right.cast(object.Tuple).slice(), depth),
        else => no_order(evaluator, operator, left, right),
    };
}

fn order_numbers(evaluator: *Evaluator, operator: Operator, left: Value, right: Value) Error!Order {
    const left_kind = left.kind();
    const right_kind = right.kind();
    if (left_kind == .integer and right_kind == .float) return order_integer_float(evaluator, left, right.cast(object.Float).number);
    if (left_kind == .float and right_kind == .integer) return (try order_integer_float(evaluator, right, left.cast(object.Float).number)).invert();
    return no_order(evaluator, operator, left, right);
}

fn order_integer_float(evaluator: *Evaluator, left: Value, right: f64) Error!Order {
    if (!left.is_small()) try evaluator.spend(1);
    return if (std.math.isNan(right)) .lt else integer.order_f64(left, right);
}

fn no_order(evaluator: *Evaluator, operator: Operator, left: Value, right: Value) Error {
    return evaluator.fail("{s} {s} {s} not implemented", .{ left.type_name(), operator.text(), right.type_name() });
}

fn order_slices(evaluator: *Evaluator, operator: Operator, left: []const Value, right: []const Value, depth: usize) Error!Order {
    const shared = @min(left.len, right.len);
    try evaluator.spend(shared);
    for (left[0..shared], right[0..shared]) |a, b| {
        if (try is_equal_other(evaluator, a, b, depth + 1)) continue;
        return order_other(evaluator, operator, a, b, depth + 1);
    }
    return std.math.order(left.len, right.len);
}

/// `item in container`.
pub fn contains(evaluator: *Evaluator, container: Value, item: Value) Error!bool {
    if (!container.is_object()) return no_membership(evaluator, container, item);
    return switch (container.header().kind) {
        .list => try find_in_slice(evaluator, container.cast(object.List).slice(), item) != null,
        .tuple => try find_in_slice(evaluator, container.cast(object.Tuple).slice(), item) != null,
        .dict => try keys.get(evaluator, &container.cast(object.Dict).table, item) != null,
        .set => try keys.get(evaluator, &container.cast(object.Set).table, item) != null,
        .string => in_string(evaluator, container.cast(object.String).text(), item),
        .bytes => in_bytes(evaluator, container.cast(object.Bytes).text(), item),
        .range => in_range(evaluator, container.cast(object.Range), item),
        else => no_membership(evaluator, container, item),
    };
}

fn no_membership(evaluator: *Evaluator, container: Value, item: Value) Error {
    return evaluator.fail("unknown binary op: {s} in {s}", .{ item.type_name(), container.type_name() });
}

/// The index of the first element that equals `item`, or null.
pub fn find_in_slice(evaluator: *Evaluator, items: []const Value, item: Value) Error!?usize {
    try evaluator.spend(items.len);
    for (items, 0..) |other, index| {
        if (try is_equal(evaluator, other, item)) return index;
    }
    return null;
}

fn in_string(evaluator: *Evaluator, text: []const u8, item: Value) Error!bool {
    const string = item.as(object.String) orelse
        return evaluator.fail("'in <string>' requires string as left operand, not {s}", .{item.type_name()});
    return try search.find(evaluator, text, string.text()) != null;
}

fn in_bytes(evaluator: *Evaluator, text: []const u8, item: Value) Error!bool {
    if (item.as(object.Bytes)) |bytes| return try search.find(evaluator, text, bytes.text()) != null;
    if (item.kind() != .integer) {
        return evaluator.fail("'in bytes' requires bytes or int as left operand, not {s}", .{item.type_name()});
    }
    const number = integer.to_i64(item) orelse -1;
    if (number < 0 or number > 255) return evaluator.fail_value("int in bytes: ", item, " out of range");
    return std.mem.findScalar(u8, text, @intCast(number)) != null;
}

fn in_range(evaluator: *Evaluator, range: *const object.Range, item: Value) Error!bool {
    if (item.as(object.Float)) |float| {
        const small = integer.small_from_f64(float.number) orelse return false;
        return in_range(evaluator, range, small);
    }
    if (item.kind() != .integer) return evaluator.fail("'in <range>' requires integer as left operand, not {s}", .{item.type_name()});
    const number = integer.to_i64(item) orelse return false;
    if (range.len == 0) return false;
    const last = range.at(range.len - 1);
    if (number < @min(range.start, last) or number > @max(range.start, last)) return false;
    return @mod(@as(i128, number) - range.start, range.step) == 0;
}
