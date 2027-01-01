//! The checker's half for expressions.
const std = @import("std");
const ast = @import("../syntax/ast.zig");
const checker_call = @import("checker_call.zig");
const checker_module = @import("checker.zig");
const checker_narrow = @import("checker_narrow.zig");
const checker_statement = @import("checker_statement.zig");
const evaluator_module = @import("../run/evaluator.zig");
const failure = @import("../run/failure.zig");
const limits = @import("../limits.zig");
const methods = @import("../builtin/methods.zig");
const message = @import("../run/message.zig");
const object_module = @import("../value/object.zig");
const operations = @import("../types/operations.zig");
const relations = @import("../types/relations.zig");
const token_module = @import("../syntax/token.zig");
const type_module = @import("../types/type.zig");
const value_type = @import("value_type.zig");

const Checker = checker_module.Checker;
const Error = evaluator_module.Error;
const Expression = ast.Expression;
const Type = type_module.Type;
const Place = failure.Place;

pub fn infer(checker: *Checker, expression: *const Expression) Error!Type {
    return check(checker, expression, null);
}

/// The type of the expression. `wanted` is what the code around it expects, so that `[]` can be a `list[int]` and
/// a wrong element fails at its own place. The caller compares the result with it.
pub fn check(checker: *Checker, expression: *const Expression, wanted: ?Type) Error!Type {
    return check_expression(checker, expression, wanted) catch |err| checker.recover(err);
}

/// A chain such as `a + b + c` or `a.b.c` has up to `limits.expression_height_max` levels. Each level is the first operand
/// of the next one. This function runs once for each level, so keep its frame small.
fn check_expression(checker: *Checker, expression: *const Expression, wanted: ?Type) Error!Type {
    try checker.evaluator.spend(1);
    const first = if (first_operand(expression)) |operand|
        try check(checker, operand, if (expression.data == .logical) wanted else null)
    else
        .never;
    return check_node(checker, expression, first, wanted);
}

/// The first operand, when the check of the expression starts with it.
fn first_operand(expression: *const Expression) ?*const Expression {
    return switch (expression.data) {
        .unary => |unary| unary.operand,
        .binary => |binary| binary.left,
        .logical => |logical| logical.left,
        .call => |call| call.function,
        .dot => |dot| dot.object,
        .index => |index| index.object,
        .slice => |slice| slice.object,
        .identifier, .constant, .list, .tuple, .dict, .comprehension, .conditional, .lambda => null,
    };
}

/// The type of the expression, whose first operand has the type `first`. It is not inlined, so that its frame is gone
/// when the checker reads the next level. Lists, arguments and conditionals nest inside it, up to `limits.nesting_max`
/// deep, so the functions below that need a large frame are not inlined into it.
noinline fn check_node(checker: *Checker, expression: *const Expression, first: Type, wanted: ?Type) Error!Type {
    // The error of an operator or of an attribute is at its sign.
    const sign: Place = .at(expression.position);
    switch (expression.data) {
        .identifier => |identifier| return checker.read(identifier.binding.?),
        .constant => |constant| {
            if (wanted) |known| if (constant.as(object_module.String)) |string| return check_text(checker, expression.place(), string.text(), known);
            return value_type.of(checker.heap, constant);
        },
        .list => |items| return check_list(checker, items, wanted),
        .tuple => |items| return check_tuple(checker, items, wanted),
        .dict => |entries| return check_dict(checker, entries, wanted),
        .comprehension => |comprehension| return check_comprehension(checker, comprehension, wanted),
        .conditional => |conditional| return check_conditional(checker, conditional, wanted),
        .unary => |unary| return check_unary(checker, sign, unary, first),
        .binary => |binary| return calculate(checker, sign, .{ .operator = binary.operator }, first, try infer(checker, binary.right)),
        .logical => |logical| return check_logical(checker, logical, first, wanted),
        .call => |call| return checker_call.check(checker, expression, call, first),
        .dot => |dot| return check_dot(checker, sign, first, dot.symbol.text()),
        .index => |index| return check_index(checker, sign, first, index),
        .slice => |slice| return check_slice(checker, sign, first, slice),
        .lambda => |function| return .{ .function = try checker_statement.read_head(checker, function) },
    }
}

