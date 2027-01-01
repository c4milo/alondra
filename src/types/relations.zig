//! How two types relate: whether a value of one can stand where the other is wanted, and the type that covers
//! both.
const std = @import("std");
const heap_module = @import("../value/heap.zig");
const limits = @import("../limits.zig");
const type_module = @import("type.zig");

const Heap = heap_module.Heap;
const Type = type_module.Type;

pub fn is_equal(left: Type, right: Type) bool {
    if (std.meta.activeTag(left) != right) return false;
    return switch (left) {
        inline .list, .set, .iterable, .sequence => |item, tag| is_equal(item.*, @field(right, @tagName(tag)).*),
        .tuple => |items| are_equal(items, right.tuple),
        .dict => |entry| is_equal(entry.key, right.dict.key) and is_equal(entry.value, right.dict.value),
        .function => |signature| signature == right.function,
        .record => |record| record == right.record or is_same_shape(record, right.record),
        .choice => |choice| choice == right.choice,
        .handle => |handle| handle == right.handle,
        .one_of => |found| found.is_certain == right.one_of.is_certain and are_equal(found.members, right.one_of.members),
        .placeholder => |placeholder| placeholder == right.placeholder,
        else => true,
    };
}

fn are_equal(left: []const Type, right: []const Type) bool {
    if (left.len != right.len) return false;
    for (left, right) |a, b| {
        if (!is_equal(a, b)) return false;
    }
    return true;
}

fn is_same_shape(left: *const type_module.Record, right: *const type_module.Record) bool {
    if (!left.is_inferred or !right.is_inferred or left.fields.len != right.fields.len) return false;
    for (left.fields, right.fields) |a, b| {
        if (!std.mem.eql(u8, a.name, b.name) or !is_equal(a.type, b.type)) return false;
    }
    return true;
}

/// Whether a value of the type `given` can stand where `wanted` is expected. Of an uncertain union, one member
/// is enough. A `list[int]` fits `list[int | None]`, although the receiver could then add a `None` to it. The type
/// checkers of Python refuse this.
pub fn fits(given: Type, wanted: Type) bool {
    if (given == .any or given == .never or wanted == .any) return true;
    if (given == .placeholder or wanted == .placeholder) return true;
    if (given == .one_of) return fits_union(given.one_of, wanted);
    if (wanted == .one_of) return for (wanted.one_of.members) |member| {
        if (fits(given, member)) break true;
    } else false;
    return switch (wanted) {
        .list, .set, .dict, .sequence, .tuple, .iterable => fits_collection(given, wanted),
        .callable, .function => fits_function(given, wanted),
        .structure, .record => fits_structure(given, wanted),
        .choice, .string => fits_text(given, wanted),
        .handle => is_equal(given, wanted),
        else => std.meta.activeTag(given) == wanted,
    };
}

fn fits_collection(given: Type, wanted: Type) bool {
    return switch (wanted) {
        .list => |item| given == .list and fits(given.list.*, item.*),
        .set => |item| given == .set and fits(given.set.*, item.*),
        .dict => |entry| given == .dict and fits(given.dict.key, entry.key) and fits(given.dict.value, entry.value),
        .sequence => |item| fits_sequence(given, item.*),
        .tuple => |items| fits_tuple(given, items),
        .iterable => |item| fits_iterable(given, item.*),
        else => unreachable,
    };
}

fn fits_function(given: Type, wanted: Type) bool {
    if (given == .callable) return true;
    return given == .function and (wanted == .callable or fits_signature(given.function, wanted.function));
}

fn fits_structure(given: Type, wanted: Type) bool {
    if (given == .structure) return true;
    return given == .record and (wanted == .structure or is_equal(given, wanted));
}

/// A string that no literal gives fits an enum of the host, which checks it when it reads the value.
fn fits_text(given: Type, wanted: Type) bool {
    if (given == .choice and wanted == .choice) return given.choice == wanted.choice;
    return given == .string or given == .choice;
}

fn fits_union(given: *const type_module.Union, wanted: Type) bool {
    for (given.members) |member| {
        if (fits(member, wanted) != given.is_certain) return !given.is_certain;
    }
    return given.is_certain;
}

fn fits_sequence(given: Type, item: Type) bool {
    if (given == .sequence) return fits(given.sequence.*, item);
    return given == .tuple and all_fit(given.tuple, item);
}

fn fits_tuple(given: Type, items: []const Type) bool {
    // The length of the tuple is not known, so only its elements can be wrong.
    if (given == .sequence) return for (items) |item| {
        if (!fits(given.sequence.*, item)) break false;
    } else true;
    if (given != .tuple or given.tuple.len != items.len) return false;
    for (given.tuple, items) |member, item| {
        if (!fits(member, item)) return false;
    }
    return true;
}

