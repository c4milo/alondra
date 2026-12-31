//! The checker's half for statements.
const std = @import("std");
const ast = @import("../syntax/ast.zig");
const checker_expression = @import("checker_expression.zig");
const checker_module = @import("checker.zig");
const checker_narrow = @import("checker_narrow.zig");
const evaluator_module = @import("../run/evaluator.zig");
const failure = @import("../run/failure.zig");
const limits = @import("../limits.zig");
const message = @import("../run/message.zig");
const operations = @import("../types/operations.zig");
const relations = @import("../types/relations.zig");
const type_module = @import("../types/type.zig");

const Checker = checker_module.Checker;
const Error = evaluator_module.Error;
const Expression = ast.Expression;
const Statement = ast.Statement;
const Type = type_module.Type;
const Place = failure.Place;

pub fn check_all(checker: *Checker, statements: []const *Statement) Error!void {
    for (statements) |statement| try check(checker, statement);
}

fn check(checker: *Checker, statement: *const Statement) Error!void {
    check_statement(checker, statement) catch |err| try checker.skip(err);
}

fn check_statement(checker: *Checker, statement: *const Statement) Error!void {
    try checker.evaluator.spend(1);
    switch (statement.data) {
        // A call of `fail` does not return.
        .expression => |expression| if (try checker_expression.infer(checker, expression) == .never) {
            checker.is_reachable = false;
        },
        .assign => |assign| try check_assign(checker, assign),
        .augment => |augment| try check_augment(checker, .at(statement.position), augment),
        .def => |function| try check_def(checker, function),
        .@"return" => |value| try check_return(checker, .at(statement.position), value),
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
    const errors_before = checker.count_errors();
    if (assign.annotation) |annotation| declare(checker, assign.target, annotation) catch |err| {
        try checker.skip(err);
        _ = try checker_expression.infer(checker, assign.value);
        return assign_unknown(checker, assign.target, assign.value.place());
    };
    const declared = if (assign.target.data == .identifier) assign.target.data.identifier.binding.?.declared else null;
    const found = try checker_expression.check(checker, assign.value, declared);
    try assign_target(checker, assign.target, assign.value.place(), found);
    if (checker.count_errors() > errors_before) try forget_declared(checker, assign.target);
}

/// Assigns `typing.Any` to the target, after a type error in the assignment.
fn assign_unknown(checker: *Checker, target: *const Expression, place: Place) Error!void {
    try assign_target(checker, target, place, .any);
    try forget_declared(checker, target);
}

/// Calls `forget` for each target that has an annotation. The value had a type error, so it does not tell which
/// member of the annotation is in the variable.
fn forget_declared(checker: *Checker, target: *const Expression) Error!void {
    switch (target.data) {
        .identifier => |identifier| {
            const binding = identifier.binding.?;
            if (binding.declared != null) try checker.forget(binding);
        },
        .tuple, .list => |targets| for (targets) |item| try forget_declared(checker, item),
        else => {},
    }
}

/// Gives the variable the type of its annotation.
fn declare(checker: *Checker, target: *const Expression, annotation: Type) Error!void {
    if (target.data != .identifier) return checker.fail(target.place(), "only a variable can have a type here", .{});
    const binding = target.data.identifier.binding.?;
    const name = target.data.identifier.symbol.text();
    if (binding.declared) |known| {
        if (relations.is_equal(known, annotation)) return;
        return checker.fail(target.place(), "{s} already has the type {f}", .{ name, known });
    }
    if (binding.assigned != .never) return checker.fail(target.place(), "{s} already has a value: its first assignment must give the type", .{name});
    binding.declared = annotation;
}

/// `position` is that of the value.
pub fn assign_target(checker: *Checker, target: *const Expression, place: Place, found: Type) Error!void {
    switch (target.data) {
        .identifier => |identifier| try checker.assign(identifier.binding.?, place, found),
        .tuple, .list => |targets| {
            var source = found;
            for (targets, 0..) |item, i| {
                try checker.evaluator.spend(1);
                const part = unpack(checker, place, source, i, targets.len) catch |err| blk: {
                    // The other targets would fail for the same reason.
                    source = try checker.recover(err);
                    break :blk source;
                };
                try assign_target(checker, item, place, part);
            }
        },
        .index => |index| try store(checker, .at(target.position), index, place, found),
        .dot => |dot| _ = try checker_expression.infer(checker, dot.object),
        else => unreachable,
    }
}

/// The type of one of the `count` parts of a value.
fn unpack(checker: *Checker, place: Place, found: Type, index: usize, count: usize) Error!Type {
    var joined: Type = .never;
    var is_wrong = false;
    for (found.members()) |member| {
        const part: ?Type = if (member == .tuple)
            if (member.tuple.len == count) member.tuple[index] else null
        else
            try operations.item_of(checker.heap, member, checker.is_strict);
        if (part) |known| joined = try checker.join(joined, known) else is_wrong = true;
    }
    if (!is_wrong or !found.is_certain() and joined != .never) return joined;
    return refuse_unpack(checker, place, found, count);
}

fn refuse_unpack(checker: *Checker, place: Place, found: Type, count: usize) Error {
    if (found != .tuple) return checker.fail(place, "got {f} in sequence assignment", .{found});
    const which = if (found.tuple.len > count) "many" else "few";
    return checker.fail(place, "too {s} values to unpack (got {d}, want {d})", .{ which, found.tuple.len, count });
}

/// `object[index] = value`, where the value has the type `found`.
fn store(checker: *Checker, sign: Place, index: ast.Index, place: Place, found: Type) Error!void {
    const object = try checker_expression.infer(checker, index.object);
    const key = try checker_expression.infer(checker, index.index);
    var can_store = false;
    for (object.members()) |member| {
        const wanted = entry_of(member);
        const is_right = if (wanted) |entry| try checker.fits(key, entry.key) and try checker.fits(found, entry.value) else false;
        can_store = can_store or is_right;
        if (is_right or !object.is_certain()) continue;
        const entry = wanted orelse break;
        _ = try checker.expect(index.index.place(), key, entry.key, .key);
        _ = try checker.expect(place, found, entry.value, .value);
        return;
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

fn check_augment(checker: *Checker, place: Place, augment: ast.Augment) Error!void {
    const errors_before = checker.count_errors();
    const before = try checker_expression.infer(checker, augment.target);
    const is_target_valid = checker.count_errors() == errors_before;
    // A list or a dict takes elements of its own types, so those are what the value should have.
    const wanted = if (before == .list or before == .dict) before else null;
    const value = try checker_expression.check(checker, augment.value, wanted);
    const operation: checker_expression.Operation = .{ .operator = augment.operator, .is_change = true };
    const found = checker_expression.calculate(checker, place, operation, before, value) catch |err| {
        _ = try checker.recover(err);
        return if (augment.target.data == .identifier) assign_unknown(checker, augment.target, augment.value.place());
    };
    // An assignment checks the parts of the target again, and would report their errors again.
    if (is_target_valid) try assign_target(checker, augment.target, augment.value.place(), found);
}

fn check_return(checker: *Checker, place: Place, value: ?*const Expression) Error!void {
    defer checker.is_reachable = false;
    const function = checker.function;
    const name = if (function.symbol) |symbol| symbol.text() else "the function";
    const wanted = function.result;
    if (value) |expression| {
        const found = try checker_expression.check(checker, expression, wanted);
        _ = try checker.expect(expression.place(), found, wanted orelse .any, .{ .result = name });
    } else _ = try checker.expect(place, .none, wanted orelse .any, .{ .result = name });
}

// Functions.

/// Reads the head of a function. Its body comes later.
fn check_def(checker: *Checker, function: *ast.Function) Error!void {
    if (checker.is_strict) try require_annotations(checker, function);
    const signature = try read_head(checker, function);
    try checker.assign(function.binding.?, .at(function.position), .{ .function = signature });
}

fn require_annotations(checker: *Checker, function: *const ast.Function) Error!void {
    const name = function.symbol.?.text();
    for (function.parameters) |parameter| {
        const symbol = parameter.symbol orelse continue;
        if (parameter.annotation == null) try checker.report(.at(parameter.position), "{f}: parameter {f} needs a type", .{ message.function(name), message.parameter(symbol.text()) });
    }
    if (function.result == null) try checker.report(.at(function.position), "{f} needs the type of its result, such as -> None", .{message.function(name)});
}

pub fn read_head(checker: *Checker, function: *ast.Function) Error!*const type_module.Signature {
    for (function.parameters) |parameter| {
        const default = parameter.default orelse continue;
        const wanted = parameter.annotation orelse .any;
        const found = try checker_expression.check(checker, default, wanted);
        _ = try checker.expect(default.place(), found, wanted, .{ .variable = parameter.symbol.?.text() });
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
        parameters[len] = .{ .name = symbol.text(), .type = wanted, .position = parameter.position, .is_required = parameter.is_required(), .kind = switch (parameter.kind) {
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
        .file = checker.evaluator.file_name(),
        .position = function.position,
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

/// Adds what the variables are here to the states that an iteration of the loop can end with.
fn save_loop_states(checker: *Checker) Error!void {
    // A break at the top of a file has no loop, and the resolver refuses it.
    if (checker.is_reachable) try checker.save_states(&checker.loop_states, checker.loop_mark.?);
}

/// Finds the types that the variables have at the start of any iteration, and then checks the body with them. The
/// code after the loop sees the types from before the loop and those of every iteration.
fn check_for(checker: *Checker, loop: *const ast.For) Error!void {
    const iterable = try checker_expression.infer(checker, loop.iterable);
    const item = try checker_expression.item_of(checker, loop.iterable.place(), iterable);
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
    const is_followed = checker.loop_depth <= limits.loop_depth_max;
    if (!is_followed and checker.is_strict and !was_quiet) {
        try checker.report(loop.iterable.place(), "the checker follows loops up to {d} deep: move this one to a function", .{limits.loop_depth_max});
    }
    checker.is_quiet = true;
    const passes = if (is_followed) limits.loop_passes_max else 1;
    for (1..passes + 1) |pass| {
        checker.loop_states.len = mark;
        try check_pass(checker, loop, item);
        const states = checker.loop_states.items[mark..checker.loop_states.len];
        const changed = try join_iterations(checker, states) orelse break;
        if (pass < passes) continue;
        checker.is_quiet = was_quiet;
        // A loop that is too deep has its own error.
        if (is_followed) try report_growing_type(checker, loop.iterable.place(), changed);
        for (states) |state| try checker.widen(state.binding);
    }
    checker.is_quiet = was_quiet;
    if (was_quiet or !is_followed) return;
    checker.loop_states.len = mark;
    try check_final_pass(checker, loop, item);
}

/// Reads the body with the types that the quiet passes found, and reports its errors.
fn check_final_pass(checker: *Checker, loop: *const ast.For, item: Type) Error!void {
    const errors_before = checker.count_errors();
    const mark = checker.loop_states.len;
    try check_pass(checker, loop, item);
    if (checker.count_errors() == errors_before) return;
    // The quiet passes stop at a statement with a type error, so they do not know which types it assigns.
    for (checker.loop_states.items[mark..checker.loop_states.len]) |state| try checker.forget(state.binding);
}

/// Reads the body once, and adds what the variables are at its ends to `loop_states`.
fn check_pass(checker: *Checker, loop: *const ast.For, item: Type) Error!void {
    const was_reachable = checker.is_reachable;
    defer checker.is_reachable = was_reachable;
    checker.loop_mark = checker.trail.len;
    assign_target(checker, loop.target, loop.iterable.place(), item) catch |err| try checker.skip(err);
    try check_all(checker, loop.body);
    try save_loop_states(checker);
    checker.undo(checker.loop_mark.?);
}

/// Joins the ends of the iterations with the types from before the loop. Returns a variable whose type that changed.
fn join_iterations(checker: *Checker, states: []const checker_module.State) Error!?*ast.Binding {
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

/// With strict types, reports a variable whose type still changes after the last quiet pass.
fn report_growing_type(checker: *Checker, place: Place, changed: *const ast.Binding) Error!void {
    if (!checker.is_strict or changed.declared != null) return;
    try checker.report(place, "cannot find the type of {s} in this loop: give it an annotation where it first gets a value", .{changed.symbol.text()});
}