/// A string literal where one of a few texts can be wanted.
noinline fn check_text(checker: *Checker, literal: Place, text: []const u8, wanted: Type) Error!Type {
    var choice: ?*const type_module.Choice = null;
    var choices_count: usize = 0;
    for (wanted.members()) |member| {
        if (member == .string or member == .any) return .string;
        if (member != .choice) continue;
        if (member.choice.has(text)) return member;
        choice = member.choice;
        choices_count += 1;
    }
    const known = choice orelse return .string;
    const near = if (checker.keeps_message()) evaluator_module.nearest(text, known.texts) else null;
    var place = literal;
    place.call = checker.call;
    if (near) |found| return checker.fail(place, "\"{s}\" is not a {s} (did you mean \"{f}\"?)", .{ text, known.name, message.suggestion(found) });
    // With two enums, the error names only the last one, so it does not list its texts.
    if (choices_count > 1) return checker.fail(place, "\"{s}\" is not a {s}", .{ text, known.name });
    return checker.fail(place, "\"{s}\" is not a {s}, want {f}", .{ text, known.name, known.alternatives() });
}

// Displays.

/// The type of the elements, when the code around a list expects one kind of list or of iterable. An element that
/// can be anything has the type that it has.
fn wanted_item(wanted: ?Type, comptime own: Type.Tag) ?Type {
    var item: ?Type = null;
    for ((wanted orelse return null).members()) |member| {
        const found = switch (member) {
            own, .iterable => |inner| inner.*,
            else => continue,
        };
        if (item != null) return null;
        item = found;
    }
    return if (item != null and item.? == .any) null else item;
}

const WantedEntry = struct { key: ?Type = null, value: ?Type = null };

fn wanted_entry(wanted: ?Type) WantedEntry {
    const entry = find_entry(wanted) orelse return .{};
    return .{ .key = if (entry.key == .any) null else entry.key, .value = if (entry.value == .any) null else entry.value };
}

fn find_entry(wanted: ?Type) ?type_module.Entry {
    var entry: ?type_module.Entry = null;
    for ((wanted orelse return null).members()) |member| {
        if (member != .dict) continue;
        if (entry != null) return null;
        entry = member.dict.*;
    }
    return entry;
}

fn check_part(checker: *Checker, expression: *const Expression, wanted: ?Type, role: checker_module.Role) Error!Type {
    const found = try check(checker, expression, wanted);
    // The collection gets the type that `expect` returns. With a wrong one, the checker would report the same mistake
    // again for the collection.
    return if (wanted) |known| checker.expect(expression.place(), found, known, role) else found;
}

/// What a new collection holds when no annotation says it. Without strict types it can later hold anything.
fn free_item(checker: *const Checker, joined: Type) Type {
    return if (checker.is_strict and joined != .never) joined else .any;
}

fn check_list(checker: *Checker, items: []const *Expression, wanted: ?Type) Error!Type {
    const wanted_type = wanted_item(wanted, .list);
    var joined: Type = .never;
    for (items) |item| {
        const found = try check_part(checker, item, wanted_type, .item);
        if (checker.is_strict and wanted_type == null) joined = try checker.join(joined, found);
    }
    return relations.collection(checker.heap, .list, wanted_type orelse free_item(checker, joined));
}

fn check_tuple(checker: *Checker, items: []const *Expression, wanted: ?Type) Error!Type {
    const all = wanted_item(wanted, .sequence);
    const each = wanted_items(wanted, items.len);
    const found = try checker.heap.allocate_array(Type, items.len);
    for (items, found, 0..) |item, *slot, i| {
        slot.* = try check_part(checker, item, if (each) |known| known[i] else all, .item);
    }
    return type_module.bounded(.{ .tuple = found });
}

/// The types of the elements, when the code expects one kind of tuple with this length.
fn wanted_items(wanted: ?Type, len: usize) ?[]const Type {
    var items: ?[]const Type = null;
    for ((wanted orelse return null).members()) |member| {
        if (member == .sequence or member == .iterable) return null;
        if (member != .tuple or member.tuple.len != len) continue;
        if (items != null) return null;
        items = member.tuple;
    }
    return items;
}

noinline fn check_dict(checker: *Checker, entries: []const ast.Entry, wanted: ?Type) Error!Type {
    const known = wanted_entry(wanted);
    var key: Type = .never;
    var value: Type = .never;
    for (entries) |entry| {
        const key_found = try check_part(checker, entry.key, known.key, .key);
        const value_found = try check_part(checker, entry.value, known.value, .value);
        if (!checker.is_strict) continue;
        if (known.key == null) key = try checker.join(key, key_found);
        if (known.value == null) value = try checker.join(value, value_found);
    }
    return relations.dict(checker.heap, known.key orelse free_item(checker, key), known.value orelse free_item(checker, value));
}

