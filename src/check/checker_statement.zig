//! The checker's half for statements.
const std = @import("std");
const ast = @import("../syntax/ast.zig");
const checker_expression = @import("checker_expression.zig");
const checker_module = @import("checker.zig");
const checker_narrow = @import("checker_narrow.zig");
const evaluator_module = @import("../run/evaluator.zig");
const limits = @import("../limits.zig");
const operations = @import("../types/operations.zig");
const relations = @import("../types/relations.zig");
const type_module = @import("../types/type.zig");

const Checker = checker_module.Checker;
const Error = evaluator_module.Error;
const Expression = ast.Expression;
const Statement = ast.Statement;
const Type = type_module.Type;

pub fn check_all(checker: *Checker, statements: []const *Statement) Error!void {
    for (statements) |statement| try check(checker, statement);
}

fn check(checker: *Checker, statement: *const Statement) Error!void {
    check_statement(checker, statement) catch |err| try checker.skip(err);
}

fn check_statement(checker: *Checker, statement: *const Statement) Error!void {
    switch (statement.data) {
        // A call of `fail` does not return.
        .expression => |expression| if (try checker_expression.infer(checker, expression) == .never) {
            checker.is_reachable = false;
        },
        .assign => |assign| try check_assign(checker, assign),
        .augment => |augment| try check_augment(checker, statement.position, augment),
        .def => |function| try check_def(checker, function),
        .@"return" => |value| try check_return(checker, statement.position, value),
        .@"if" => |branch| try check_if(checker, branch),
        .@"for" => |loop| try check_for(checker, loop),
        .@"break", .@"continue" => {
            try save_loop_states(checker);
            checker.is_reachable = false;
        },
        .load, .pass => {},
    }
}

fn check_assign(checker: *Checker, assign: ast.Assign) Error!void {
    if (assign.annotation) |annotation| try declare(checker, assign.target, annotation);
    const declared = if (assign.target.data == .identifier) assign.target.data.identifier.binding.?.declared else null;
    const found = try checker_expression.check(checker, assign.value, declared);
    try assign_target(checker, assign.target, assign.value.position, found);
}

/// Gives the variable the type of its annotation.
fn declare(checker: *Checker, target: *const Expression, annotation: Type) Error!void {
    if (target.data != .identifier) return checker.fail(target.position, "only a variable can have a type here", .{});
    const binding = target.data.identifier.binding.?;
    const name = target.data.identifier.symbol.text();
    if (binding.declared) |known| {
        if (relations.is_equal(known, annotation)) return;
        return checker.fail(target.position, "{s} already has the type {f}", .{ name, known });
    }
    if (binding.assigned != .never) return checker.fail(target.position, "{s} already has a value: its first assignment must give the type", .{name});
    binding.declared = annotation;
}

/// `position` is that of the value.
pub fn assign_target(checker: *Checker, target: *const Expression, position: u32, found: Type) Error!void {
    switch (target.data) {
        .identifier => |identifier| try checker.assign(identifier.binding.?, position, found),
        .tuple, .list => |targets| for (targets, 0..) |item, place| {
            try assign_target(checker, item, position, try unpack(checker, position, found, place, targets.len));
        },
        .index => |index| try store(checker, target.position, index, position, found),
        .dot => |dot| _ = try checker_expression.infer(checker, dot.object),
        else => unreachable,
    }
}

/// The type of one of the `count` parts of a value.
fn unpack(checker: *Checker, position: u32, found: Type, place: usize, count: usize) Error!Type {
    var joined: Type = .never;
    var is_wrong = false;
    for (found.members()) |member| {
        const part: ?Type = if (member == .tuple)
            if (member.tuple.len == count) member.tuple[place] else null
        else
            try operations.item_of(checker.heap, member, checker.is_strict);
        if (part) |known| joined = try checker.join(joined, known) else is_wrong = true;
    }
    if (!is_wrong or !found.is_certain() and joined != .never) return joined;
    return refuse_unpack(checker, position, found, count);
}

fn refuse_unpack(checker: *Checker, position: u32, found: Type, count: usize) Error {
    if (found != .tuple) return checker.fail(position, "got {f} in sequence assignment", .{found});
    const which = if (found.tuple.len > count) "many" else "few";
    return checker.fail(position, "too {s} values to unpack (got {d}, want {d})", .{ which, found.tuple.len, count });
}