fn fits_iterable(given: Type, item: Type) bool {
    return switch (given) {
        .list, .set, .iterable, .sequence => |found| fits(found.*, item),
        .dict => |entry| fits(entry.key, item),
        .tuple => |items| all_fit(items, item),
        .range => fits(.integer, item),
        else => false,
    };
}

fn all_fit(items: []const Type, wanted: Type) bool {
    for (items) |item| {
        if (!fits(item, wanted)) return false;
    }
    return true;
}

/// Whether a caller that knows only `wanted` can call the function `given`. An annotation of a function lists
/// positional arguments, so those are what the function must take.
fn fits_signature(given: *const type_module.Signature, wanted: *const type_module.Signature) bool {
    if (given == wanted) return true;
    const rest = given.find_kind(.rest);
    var next: usize = 0;
    for (wanted.parameters) |argument| {
        const parameter = if (next < given.parameters.len and is_positional(given.parameters[next])) &given.parameters[next] else rest orelse return false;
        next += 1;
        if (!fits(argument.type, parameter.type)) return false;
    }
    for (given.parameters[@min(next, given.parameters.len)..]) |parameter| {
        if (parameter.is_required) return false;
    }
    return fits(given.result, wanted.result);
}

pub fn is_positional(parameter: type_module.Parameter) bool {
    return parameter.kind == .positional or parameter.kind == .plain;
}

/// The type of a value that has one type or the other. `is_certain` tells what a new union is. A new union with more
/// than `limits.union_members_max` types is `any`.
pub fn join(heap: *Heap, left: Type, right: Type, is_certain: bool) Heap.Error!Type {
    return join_up_to(heap, left, right, is_certain, limits.union_members_max);
}

/// The union that an annotation writes, of any length.
pub fn join_written(heap: *Heap, left: Type, right: Type) Heap.Error!Type {
    return join_up_to(heap, left, right, true, limits.type_parts_max);
}

fn join_up_to(heap: *Heap, left: Type, right: Type, is_certain: bool, count_max: usize) Heap.Error!Type {
    if (left == .any or right == .any) return .any;
    if (left == .never) return right;
    if (right == .never) return left;
    if (has_all(left, right.members())) return left;
    if (has_all(right, left.members())) return right;
    var count = left.members().len;
    for (right.members()) |member| count += @intFromBool(!has(left, member));
    if (count > count_max) return .any;
    const members = try heap.allocate_array(Type, count);
    @memcpy(members[0..left.members().len], left.members());
    var next = left.members().len;
    for (right.members()) |member| {
        if (has(left, member)) continue;
        members[next] = member;
        next += 1;
    }
    const made = try heap.create(type_module.Union, 0, .{ .members = members, .is_certain = is_certain });
    return type_module.bounded(.{ .one_of = made });
}

fn has_all(self: Type, members: []const Type) bool {
    for (members) |member| {
        if (!has(self, member)) return false;
    }
    return true;
}

fn has(self: Type, wanted: Type) bool {
    for (self.members()) |member| {
        if (is_equal(member, wanted)) return true;
    }
    return false;
}

/// The members for which `keeps` holds. `never` stands for none.
pub fn filter(heap: *Heap, self: Type, context: anytype, comptime keeps: fn (@TypeOf(context), Type) bool) Heap.Error!Type {
    var count: usize = 0;
    for (self.members()) |member| count += @intFromBool(keeps(context, member));
    if (count == self.members().len) return self;
    if (count == 0) return .never;
    const members = try heap.allocate_array(Type, count);
    var next: usize = 0;
    for (self.members()) |member| {
        if (!keeps(context, member)) continue;
        members[next] = member;
        next += 1;
    }
    if (count == 1) return members[0];
    return .{ .one_of = try heap.create(type_module.Union, 0, .{ .members = members, .is_certain = self.is_certain() }) };
}

/// The type with each union in it as an uncertain one.
pub fn doubt(heap: *Heap, self: Type) Heap.Error!Type {
    return if (has_certain_union(self)) copy_doubted(heap, self) else self;
}