noinline fn check_comprehension(checker: *Checker, comprehension: *const ast.Comprehension, wanted: ?Type) Error!Type {
    const mark = checker.trail.len;
    defer checker.undo(mark);
    for (comprehension.clauses) |clause| switch (clause) {
        .loop => |loop| {
            const item = try item_of(checker, loop.iterable.place(), try infer(checker, loop.iterable));
            try checker_statement.assign_target(checker, loop.target, loop.iterable.place(), item);
        },
        .condition => |condition| {
            _ = try infer(checker, condition);
            try checker_narrow.assume(checker, condition, true);
        },
    };
    const key = comprehension.key orelse {
        const item = wanted_item(wanted, .list);
        const found = try check_part(checker, comprehension.value, item, .item);
        return relations.collection(checker.heap, .list, item orelse free_item(checker, found));
    };
    const known = wanted_entry(wanted);
    const key_type = try check_part(checker, key, known.key, .key);
    const value_found = try check_part(checker, comprehension.value, known.value, .value);
    return relations.dict(checker.heap, known.key orelse free_item(checker, key_type), known.value orelse free_item(checker, value_found));
}

// Conditions.

fn check_assuming(checker: *Checker, condition: *const Expression, is_true: bool, expression: *const Expression, wanted: ?Type) Error!Type {
    const mark = checker.trail.len;
    defer checker.undo(mark);
    try checker_narrow.assume(checker, condition, is_true);
    return check(checker, expression, wanted);
}

fn check_conditional(checker: *Checker, conditional: *const ast.Conditional, wanted: ?Type) Error!Type {
    _ = try infer(checker, conditional.condition);
    const if_true = try check_assuming(checker, conditional.condition, true, conditional.if_true, wanted);
    return checker.join(if_true, try check_assuming(checker, conditional.condition, false, conditional.if_false, wanted));
}

fn check_logical(checker: *Checker, logical: ast.Logical, left: Type, wanted: ?Type) Error!Type {
    const right = try check_assuming(checker, logical.left, logical.is_and, logical.right, wanted);
    // `x and y` is `x` only when `x` is false, and `x or y` only when it is true.
    const kept = try relations.filter(checker.heap, left, logical.is_and, can_be_left);
    return checker.join(kept, right);
}

fn can_be_left(is_and: bool, member: Type) bool {
    return switch (member) {
        .none => is_and,
        .function, .callable, .record, .structure, .handle => !is_and,
        else => true,
    };
}

// Operators.

pub const Operation = struct { operator: ast.Operator, is_change: bool = false };

/// The type of `left ∘ right`, for each pair of members that can meet.
pub noinline fn calculate(checker: *Checker, place: Place, operation: Operation, left: Type, right: Type) Error!Type {
    const pairs = left.members().len * right.members().len;
    try checker.evaluator.spend(pairs);
    try checker.spend_pairs(left, right);
    const is_comparison = operation.operator.is_comparison();
    if (pairs > limits.union_pairs_max) return if (is_comparison) .boolean else .any;
    if (try find_for_each(checker, left, LeftRule{ .operation = operation, .right = right })) |found| return found;
    const arguments = .{ Operand{ .type = left }, operation.operator.text(), Operand{ .type = right } };
    if (is_comparison and operation.operator != .in and operation.operator != .not_in) {
        return checker.fail(place, "{f} {s} {f} not implemented", arguments);
    }
    return checker.fail(place, "unknown binary op: {f} {s} {f}", arguments);
}

const LeftRule = struct {
    operation: Operation,
    right: Type,

    fn find(rule: LeftRule, checker: *Checker, left: Type) Error!?Type {
        return find_for_each(checker, rule.right, RightRule{ .operation = rule.operation, .left = left });
    }
};

const RightRule = struct {
    operation: Operation,
    left: Type,

    fn find(rule: RightRule, checker: *Checker, right: Type) Error!?Type {
        if (!rule.operation.operator.is_comparison()) {
            try checker.spend_items(rule.left);
            try checker.spend_items(right);
        }
        const apply = if (rule.operation.is_change) &operations.change else &operations.calculate;
        return apply(checker.heap, rule.operation.operator, rule.left, right, checker.is_strict);
    }
};

/// A type beside an operator in a failure. A union has parentheses, because `|` is an operator too.
const Operand = struct {
    type: Type,

    pub fn format(operand: Operand, writer: *std.Io.Writer) std.Io.Writer.Error!void {
        if (operand.type == .one_of) return writer.print("({f})", .{operand.type});
        try operand.type.format(writer);
    }
};

/// The one result of `find` for each member of the type. It is null when a member that can occur has none.
fn find_for_each(checker: *Checker, self: Type, context: anytype) Error!?Type {
    var joined: ?Type = null;
    for (self.members()) |member| {
        const found = try context.find(checker, member) orelse {
            if (self.is_certain()) return null;
            continue;
        };
        joined = try checker.join(joined orelse .never, found);
    }
    return joined;
}

