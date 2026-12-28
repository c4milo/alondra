//! What the operators and the loops do with types, as `run/operators.zig` and `run/subscript.zig` do with values.
//! Each function takes types that are no unions, and returns null when a value of that type always fails.
const std = @import("std");
const ast = @import("../syntax/ast.zig");
const heap_module = @import("../value/heap.zig");
const relations = @import("relations.zig");
const type_module = @import("type.zig");

const Error = heap_module.Heap.Error;
const Heap = heap_module.Heap;
const Type = type_module.Type;

/// The type of `left ∘ right`, or null when it always fails. With `is_strict`, it is also null when some values of the
/// two types fail, and each type of a new union must be right.
pub fn calculate(heap: *Heap, operator: ast.Operator, left_type: Type, right_type: Type, is_strict: bool) Error!?Type {
    const left = plain(left_type);
    const right = plain(right_type);
    // A comparison gives a Boolean whatever the types are, when it does not fail.
    if (operator.is_comparison()) return if (can_compare(operator, left, right, is_strict)) .boolean else null;
    if (is_open(left) or is_open(right)) return .any;
    if (is_number(left) and is_number(right)) return calculate_numbers(operator, left, right);
    if (left == .set and right == .set) return calculate_sets(heap, operator, left, right, is_strict);
    return switch (operator) {
        .add => add(heap, left, right, is_strict),
        .multiply => try repeat(heap, left, right, is_strict) orelse try repeat(heap, right, left, is_strict),
        .modulo => if (left == .string) .string else null,
        .bit_or => join_dicts(heap, left, right, is_strict),
        else => null,
    };
}

fn can_compare(operator: ast.Operator, left: Type, right: Type, is_strict: bool) bool {
    return switch (operator) {
        .equal, .not_equal => true,
        // The characters of a string can go through a loop, and `in` does not take them.
        .in, .not_in => can_contain(right, left) and !(is_strict and right == .iterable),
        else => is_ordered(left, right) and (!is_strict or have_ordered_items(left, right)),
    };
}

/// `left ∘= right`, which also adds any iterable to a list.
pub fn change(heap: *Heap, operator: ast.Operator, left: Type, right: Type, is_strict: bool) Error!?Type {
    if (operator == .add and left == .list) {
        const item = try item_of(heap, right, is_strict) orelse return null;
        return try relations.collection(heap, .list, try relations.join(heap, left.list.*, item, is_strict));
    }
    return calculate(heap, operator, left, right, is_strict);
}

/// The type without what no operator looks at.
fn plain(self: Type) Type {
    return if (self == .choice) .string else self;
}

/// Whether the checker does not know what the value can do.
pub fn is_open(self: Type) bool {
    return self == .any or self == .never;
}

fn is_number(self: Type) bool {
    return self == .integer or self == .float;
}

fn calculate_numbers(operator: ast.Operator, left: Type, right: Type) ?Type {
    const is_float = left == .float or right == .float;
    return switch (operator) {
        .divide => .float,
        .add, .subtract, .multiply, .floor_divide, .modulo => if (is_float) .float else .integer,
        else => if (is_float) null else .integer,
    };
}

fn add(heap: *Heap, left: Type, right: Type, is_strict: bool) Error!?Type {
    if ((left == .string or left == .bytes) and std.meta.activeTag(left) == right) return left;
    if (left == .list and right == .list) {
        return try relations.collection(heap, .list, try relations.join(heap, left.list.*, right.list.*, is_strict));
    }
    if (left == .tuple and right == .tuple) {
        const items = try heap.allocate_array(Type, left.tuple.len + right.tuple.len);
        @memcpy(items[0..left.tuple.len], left.tuple);
        @memcpy(items[left.tuple.len..], right.tuple);
        return type_module.bounded(.{ .tuple = items });
    }
    if (!is_tuple(left) or !is_tuple(right)) return null;
    const first = (try item_of(heap, left, is_strict)).?;
    const second = (try item_of(heap, right, is_strict)).?;
    return try relations.collection(heap, .sequence, try relations.join(heap, first, second, is_strict));
}

fn is_tuple(self: Type) bool {
    return self == .tuple or self == .sequence;
}

fn repeat(heap: *Heap, sequence: Type, count: Type, is_strict: bool) Error!?Type {
    if (count != .integer) return null;
    return switch (sequence) {
        .string, .bytes, .list, .sequence => sequence,
        .tuple => try relations.collection(heap, .sequence, (try item_of(heap, sequence, is_strict)).?),
        else => null,
    };
}

fn calculate_sets(heap: *Heap, operator: ast.Operator, left: Type, right: Type, is_strict: bool) Error!?Type {
    return switch (operator) {
        .subtract, .bit_and => left,
        .bit_or, .bit_xor => try relations.collection(heap, .set, try relations.join(heap, left.set.*, right.set.*, is_strict)),
        else => null,
    };
}

