//! Checks a value of the host against the annotation of a parameter. The checker compares types, and knows nothing about
//! the elements of a list that exists before the file runs. This reads the elements.
const std = @import("std");
const evaluator_module = @import("../run/evaluator.zig");
const failing = @import("../run/failing.zig");
const message = @import("../run/message.zig");
const object = @import("../value/object.zig");
const relations = @import("../types/relations.zig");
const type_module = @import("../types/type.zig");
const value_type = @import("../check/value_type.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Parameter = type_module.Parameter;
const Path = message.NestedPath;
const Type = type_module.Type;
const Value = @import("../value/value.zig").Value;

/// Adds a type error at the parameter when the value does not fit it. The error names the part that is wrong, such as
/// `main: for parameter zones[1]: got int, want str`.
pub fn check(evaluator: *Evaluator, value: Value, parameter: *const Parameter, function: []const u8, name: []const u8) Error!void {
    if (try fits(evaluator, value, parameter.type)) return;
    try refuse(evaluator, value, parameter.type, parameter.position, &.{ .function = function, .step = .{ .name = name } });
}

/// Whether the value and all its elements have the type. The annotation bounds the recursion.
fn fits(evaluator: *Evaluator, value: Value, wanted: Type) Error!bool {
    if (wanted == .one_of) {
        for (wanted.one_of.members) |member| {
            if (try fits(evaluator, value, member)) return true;
        }
        return false;
    }
    // The checker allows every use of a value that only the host knows. No annotation but `typing.Any` can name its type.
    if (value.kind() == .native) return wanted == .any;
    if (!relations.fits(try value_type.of(&evaluator.heap, value), wanted)) return false;
    return switch (wanted) {
        .choice => |choice| choice.has(value.cast(object.String).text()),
        .dict => |entry| try entries_fit(evaluator, value.cast(object.Dict), entry),
        .tuple => |items| try tuple_fits(evaluator, value.cast(object.Tuple).slice(), items),
        .list, .set, .sequence, .iterable => |item| try elements_fit(evaluator, value, item.*),
        else => true,
    };
}

fn elements_fit(evaluator: *Evaluator, value: Value, wanted: Type) Error!bool {
    if (wanted == .any) return true;
    switch (value.kind()) {
        inline .list, .tuple => |kind| {
            const items = value.cast(if (kind == .list) object.List else object.Tuple).slice();
            return try find_wrong(evaluator, items, wanted) == null;
        },
        inline .set, .dict => |kind| {
            const table = &value.cast(if (kind == .set) object.Set else object.Dict).table;
            try evaluator.spend(table.count);
            for (table.all()) |entry| {
                if (entry.key != .unbound and !try fits(evaluator, entry.key, wanted)) return false;
            }
            return true;
        },
        // The type of a range says what its elements are. A string view does not say it, as in the checker.
        else => return true,
    }
}

/// The index of the first element that does not have the type.
fn find_wrong(evaluator: *Evaluator, items: []const Value, wanted: Type) Error!?usize {
    try evaluator.spend(items.len);
    for (items, 0..) |item, index| {
        if (!try fits(evaluator, item, wanted)) return index;
    }
    return null;
}

fn tuple_fits(evaluator: *Evaluator, items: []const Value, wanted: []const Type) Error!bool {
    if (items.len != wanted.len) return false;
    for (items, wanted) |item, item_type| {
        if (!try fits(evaluator, item, item_type)) return false;
    }
    return true;
}

fn entries_fit(evaluator: *Evaluator, dict: *const object.Dict, wanted: *const type_module.Entry) Error!bool {
    try evaluator.spend(dict.table.count);
    for (dict.table.all()) |entry| {
        if (entry.key == .unbound) continue;
        if (!try fits(evaluator, entry.key, wanted.key) or !try fits(evaluator, entry.value, wanted.value)) return false;
    }
    return true;
}

// The error.

/// Reports the first wrong element, when the value is a list or a dict as the type wants, or the whole value.
fn refuse(evaluator: *Evaluator, value: Value, union_or_type: Type, position: u32, path: *const Path) Error!void {
    const wanted = pick_member(value, union_or_type);
    if (wanted == .list and value.kind() == .list) {
        const items = value.cast(object.List).slice();
        const index = (try find_wrong(evaluator, items, wanted.list.*)).?;
        return refuse(evaluator, items[index], wanted.list.*, position, &path.then(.{ .index = index }));
    }
    if (wanted == .dict and value.kind() == .dict) return refuse_entry(evaluator, value.cast(object.Dict), wanted.dict, position, path);
    if (wanted == .choice and value.kind() == .string) return refuse_choice(evaluator, value.cast(object.String).text(), wanted.choice, position, path);
    if (value.kind() == .native) return failing.add_type_error(evaluator, .at(position), "{f}: for parameter {f}: got {f}, want {f}", .{ message.function(path.function), message.parameter(path), message.got(value.type_name()), message.want(union_or_type) });
    try failing.add_type_error(evaluator, .at(position), "{f}: for parameter {f}: got {f}, want {f}", .{ message.function(path.function), message.parameter(path), message.got(try value_type.of(&evaluator.heap, value)), message.want(union_or_type) });
}

/// The member of the union with the kind of the value, so that the error can name the wrong element of an optional list.
fn pick_member(value: Value, wanted: Type) Type {
    if (wanted != .one_of) return wanted;
    var found: ?Type = null;
    for (wanted.one_of.members) |member| {
        const has_kind = switch (member) {
            .list => value.kind() == .list,
            .dict => value.kind() == .dict,
            .choice => value.kind() == .string,
            else => false,
        };
        if (!has_kind) continue;
        // Either of two members could be the right one.
        if (found != null) return wanted;
        found = member;
    }
    return found orelse wanted;
}

fn refuse_entry(evaluator: *Evaluator, dict: *const object.Dict, wanted: *const type_module.Entry, position: u32, path: *const Path) Error!void {
    for (dict.table.all(), 0..) |entry, index| {
        if (entry.key == .unbound) continue;
        if (!try fits(evaluator, entry.key, wanted.key)) return refuse(evaluator, entry.key, wanted.key, position, &path.then(.{ .key = index }));
        if (try fits(evaluator, entry.value, wanted.value)) continue;
        const step: message.PathStep = if (entry.key.text()) |text| .{ .name = text } else .{ .index = index };
        return refuse(evaluator, entry.value, wanted.value, position, &path.then(step));
    }
    unreachable;
}

fn refuse_choice(evaluator: *Evaluator, text: []const u8, choice: *const type_module.Choice, position: u32, path: *const Path) Error!void {
    if (evaluator_module.nearest(text, choice.texts)) |near| {
        return failing.add_type_error(evaluator, .at(position), "{f}: for parameter {f}: \"{s}\" is not a {s} (did you mean \"{f}\"?)", .{ message.function(path.function), message.parameter(path), text, choice.name, message.suggestion(near) });
    }
    try failing.add_type_error(evaluator, .at(position), "{f}: for parameter {f}: \"{s}\" is not a {s}, want {f}", .{ message.function(path.function), message.parameter(path), text, choice.name, choice.alternatives() });
}
