//! One Starlark value in 64 bits. An integer of up to 63 bits, `None`, `True` and `False` lie in the word
//! itself. Every other value is a pointer to an object in the heap.
//!
//! | Low bits | Meaning |
//! | --- | --- |
//! | `1` | An integer, in the 63 bits above |
//! | `000` | A pointer to an object, which lies on 8 bytes. All zeros is a variable without a value |
//! | `010` | `None`, `False` or `True` |
const std = @import("std");
const integer = @import("integer.zig");
const object = @import("object.zig");

const Kind = object.Kind;

pub const Value = enum(u64) {
    /// A variable that no statement has set. No expression gives it.
    unbound = 0,
    none = 0x02,
    false = 0x0a,
    true = 0x12,
    _,

    pub const small_max: i64 = std.math.maxInt(i63);
    pub const small_min: i64 = std.math.minInt(i63);

    pub inline fn from_bool(is_true: bool) Value {
        return if (is_true) .true else .false;
    }

    /// The integer must fit in 63 bits. `integer.from_i64` takes any.
    pub inline fn from_small(number: i64) Value {
        std.debug.assert(number >= small_min and number <= small_max);
        return @enumFromInt((@as(u64, @bitCast(number)) << 1) | 1);
    }

    pub inline fn from_object(pointer: anytype) Value {
        return @enumFromInt(@intFromPtr(pointer));
    }

    pub inline fn bits(value: Value) u64 {
        return @intFromEnum(value);
    }

    pub inline fn is_small(value: Value) bool {
        return value.bits() & 1 == 1;
    }

    /// Whether both are integers in the word.
    pub inline fn are_small(left: Value, right: Value) bool {
        return left.bits() & right.bits() & 1 == 1;
    }

    pub inline fn small(value: Value) i64 {
        std.debug.assert(value.is_small());
        return @as(i64, @bitCast(value.bits())) >> 1;
    }

    /// The integer, or null for another value and for an integer of more than 64 bits.
    pub fn to_i64(value: Value) ?i64 {
        return if (value.kind() == .integer) integer.to_i64(value) else null;
    }

    /// The text of a string, or null for another value.
    pub fn text(value: Value) ?[]const u8 {
        return if (value.as(object.String)) |string| string.text() else null;
    }

    pub inline fn is_object(value: Value) bool {
        return value.bits() & 7 == 0 and value != .unbound;
    }

    pub inline fn is_bool(value: Value) bool {
        return value == .true or value == .false;
    }

    pub inline fn header(value: Value) *object.Header {
        std.debug.assert(value.is_object());
        return @ptrFromInt(value.bits());
    }

    pub inline fn kind(value: Value) Kind {
        if (value.is_small()) return .integer;
        if (value.is_object()) return value.header().kind;
        return if (value == .none) .none else .boolean;
    }

    pub inline fn is_kind(value: Value, wanted: Kind) bool {
        return value.is_object() and value.header().kind == wanted;
    }

    /// The object of type `Object`, or null when the value is another one.
    pub inline fn as(value: Value, comptime Object: type) ?*Object {
        if (!value.is_kind(Object.object_kind)) return null;
        return @ptrFromInt(value.bits());
    }

    /// The object of a value whose kind the caller has checked.
    pub inline fn cast(value: Value, comptime Object: type) *Object {
        std.debug.assert(value.is_kind(Object.object_kind));
        return @ptrFromInt(value.bits());
    }

    /// The name that `type(value)` gives.
    pub fn type_name(value: Value) []const u8 {
        if (value.as(object.Native)) |native| return native.interface.type_name;
        if (value.as(object.Handle)) |handle| return handle.type.name;
        if (value.as(object.StringView)) |view| return view.type_name();
        if (value.as(object.Structure)) |structure| if (structure.record) |record| return record.name;
        return value.kind().type_name();
    }

    /// What `bool(value)` gives.
    pub fn is_truthy(value: Value) bool {
        if (value.is_small()) return value != comptime from_small(0);
        if (!value.is_object()) return value == .true;
        return switch (value.header().kind) {
            .string => value.cast(object.String).len != 0,
            .bytes => value.cast(object.Bytes).len != 0,
            .list => value.cast(object.List).len != 0,
            .tuple => value.cast(object.Tuple).len != 0,
            .dict => value.cast(object.Dict).table.count != 0,
            .set => value.cast(object.Set).table.count != 0,
            .range => value.cast(object.Range).len != 0,
            .float => value.cast(object.Float).number != 0,
            else => true,
        };
    }
};

test "the words of small integers and constants" {
    try std.testing.expectEqual(@as(i64, -5), Value.from_small(-5).small());
    try std.testing.expectEqual(Value.small_max, Value.from_small(Value.small_max).small());
    try std.testing.expectEqual(Value.small_min, Value.from_small(Value.small_min).small());
    try std.testing.expect(!Value.none.is_small() and !Value.none.is_object());
    try std.testing.expect(!Value.unbound.is_object());
    try std.testing.expectEqual(Kind.boolean, Value.false.kind());
    try std.testing.expect(!Value.are_small(.from_small(1), .none));
    try std.testing.expect(!Value.from_small(0).is_truthy() and Value.from_small(-1).is_truthy());
}