/// The copy has as many parts as the type, so nothing counts them again.
fn copy_doubted(heap: *Heap, self: Type) Heap.Error!Type {
    return switch (self) {
        .one_of => |found| .{ .one_of = try heap.create(type_module.Union, 0, .{ .members = try copy_all_doubted(heap, found.members), .is_certain = false }) },
        inline .list, .set, .iterable, .sequence => |item, tag| @unionInit(Type, @tagName(tag), try heap.create(Type, 0, try copy_doubted(heap, item.*))),
        .dict => |entry| .{ .dict = try heap.create(type_module.Entry, 0, .{ .key = try copy_doubted(heap, entry.key), .value = try copy_doubted(heap, entry.value) }) },
        .tuple => |items| .{ .tuple = try copy_all_doubted(heap, items) },
        else => self,
    };
}

fn copy_all_doubted(heap: *Heap, items: []const Type) Heap.Error![]const Type {
    const copies = try heap.allocate_array(Type, items.len);
    for (copies, items) |*copy, item| copy.* = try copy_doubted(heap, item);
    return copies;
}

fn has_certain_union(self: Type) bool {
    return switch (self) {
        .one_of => |found| found.is_certain or has_any_certain_union(found.members),
        .list, .set, .iterable, .sequence => |item| has_certain_union(item.*),
        .dict => |entry| has_certain_union(entry.key) or has_certain_union(entry.value),
        .tuple => |items| has_any_certain_union(items),
        else => false,
    };
}

fn has_any_certain_union(items: []const Type) bool {
    for (items) |item| {
        if (has_certain_union(item)) return true;
    }
    return false;
}

/// `list[item]`, or another type with one part.
pub fn collection(heap: *Heap, comptime tag: Type.Tag, item: Type) Heap.Error!Type {
    if (item == .any) return @unionInit(Type, @tagName(tag), &any);
    return type_module.bounded(@unionInit(Type, @tagName(tag), try heap.create(Type, 0, item)));
}

/// The type of a struct that a call of `struct` makes.
pub fn structure(heap: *Heap, fields: []const type_module.Record.Field) Heap.Error!Type {
    const record = try heap.create(type_module.Record, 0, .{ .name = "struct", .fields = fields, .is_inferred = true });
    return type_module.bounded(.{ .record = record });
}

pub const any: Type = .any;
pub const any_entry: type_module.Entry = .{ .key = .any, .value = .any };

pub fn dict(heap: *Heap, key: Type, value: Type) Heap.Error!Type {
    if (key == .any and value == .any) return .{ .dict = &any_entry };
    return type_module.bounded(.{ .dict = try heap.create(type_module.Entry, 0, .{ .key = key, .value = value }) });
}

const integer_or_none: Type = .optional(.integer);
const uncertain: Type = .{ .one_of = &.{ .members = &.{ .integer, .none }, .is_certain = false } };

test "a type fits a wider one" {
    try std.testing.expect(fits(.integer, integer_or_none));
    try std.testing.expect(!fits(integer_or_none, .integer));
    try std.testing.expect(fits(uncertain, .integer));
    try std.testing.expect(!fits(uncertain, .string));
    try std.testing.expect(!fits(.boolean, .integer));
    try std.testing.expect(fits(.{ .tuple = &.{ .integer, .none } }, .{ .sequence = &integer_or_none }));
    try std.testing.expect(!fits(.{ .tuple = &.{.integer} }, .{ .tuple = &.{ .integer, .integer } }));
}

test "a function fits when it takes the arguments" {
    const wanted: type_module.Signature = .{ .parameters = &.{.{ .type = .integer }}, .result = .string };
    const wide: type_module.Signature = .{ .parameters = &.{ .{ .type = integer_or_none }, .{ .is_required = false } }, .result = .string };
    const narrow: type_module.Signature = .{ .parameters = &.{.{ .type = .string }}, .result = .string };
    const long: type_module.Signature = .{ .parameters = &.{ .{}, .{} }, .result = .string };
    const generic: type_module.Signature = .{ .parameters = &.{.{ .type = .string }}, .result = .{ .placeholder = .chosen }, .is_generic = true };
    try std.testing.expect(fits(.{ .function = &wide }, .{ .function = &wanted }));
    try std.testing.expect(!fits(.{ .function = &narrow }, .{ .function = &wanted }));
    try std.testing.expect(!fits(.{ .function = &long }, .{ .function = &wanted }));
    try std.testing.expect(!fits(.{ .function = &generic }, .{ .function = &wanted }));
}

test "a union has each type once" {
    var memory: [4096]u8 align(Heap.block_alignment) = undefined;
    var heap: Heap = .init(&memory);
    const both = try join(&heap, .integer, .none, true);
    try std.testing.expect(is_equal(both, integer_or_none));
    try std.testing.expectEqual(both.one_of, (try join(&heap, both, .none, false)).one_of);
    try std.testing.expectEqual(Type.any, try join(&heap, both, .any, true));
}