fn join_dicts(heap: *Heap, left: Type, right: Type, is_strict: bool) Error!?Type {
    if (left != .dict or right != .dict) return null;
    const key = try relations.join(heap, left.dict.key, right.dict.key, is_strict);
    return try relations.dict(heap, key, try relations.join(heap, left.dict.value, right.dict.value, is_strict));
}

fn is_ordered(left: Type, right: Type) bool {
    if (is_open(left) or is_open(right) or is_number(left) and is_number(right)) return true;
    if (is_tuple(left) and is_tuple(right)) return true;
    return switch (left) {
        .boolean, .string, .bytes, .list => std.meta.activeTag(left) == right,
        else => false,
    };
}

/// Whether the elements of two lists or of two tuples have an order too.
fn have_ordered_items(left: Type, right: Type) bool {
    const left_items = items_of(&left);
    const right_items = items_of(&right);
    if (left == .tuple and right == .tuple) {
        const len = @min(left_items.len, right_items.len);
        return for (left_items[0..len], right_items[0..len]) |a, b| {
            if (!are_ordered(a, b)) break false;
        } else true;
    }
    for (left_items) |a| {
        for (right_items) |b| if (!are_ordered(a, b)) return false;
    }
    return true;
}

fn items_of(self: *const Type) []const Type {
    return switch (self.*) {
        .list, .sequence => |item| item[0..1],
        .tuple => |items| items,
        else => &.{},
    };
}

fn are_ordered(left: Type, right: Type) bool {
    for (left.members()) |a| {
        for (right.members()) |b| if (!is_ordered(plain(a), plain(b)) or !have_ordered_items(a, b)) return false;
    }
    return true;
}

fn can_contain(container: Type, item: Type) bool {
    return switch (container) {
        .any, .never, .list, .set, .sequence, .tuple, .dict, .iterable => true,
        .string => item == .string or is_open(item),
        .bytes => item == .bytes or item == .integer or is_open(item),
        .range => item == .integer or item == .float or is_open(item),
        else => false,
    };
}

/// The type of the elements that a loop goes through.
pub fn item_of(heap: *Heap, self: Type, is_strict: bool) Error!?Type {
    return switch (self) {
        .any, .never => .any,
        .list, .set, .iterable, .sequence => |item| item.*,
        .dict => |entry| entry.key,
        .range => .integer,
        .tuple => |items| blk: {
            var joined: Type = .never;
            for (items) |item| joined = try relations.join(heap, joined, item, is_strict);
            break :blk joined;
        },
        else => null,
    };
}

/// `object[index]`. `place` is the value of the index when the source has it as a literal.
pub fn element_of(heap: *Heap, object: Type, index: Type, place: ?i64, is_strict: bool) Error!?Type {
    if (object == .dict) return if (relations.fits(index, object.dict.key)) object.dict.value else null;
    if (is_open(object)) return .any;
    // A union with an integer in it was split before.
    if (index != .integer and !is_open(index)) return null;
    return switch (object) {
        .string, .choice => .string,
        .bytes, .range => .integer,
        // A set has no first element.
        .iterable => |item| if (is_strict) null else item.*,
        .list, .sequence => |item| item.*,
        .tuple => |items| if (place) |known| item_at(items, known) else try item_of(heap, object, is_strict),
        else => null,
    };
}

/// A negative place counts from the end.
fn item_at(items: []const Type, place: i64) ?Type {
    const len: i64 = @intCast(items.len);
    const position = if (place < 0) place +| len else place;
    return if (position < 0 or position >= len) null else items[@intCast(position)];
}

/// `object[a:b]`
pub fn slice_of(heap: *Heap, object: Type, is_strict: bool) Error!?Type {
    return switch (object) {
        .any, .never => .any,
        .choice => .string,
        .list, .string, .bytes, .range, .sequence => object,
        .tuple => try relations.collection(heap, .sequence, (try item_of(heap, object, is_strict)).?),
        else => null,
    };
}

test "operators have the types of their results" {
    var memory: [4096]u8 align(Heap.block_alignment) = undefined;
    var heap: Heap = .init(&memory);
    try std.testing.expectEqual(Type.float, (try calculate(&heap, .divide, .integer, .integer, true)).?);
    try std.testing.expectEqual(Type.string, (try calculate(&heap, .modulo, .string, .integer, true)).?);
    try std.testing.expect(try calculate(&heap, .add, .string, .integer, true) == null);
    try std.testing.expect(try calculate(&heap, .bit_or, .float, .integer, true) == null);
    try std.testing.expect(try calculate(&heap, .less, .none, .integer, true) == null);
    const pair: Type = .{ .tuple = &.{ .integer, .string } };
    try std.testing.expectEqual(Type.string, (try element_of(&heap, pair, .integer, -1, true)).?);
    try std.testing.expect(try element_of(&heap, pair, .integer, 2, true) == null);
}
