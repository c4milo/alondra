//! `struct(a = 1)`: named values that never change. The specification has no such function, so a host gives
//! it to its files with `evaluator.define("struct", alondra.struct_constructor())`.
const std = @import("std");
const arguments_module = @import("../run/arguments.zig");
const evaluator_module = @import("../run/evaluator.zig");
const heap_module = @import("../value/heap.zig");
const message = @import("../run/message.zig");
const object = @import("../value/object.zig");
const signatures = @import("signatures.zig");
const sorting = @import("../value/sorting.zig");
const value_module = @import("../value/value.zig");

const Arguments = arguments_module.Arguments;
const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Heap = heap_module.Heap;
const Value = value_module.Value;

const constructor_object: object.Builtin = blk: {
    var made: object.Builtin = .init("struct", construct);
    made.signature = &signatures.structure;
    break :blk made;
};

pub fn constructor() Value {
    return .from_object(&constructor_object);
}

fn construct(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    if (arguments.positional.len != 0) return evaluator.fail("{f}: unexpected positional arguments", .{message.function("struct")});
    const heap = &evaluator.heap;
    const mark = heap.scratch_start;
    defer heap.release_scratch(mark);
    const fields = try heap.allocate_scratch(sorting.Keyed, arguments.names.len);
    for (fields, arguments.names, arguments.named) |*field, name, value| field.* = .{ .key = name, .value = value };
    // A file chooses these names, so the sort counts its steps.
    try sorting.sort(evaluator, sorting.Keyed, fields, false);
    const structure = try heap.create(object.Structure, 2 * fields.len * @sizeOf(Value), .{ .len = @intCast(fields.len) });
    for (fields, structure.names(), structure.values()) |field, *name, *value| {
        name.* = field.key;
        value.* = field.value;
    }
    return .from_object(structure);
}

/// A struct with these fields. Each name is a string, and no two are equal. The sort of the names counts no steps, so
/// they must come from the host and not from a file.
pub fn create(heap: *Heap, names: []const Value, values: []const Value) Heap.Error!Value {
    std.debug.assert(names.len == values.len);
    const trailing = 2 * names.len * @sizeOf(Value);
    const structure = try heap.create(object.Structure, trailing, .{ .len = @intCast(names.len) });
    @memcpy(structure.names(), names);
    @memcpy(structure.values(), values);
    std.sort.pdqContext(0, names.len, Fields{ .structure = structure });
    return .from_object(structure);
}

const Fields = struct {
    structure: *object.Structure,

    pub fn lessThan(fields: Fields, left: usize, right: usize) bool {
        const names = fields.structure.names();
        return std.mem.order(u8, names[left].cast(object.String).text(), names[right].cast(object.String).text()) == .lt;
    }

    pub fn swap(fields: Fields, left: usize, right: usize) void {
        std.mem.swap(Value, &fields.structure.names()[left], &fields.structure.names()[right]);
        std.mem.swap(Value, &fields.structure.values()[left], &fields.structure.values()[right]);
    }
};