noinline fn check_unary(checker: *Checker, place: Place, unary: ast.Unary, operand: Type) Error!Type {
    if (unary.operator == .keyword_not) return .boolean;
    return try find_for_each(checker, operand, UnaryRule{ .is_invert = unary.operator == .tilde }) orelse
        checker.fail(place, "unknown unary op: {s} {f}", .{ std.mem.trim(u8, unary.operator.text(), "'"), Operand{ .type = operand } });
}

const UnaryRule = struct {
    is_invert: bool,

    fn find(rule: UnaryRule, _: *Checker, member: Type) Error!?Type {
        if (operations.is_open(member)) return .any;
        return if (member == .integer or member == .float and !rule.is_invert) member else null;
    }
};

/// The type of the elements that a loop goes through. It reports a value without elements.
pub fn item_of(checker: *Checker, place: Place, iterable: Type) Error!Type {
    return try find_for_each(checker, iterable, ItemRule{}) orelse checker.recover(checker.fail(place, "{f} value is not iterable", .{iterable}));
}

const ItemRule = struct {
    fn find(_: ItemRule, checker: *Checker, member: Type) Error!?Type {
        try checker.spend_items(member);
        return operations.item_of(checker.heap, member, checker.is_strict);
    }
};

// Parts.

noinline fn check_index(checker: *Checker, place: Place, object: Type, index: ast.Index) Error!Type {
    const key = try infer(checker, index.index);
    const index_value = place_of(index.index);
    try checker.spend_pairs(object, key);
    return try find_for_each(checker, object, IndexRule{ .key = key, .place = index_value }) orelse {
        if (object == .tuple and key == .integer) return checker.fail(place, "index {d} out of range of {f}", .{ index_value.?, object });
        return checker.fail(place, "unhandled index operation {f}[{f}]", .{ Operand{ .type = object }, key });
    };
}

/// The integer that the source writes, also with a minus.
fn place_of(expression: *const Expression) ?i64 {
    switch (expression.data) {
        .constant => |constant| return constant.to_i64(),
        .unary => |unary| {
            if (unary.operator != .minus or unary.operand.data != .constant) return null;
            return std.math.negate(unary.operand.data.constant.to_i64() orelse return null) catch null;
        },
        else => return null,
    }
}

const IndexRule = struct {
    key: Type,
    place: ?i64,

    fn find(rule: IndexRule, checker: *Checker, object: Type) Error!?Type {
        if (object == .dict) return operations.element_of(checker.heap, object, rule.key, null, checker.is_strict);
        return find_for_each(checker, rule.key, PlaceRule{ .object = object, .place = rule.place });
    }
};

const PlaceRule = struct {
    object: Type,
    place: ?i64,

    fn find(rule: PlaceRule, checker: *Checker, key: Type) Error!?Type {
        if (rule.place == null) try checker.spend_items(rule.object);
        return operations.element_of(checker.heap, rule.object, key, rule.place, checker.is_strict);
    }
};

noinline fn check_slice(checker: *Checker, place: Place, object: Type, slice: *const ast.Slice) Error!Type {
    for ([_]?*const Expression{ slice.start, slice.stop, slice.step }) |bound| {
        const expression = bound orelse continue;
        const found = try infer(checker, expression);
        if (!relations.fits(found, comptime .optional(.integer))) try checker.report(expression.place(), "{f}: got {f}, want {f}", .{ message.phrase("slice index", ""), message.got(found), message.want("int") });
    }
    return try find_for_each(checker, object, SliceRule{}) orelse checker.fail(place, "invalid slice operand {f}", .{object});
}

const SliceRule = struct {
    fn find(_: SliceRule, checker: *Checker, member: Type) Error!?Type {
        try checker.spend_items(member);
        return operations.slice_of(checker.heap, member, checker.is_strict);
    }
};

noinline fn check_dot(checker: *Checker, place: Place, object: Type, name: []const u8) Error!Type {
    try spend_fields(checker, object, name);
    if (try find_for_each(checker, object, AttributeRule{ .name = name })) |found| return found;
    const near = if (checker.keeps_message()) find_near_attribute(object, name) else null;
    if (near) |found| return checker.fail(place, "{f} has no .{s} field or method (did you mean .{f}?)", .{ object, name, message.suggestion(found) });
    return checker.fail(place, "{f} has no .{s} field or method", .{ object, name });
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

const AttributeRule = struct {
    name: []const u8,

    fn find(rule: AttributeRule, checker: *Checker, member: Type) Error!?Type {
        const found = attribute_of(rule.name, member) orelse return null;
        if (kind_of(member) == null or !found.function.is_generic) return found;
        return .{ .function = try checker_call.bind_receiver(checker, found.function, member) };
    }
};
