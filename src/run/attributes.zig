//! `x.name`: the methods of the built-in types, the fields of a struct and those of the host's values.
const comparison = @import("../value/comparison.zig");
const evaluator_module = @import("evaluator.zig");
const message = @import("message.zig");
const methods = @import("../builtin/methods.zig");
const object = @import("../value/object.zig");
const value_module = @import("../value/value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Value = value_module.Value;

pub fn get(evaluator: *Evaluator, value: Value, name: *object.String) Error!Value {
    return try find(evaluator, value, name) orelse refuse(evaluator, value, name.text());
}

/// The attribute, or null when the value has none of that name.
pub fn find(evaluator: *Evaluator, value: Value, name: *object.String) Error!?Value {
    if (value.as(object.Structure)) |structure| return find_field(evaluator, structure, name);
    if (value.as(object.Native)) |native| {
        const attribute = native.interface.attribute orelse return null;
        return attribute(evaluator, native.pointer, name.text());
    }
    const number = methods.number_of(name.text()) orelse return null;
    const method = methods.find(value.kind(), number) orelse return null;
    return Value.from_object(try evaluator.heap.create(object.BoundMethod, 0, .{ .method = method, .receiver = value }));
}

/// A struct with more fields than this is searched only by the order of its names, so that no read passes all of them.
const fields_scanned_max = 64;

/// The names of a struct are in the order of their bytes.
inline fn find_field(evaluator: *Evaluator, structure: *const object.Structure, name: *object.String) Error!?Value {
    const names = structure.names();
    if (names.len <= fields_scanned_max) {
        // Equal names of the sources are one object, so in most reads it is enough to compare addresses.
        for (names, structure.values()) |known, field| {
            if (known == Value.from_object(name)) return field;
        }
    }
    return search_fields(evaluator, structure, name.text());
}

/// It is a function of its own to keep the read of a field of a small struct fast.
noinline fn search_fields(evaluator: *Evaluator, structure: *const object.Structure, name: []const u8) Error!?Value {
    const names = structure.names();
    var low: usize = 0;
    var high = names.len;
    while (low < high) {
        const middle = low + (high - low) / 2;
        switch (try comparison.order_text(evaluator, names[middle].cast(object.String).text(), name)) {
            .eq => return structure.values()[middle],
            .lt => low = middle + 1,
            .gt => high = middle,
        }
    }
    return null;
}

fn refuse(evaluator: *Evaluator, value: Value, name: []const u8) Error {
    var near: evaluator_module.Nearest = .init(name);
    if (value.as(object.Structure)) |structure| {
        for (structure.names()) |known| near.consider(known.cast(object.String).text());
    } else {
        for (methods.names_of(value.kind())) |known| near.consider(known);
    }
    const type_name = value.type_name();
    if (near.found) |found| return evaluator.fail("{s} has no .{f} field or method (did you mean .{f}?)", .{ type_name, message.attribute(name), message.suggestion(found) });
    return evaluator.fail("{s} has no .{f} field or method", .{ type_name, message.attribute(name) });
}
