//! What a condition tells about the types of the variables in it: `x`, `x == None`, `type(x) == "int"`, both with `in`,
//! `hasattr(x, "port")`, and these with `not`, `and` and `or` between them.
const std = @import("std");
const ast = @import("../syntax/ast.zig");
const checker_module = @import("checker.zig");
const checker_expression = @import("checker_expression.zig");
const evaluator_module = @import("../run/evaluator.zig");
const object = @import("../value/object.zig");
const relations = @import("../types/relations.zig");
const type_module = @import("../types/type.zig");
const universal = @import("../builtin/universal.zig");
const value_module = @import("../value/value.zig");

const Checker = checker_module.Checker;
const Error = evaluator_module.Error;
const Expression = ast.Expression;
const Type = type_module.Type;
const Value = value_module.Value;

/// Gives the variables of the condition the types that they have when it is true, or when it is false.
pub fn assume(checker: *Checker, condition: *const Expression, is_true: bool) Error!void {
    try checker.evaluator.spend(1);
    switch (condition.data) {
        .identifier => |identifier| if (is_true) try keep(checker, identifier.binding.?, {}, is_not_none),
        .unary => |unary| if (unary.operator == .keyword_not) try assume(checker, unary.operand, !is_true),
        // When `a and b` is false, either can be the reason.
        .logical => |logical| if (logical.is_and == is_true) {
            try assume(checker, logical.left, is_true);
            try assume(checker, logical.right, is_true);
        },
        .binary => |binary| switch (binary.operator) {
            .equal => try assume_equal(checker, binary, is_true),
            .not_equal => try assume_equal(checker, binary, !is_true),
            .in => try assume_in(checker, binary, is_true),
            .not_in => try assume_in(checker, binary, !is_true),
            else => {},
        },
        .call => try assume_attribute(checker, condition, is_true),
        else => {},
    }
}

fn assume_equal(checker: *Checker, binary: ast.Binary, is_equal: bool) Error!void {
    if (find_typed(binary.left)) |binding| if (find_name(binary.right)) |name| return assume_named(checker, binding, name, is_equal);
    if (find_typed(binary.right)) |binding| if (find_name(binary.left)) |name| return assume_named(checker, binding, name, is_equal);
    if (is_none(binary.right)) return assume_none(checker, binary.left, is_equal);
    if (is_none(binary.left)) return assume_none(checker, binary.right, is_equal);
}

/// `x in (None, 0)` and `type(x) in ("int", "float")`
fn assume_in(checker: *Checker, binary: ast.Binary, is_in: bool) Error!void {
    const items = switch (binary.right.data) {
        .tuple, .list => |items| items,
        else => return,
    };
    try checker.evaluator.spend(items.len);
    if (find_typed(binary.left)) |binding| return if (is_in) assume_one_of(checker, binding, items) else assume_others(checker, binding, items);
    if (binary.left.data != .identifier) return;
    var has_none = false;
    var is_known = true;
    for (items) |item| {
        has_none = has_none or is_none(item);
        is_known = is_known and (is_none(item) or item.data == .constant);
    }
    if (if (is_in) is_known and !has_none else has_none) try keep(checker, binary.left.data.identifier.binding.?, {}, is_not_none);
}

fn assume_one_of(checker: *Checker, binding: *ast.Binding, names: []const *Expression) Error!void {
    const before = try checker.read(binding);
    var joined: Type = .never;
    for (names) |item| joined = try checker.join(joined, try narrow(checker, before, find_name(item) orelse return));
    try checker.set(binding, joined);
}

fn assume_others(checker: *Checker, binding: *ast.Binding, names: []const *Expression) Error!void {
    for (names) |item| if (find_name(item)) |name| try keep(checker, binding, name, is_other);
}

/// `None` is a predeclared name, and a file can give the name to a variable.
fn is_none(expression: *const Expression) bool {
    if (expression.data != .identifier) return false;
    const binding = expression.data.identifier.binding.?;
    return binding.kind == .predeclared and binding.value == .none;
}

fn assume_none(checker: *Checker, expression: *const Expression, is_equal: bool) Error!void {
    if (expression.data != .identifier) return;
    const binding = expression.data.identifier.binding.?;
    if (!is_equal) return keep(checker, binding, {}, is_not_none);
    if (try checker.read(binding) == .any) return checker.set(binding, .none);
    try keep(checker, binding, {}, is_none_type);
}

/// `type(x) == "int"`
fn assume_named(checker: *Checker, binding: *ast.Binding, name: []const u8, is_equal: bool) Error!void {
    if (!is_equal) return keep(checker, binding, name, is_other);
    try checker.set(binding, try narrow(checker, try checker.read(binding), name));
}