/// `object[index] = value`, where the value has the type `found`.
fn store(checker: *Checker, sign: u32, index: ast.Index, position: u32, found: Type) Error!void {
    const object = try checker_expression.infer(checker, index.object);
    const key = try checker_expression.infer(checker, index.index);
    var can_store = false;
    for (object.members()) |member| {
        const wanted = entry_of(member);
        const is_right = if (wanted) |entry| relations.fits(key, entry.key) and relations.fits(found, entry.value) else false;
        can_store = can_store or is_right;
        if (is_right or !object.is_certain()) continue;
        const entry = wanted orelse break;
        try checker.expect(index.index.position, key, entry.key, .key);
        try checker.expect(position, found, entry.value, .value);
    } else if (can_store) return;
    return checker.fail(sign, "{f} value does not support item assignment", .{object});
}

/// What an assignment to an element takes, or null for a value whose elements never change.
fn entry_of(member: Type) ?type_module.Entry {
    return switch (member) {
        .any, .never => relations.any_entry,
        .list => |item| .{ .key = .integer, .value = item.* },
        .dict => |entry| entry.*,
        else => null,
    };
}

fn check_augment(checker: *Checker, position: u32, augment: ast.Augment) Error!void {
    const before = try checker_expression.infer(checker, augment.target);
    // A list or a dict takes elements of its own types, so those are what the value should have.
    const wanted = if (before == .list or before == .dict) before else null;
    const value = try checker_expression.check(checker, augment.value, wanted);
    const operation: checker_expression.Operation = .{ .operator = augment.operator, .is_change = true };
    const found = try checker_expression.calculate(checker, position, operation, before, value);
    try assign_target(checker, augment.target, augment.value.position, found);
}

fn check_return(checker: *Checker, position: u32, value: ?*const Expression) Error!void {
    defer checker.is_reachable = false;
    const function = checker.function;
    const name = if (function.symbol) |symbol| symbol.text() else "the function";
    const wanted = function.result;
    if (value) |expression| {
        const found = try checker_expression.check(checker, expression, wanted);
        try checker.expect(expression.position, found, wanted orelse .any, .{ .result = name });
    } else try checker.expect(position, .none, wanted orelse .any, .{ .result = name });
}

// Functions.

/// Reads the head of a function. Its body comes later.
fn check_def(checker: *Checker, function: *ast.Function) Error!void {
    if (checker.is_strict) try require_annotations(checker, function);
    const signature = try read_head(checker, function);
    try checker.assign(function.binding.?, function.position, .{ .function = signature });
}

fn require_annotations(checker: *Checker, function: *const ast.Function) Error!void {
    const name = function.symbol.?.text();
    for (function.parameters) |parameter| {
        const symbol = parameter.symbol orelse continue;
        if (parameter.annotation == null) return checker.fail(parameter.position, "{s}: parameter {s} needs a type", .{ name, symbol.text() });
    }
    if (function.result == null) return checker.fail(function.position, "{s} needs the type of its result, such as -> None", .{name});
}

pub fn read_head(checker: *Checker, function: *ast.Function) Error!*const type_module.Signature {
    for (function.parameters) |parameter| {
        const default = parameter.default orelse continue;
        const wanted = parameter.annotation orelse .any;
        const found = try checker_expression.check(checker, default, wanted);
        try checker.expect(default.position, found, wanted, .{ .variable = parameter.symbol.?.text() });
    }
    // A loop around the definition brings the checker here again.
    if (function.signature) |known| return known;
    const parameters = try checker.heap.allocate_array(type_module.Parameter, function.parameters.len);
    var len: usize = 0;
    var has_rest = false;
    for (function.parameters) |parameter| {
        has_rest = has_rest or parameter.kind == .rest;
        const symbol = parameter.symbol orelse continue;
        const wanted = parameter.annotation orelse .any;
        parameters[len] = .{ .name = symbol.text(), .type = wanted, .is_required = parameter.is_required(), .kind = switch (parameter.kind) {
            .plain => if (has_rest) .named else .plain,
            .rest => .rest,
            .options => .options,
        } };
        len += 1;
    }
    const signature = try checker.heap.create(type_module.Signature, 0, .{
        .parameters = parameters[0..len],
        .result = function.result orelse .any,
        .is_from_file = true,
    });
    function.signature = signature;
    try checker.functions.push(checker.heap, function);
    return signature;
}

// Branches and loops.

