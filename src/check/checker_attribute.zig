//! The checker's half for attributes: the fields of structs, and the methods.
const std = @import("std");
const checker_call = @import("checker_call.zig");
const checker_expression = @import("checker_expression.zig");
const checker_module = @import("checker.zig");
const evaluator_module = @import("../run/evaluator.zig");
const failure = @import("../run/failure.zig");
const message = @import("../run/message.zig");
const methods = @import("../builtin/methods.zig");
const object_module = @import("../value/object.zig");
const operations = @import("../types/operations.zig");
const relations = @import("../types/relations.zig");
const type_module = @import("../types/type.zig");

const Checker = checker_module.Checker;
const Error = evaluator_module.Error;
const Place = failure.Place;
const Type = type_module.Type;

/// Reads `object.name`. It is not inlined, because `checker_expression.check_node` needs a small frame.
pub noinline fn check(checker: *Checker, place: Place, object: Type, name: []const u8) Error!Type {
    if (try find(checker, object, name)) |found| return found;
    const near = if (checker.keeps_message()) find_near_attribute(object, name) else null;
    if (near) |found| return checker.fail(place, "{f} has no .{s} field or method (did you mean .{f}?)", .{ object, name, message.suggestion(found) });
    return checker.fail(place, "{f} has no .{s} field or method", .{ object, name });
}

/// The type of the attribute, or null when the values have none.
pub fn find(checker: *Checker, object: Type, name: []const u8) Error!?Type {
    try spend_fields(checker, object, name);
    return checker_expression.find_for_each(checker, object, AttributeRule{ .name = name });
}

/// The attribute that the wrong name looks like. One member of a union can have an attribute of the same name, which
/// is no suggestion.
fn find_near_attribute(object: Type, name: []const u8) ?[]const u8 {
    var near: evaluator_module.Nearest = .init(name);
    for (object.members()) |member| {
        if (member == .record) for (member.record.fields) |field| near.consider(field.name);
        if (kind_of(member)) |kind| for (methods.names_of(kind)) |known| near.consider(known);
    }
    const found = near.found orelse return null;
    return if (std.mem.eql(u8, found, name)) null else found;
}

/// The kind of the values, or null for a type whose values can have several.
pub fn kind_of(self: Type) ?object_module.Kind {
    return switch (self) {
        .none => .none,
        .boolean => .boolean,
        .integer => .integer,
        .float => .float,
        .string, .choice => .string,
        .bytes => .bytes,
        .range => .range,
        .list => .list,
        .sequence, .tuple => .tuple,
        .dict => .dict,
        .set => .set,
        else => null,
    };
}

/// The type of the field or of the method, before it knows its receiver. Null when the values have none.
fn attribute_of(name: []const u8, member: Type) ?Type {
    if (operations.is_open(member) or member == .structure) return .any;
    if (member == .record) return if (member.record.find(name)) |field| field.type else null;
    const number = methods.number_of(name) orelse return null;
    const method = methods.find(kind_of(member) orelse return null, number) orelse return null;
    return .{ .function = method.signature.? };
}

/// Counts the steps to look for the name in each struct of the type.
pub fn spend_fields(checker: *Checker, object: Type, name: []const u8) Error!void {
    for (object.members()) |member| {
        if (member == .record) try checker.spend_names(member.record.fields.len, name);
    }
}

/// Whether each value of the type has the field or the method, or can have it.
pub fn has_attribute(name: []const u8, member: Type) bool {
    return attribute_of(name, member) != null;
}

/// Makes the unions in the type of a field of the host uncertain, as those in the results of its functions are.
fn doubt(checker: *Checker, self: Type) Error!Type {
    try checker.spend_parts(self);
    return relations.doubt(checker.heap, self);
}

const AttributeRule = struct {
    name: []const u8,

    pub fn find(rule: AttributeRule, checker: *Checker, member: Type) Error!?Type {
        const found = attribute_of(rule.name, member) orelse return null;
        if (member == .record) return if (checker.is_strict or member.record.is_inferred) found else try doubt(checker, found);
        if (kind_of(member) == null or !found.function.is_generic) return found;
        return .{ .function = try checker_call.bind_receiver(checker, found.function, member) };
    }
};