/// `hasattr(x, "port")`
fn assume_attribute(checker: *Checker, expression: *const Expression, has_it: bool) Error!void {
    const arguments = find_arguments(expression, "hasattr") orelse return;
    if (arguments.len != 2 or arguments[0].data != .identifier or arguments[1].data != .constant) return;
    const name = arguments[1].data.constant.as(object.String) orelse return;
    const context: Attribute = .{ .name = name.text(), .has_it = has_it };
    const binding = arguments[0].data.identifier.binding.?;
    try checker_expression.spend_fields(checker, try checker.read(binding), name.text());
    try keep(checker, binding, context, Attribute.can_be);
}

const Attribute = struct {
    name: []const u8,
    has_it: bool,

    fn can_be(attribute: Attribute, member: Type) bool {
        return checker_expression.has_attribute(attribute.name, member) == attribute.has_it;
    }
};

/// The variable `x` of `type(x)`.
fn find_typed(expression: *const Expression) ?*ast.Binding {
    const arguments = find_arguments(expression, "type") orelse return null;
    if (arguments.len != 1 or arguments[0].data != .identifier) return null;
    return arguments[0].data.identifier.binding.?;
}

/// The name of a type, as `"int"` or `type(0)` give it.
fn find_name(expression: *const Expression) ?[]const u8 {
    if (expression.data == .constant) return if (expression.data.constant.as(object.String)) |string| string.text() else null;
    const arguments = find_arguments(expression, "type") orelse return null;
    if (arguments.len != 1) return null;
    if (is_none(arguments[0])) return Value.none.type_name();
    return switch (arguments[0].data) {
        .constant => |constant| constant.type_name(),
        .list, .tuple, .dict => @tagName(arguments[0].data),
        else => null,
    };
}

/// The arguments of a call of the built-in function `name`.
fn find_arguments(expression: *const Expression, comptime name: []const u8) ?[]const *Expression {
    if (expression.data != .call) return null;
    const call = expression.data.call;
    if (call.function.data != .identifier or call.named.len > 0 or call.rest != null or call.options != null) return null;
    const binding = call.function.data.identifier.binding.?;
    return if (binding.kind == .predeclared and binding.value == universal.find(name).?) call.positional else null;
}

fn keep(checker: *Checker, binding: *ast.Binding, context: anytype, comptime keeps: fn (@TypeOf(context), Type) bool) Error!void {
    const before = try checker.read(binding);
    try checker.spend_parts(before);
    const kept = try relations.filter(checker.heap, before, context, keeps);
    // `never` says that this branch does not run.
    if (!relations.is_equal(before, kept)) try checker.set(binding, kept);
}

fn is_not_none(_: void, member: Type) bool {
    return member != .none;
}

fn is_none_type(_: void, member: Type) bool {
    return member == .none;
}

/// The types that `type` has one name for.
const type_names: std.StaticStringMap(Type) = .initComptime(.{
    .{ "NoneType", .none },
    .{ "bool", .boolean },
    .{ "int", .integer },
    .{ "float", .float },
    .{ "string", .string },
    .{ "bytes", .bytes },
    .{ "range", .range },
    .{ "list", Type{ .list = &relations.any } },
    .{ "tuple", Type{ .sequence = &relations.any } },
    .{ "dict", Type{ .dict = &relations.any_entry } },
    .{ "set", Type{ .set = &relations.any } },
});

/// What `type` returns for each value of the type, or null when that can differ.
fn name_of(member: Type) ?[]const u8 {
    if (member == .record) return member.record.name;
    if (member == .handle) return member.handle.name;
    return if (checker_expression.kind_of(member)) |kind| kind.type_name() else null;
}

/// The members for which `type` returns `name`.
fn narrow(checker: *Checker, before: Type, name: []const u8) Error!Type {
    try checker.spend_parts(before);
    var joined: Type = .never;
    for (before.members()) |member| {
        const known = name_of(member) orelse {
            joined = try checker.join(joined, try find_named(checker, member, name));
            continue;
        };
        if (std.mem.eql(u8, known, name)) joined = try checker.join(joined, member);
    }
    return joined;
}

/// The part with the name `name` of a type that has several names.
fn find_named(checker: *Checker, self: Type, name: []const u8) Error!Type {
    const named = type_names.get(name) orelse return self;
    if (self != .iterable) return named;
    return switch (named) {
        inline .list, .sequence, .set => |_, tag| @unionInit(Type, @tagName(tag), self.iterable),
        .dict => relations.dict(checker.heap, self.iterable.*, .any),
        else => named,
    };
}

fn is_other(name: []const u8, member: Type) bool {
    return !std.mem.eql(u8, name_of(member) orelse return true, name);
}