fn check_if(checker: *Checker, branch: ast.If) Error!void {
    _ = checker_expression.infer(checker, branch.condition) catch |err| try checker.skip(err);
    const mark = checker.trail.len;
    const states_mark = checker.states.len;
    const was_reachable = checker.is_reachable;
    try checker_narrow.assume(checker, branch.condition, true);
    try check_all(checker, branch.then);
    const is_then_open = checker.is_reachable;
    try checker.save_states(&checker.states, mark);
    checker.undo(mark);
    checker.is_reachable = was_reachable;
    try checker_narrow.assume(checker, branch.condition, false);
    try check_all(checker, branch.otherwise);
    const is_otherwise_open = checker.is_reachable;
    checker.is_reachable = is_then_open or is_otherwise_open;
    if (is_then_open and is_otherwise_open) return checker.join_branches(mark, states_mark);
    if (is_then_open) {
        checker.undo(mark);
        for (checker.states.items[states_mark..checker.states.len]) |state| try checker.set(state.binding, state.type);
    }
    checker.states.len = states_mark;
}

/// Adds what the variables are here to the states that the loop can end a turn with.
fn save_loop_states(checker: *Checker) Error!void {
    // A break at the top of a file has no loop, and the resolver refuses it.
    if (checker.is_reachable) try checker.save_states(&checker.loop_states, checker.loop_mark.?);
}

/// Finds the types that the variables have at the start of any turn, and then checks the body with them. The code
/// after the loop sees the types from before the loop and those of every turn.
fn check_for(checker: *Checker, loop: *const ast.For) Error!void {
    const iterable = try checker_expression.infer(checker, loop.iterable);
    const item = try checker_expression.item_of(checker, loop.iterable.position, iterable);
    const outer = checker.loop_mark;
    const was_quiet = checker.is_quiet;
    checker.loop_depth += 1;
    defer {
        checker.loop_depth -= 1;
        checker.loop_mark = outer;
        checker.is_quiet = was_quiet;
    }
    const mark = checker.loop_states.len;
    defer checker.loop_states.len = mark;
    checker.is_quiet = true;
    const is_followed = checker.loop_depth <= limits.loop_depth_max;
    if (!is_followed and checker.is_strict) {
        checker.is_quiet = was_quiet;
        return checker.fail(loop.iterable.position, "the checker follows loops up to {d} deep: move this one to a function", .{limits.loop_depth_max});
    }
    const passes = if (is_followed) limits.loop_passes_max else 1;
    for (1..passes + 1) |pass| {
        checker.loop_states.len = mark;
        try check_turn(checker, loop, item);
        const states = checker.loop_states.items[mark..checker.loop_states.len];
        const changed = try join_turns(checker, states) orelse break;
        if (pass < passes) continue;
        checker.is_quiet = was_quiet;
        try forget(checker, loop.iterable.position, changed, states);
    }
    checker.is_quiet = was_quiet;
    if (!was_quiet and is_followed) try check_turn(checker, loop, item);
}

/// Reads the body once, and adds what the variables are at its ends to `loop_states`.
fn check_turn(checker: *Checker, loop: *const ast.For, item: Type) Error!void {
    const was_reachable = checker.is_reachable;
    defer checker.is_reachable = was_reachable;
    checker.loop_mark = checker.trail.len;
    assign_target(checker, loop.target, loop.iterable.position, item) catch |err| try checker.skip(err);
    try check_all(checker, loop.body);
    try save_loop_states(checker);
    checker.undo(checker.loop_mark.?);
}

/// Joins the ends of the turns with the types from before the loop. Returns a variable whose type that changed.
fn join_turns(checker: *Checker, states: []const checker_module.State) Error!?*ast.Binding {
    var changed: ?*ast.Binding = null;
    for (states) |state| {
        const before = try checker.read_unchanged(state.binding);
        const joined = try checker.join(before, state.type);
        if (relations.is_equal(joined, before)) continue;
        try checker.set(state.binding, joined);
        changed = state.binding;
    }
    return changed;
}

/// Gives up on the types of the variables that the loop changes, because that of `changed` still grows or the loop
/// is too deep.
fn forget(checker: *Checker, position: u32, changed: *const ast.Binding, states: []const checker_module.State) Error!void {
    if (checker.is_strict and changed.declared == null) {
        return checker.fail(position, "cannot find the type of {s} in this loop: give it an annotation where it first gets a value", .{changed.symbol.text()});
    }
    for (states) |state| {
        const binding = state.binding;
        if (binding.declared == null) binding.assigned = .any;
        try checker.set(binding, binding.declared orelse .any);
    }
}
