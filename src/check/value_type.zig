//! The type of a value that exists before the file runs: what the host defined.
const std = @import("std");
const heap_module = @import("../value/heap.zig");
const object = @import("../value/object.zig");
const relations = @import("../types/relations.zig");
const type_module = @import("../types/type.zig");
const value_module = @import("../value/value.zig");

const Heap = heap_module.Heap;
const Type = type_module.Type;
const Value = value_module.Value;

/// Structs that nest deeper are any struct.
const depth_max = 8;

pub fn of(heap: *Heap, value: Value) Heap.Error!Type {
    return at_depth(heap, value, 0);
}

/// The elements of a collection are unknown: to look at them all could take long, and they can change.
fn at_depth(heap: *Heap, value: Value, depth: usize) Heap.Error!Type {
    return switch (value.kind()) {
        .none => .none,
        .boolean => .boolean,
        .integer => .integer,
        .float => .float,
        .string => .string,
        .bytes => .bytes,
        .range => .range,
        .list => .{ .list = &relations.any },
        .set => .{ .set = &relations.any },
        .tuple => .{ .sequence = &relations.any },
        .dict => .{ .dict = &relations.any_entry },
        .string_view => .{ .iterable = &relations.any },
        .builtin => if (value.cast(object.Builtin).signature) |signature| .{ .function = signature } else .callable,
        .function, .bound_method => .callable,
        .structure => of_structure(heap, value.cast(object.Structure), depth),
        .handle => .{ .handle = value.cast(object.Handle).type },
        .native, .cell => .any,
    };
}

fn of_structure(heap: *Heap, structure: *const object.Structure, depth: usize) Heap.Error!Type {
    if (structure.record) |record| return .{ .record = record };
    if (depth == depth_max) return .structure;
    const fields = try heap.allocate_array(type_module.Record.Field, structure.len);
    for (fields, structure.names(), structure.values()) |*field, name, value| {
        field.* = .{ .name = name.cast(object.String).text(), .type = try at_depth(heap, value, depth + 1) };
    }
    return relations.structure(heap, fields);
}

test "a struct of the host has the types of its fields" {
    var memory: [4096]u8 align(Heap.block_alignment) = undefined;
    var heap: Heap = .init(&memory);
    const structures = @import("../builtin/structures.zig");
    const name: Value = .from_object(try heap.new_string("port"));
    const found = try of(&heap, try structures.create(&heap, &.{name}, &.{.from_small(80)}));
    try std.testing.expectEqual(Type.integer, found.record.find("port").?.type);
}
