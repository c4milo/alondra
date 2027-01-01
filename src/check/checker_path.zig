//! What a condition tells about an access path: a variable with fields of structs and elements of tuples after it, such as
//! `s.port` after `if s.port != None`. Structs and tuples never change, so a path has the same value until the variable
//! gets another one. A list or a dict can change, so a condition tells nothing about its elements.
//!
//! A path has a `Binding` of its own. So a branch, a loop and an assignment treat its type as that of a variable. A path
//! whose `Binding.current` is `any` has the type that the variable gives it.
const std = @import("std");
const ast = @import("../syntax/ast.zig");
const checker_expression = @import("checker_expression.zig");
const checker_module = @import("checker.zig");
const evaluator_module = @import("../run/evaluator.zig");
const limits = @import("../limits.zig");
const relations = @import("../types/relations.zig");
const type_module = @import("../types/type.zig");

const Binding = ast.Binding;
const Checker = checker_module.Checker;
const Error = evaluator_module.Error;
const Expression = ast.Expression;
const Type = type_module.Type;

/// A variable or an access path, with its type at this place.
pub const Reference = struct { binding: *Binding, type: Type };

/// The variable or the access path that the expression reads. Null for any other expression.
pub fn find_reference(checker: *Checker, expression: *const Expression) Error!?Reference {
    return follow(checker, expression, limits.access_path_max);
}

fn follow(checker: *Checker, expression: *const Expression, depth: usize) Error!?Reference {
    if (expression.data == .identifier) {
        const binding = expression.data.identifier.binding.?;
        return .{ .binding = binding, .type = try checker.read(binding) };
    }
    const step = step_of(expression) orelse return null;
    if (depth == 0) return null;
    try checker.evaluator.spend(1);
    const whole = try follow(checker, step.object, depth - 1) orelse return null;
    if (!never_changes(whole.type)) return null;
    const given = try checker_expression.type_of_part(checker, whole.type, step.key) orelse return null;
    const path = try find(checker, whole.binding, step.key) orelse try create(checker, whole.binding, step.key);
    return .{ .binding = &path.binding, .type = try narrowed(checker, &path.binding, given) };
}

/// The type of the expression here. `given` is the type that the whole value gives it.
pub fn read(checker: *Checker, expression: *const Expression, given: Type) Error!Type {
    const binding = try find_binding(checker, expression, limits.access_path_max) orelse return given;
    return narrowed(checker, binding, given);
}

fn find_binding(checker: *Checker, expression: *const Expression, depth: usize) Error!?*Binding {
    if (expression.data == .identifier) return expression.data.identifier.binding.?;
    const step = step_of(expression) orelse return null;
    if (depth == 0) return null;
    const whole = try find_binding(checker, step.object, depth - 1) orelse return null;
    const path = try find(checker, whole, step.key) orelse return null;
    return &path.binding;
}

/// The members of `given` that the conditions left. A later condition can also narrow `given`, by the whole value.
fn narrowed(checker: *Checker, binding: *const Binding, given: Type) Error!Type {
    const known = binding.current.?;
    if (known == .any) return given;
    if (known == .never) return type_in_dead_branch(checker, given);
    try checker.spend_pairs(known, given);
    // After a branch, the joined type is uncertain. The members of `given` are as certain as before it.
    const left = try relations.filter(checker.heap, given, known, Checker.has_member_for);
    if (left == .one_of) return left;
    const kept = try relations.filter(checker.heap, known, given, fits_given);
    return if (kept == .never) type_in_dead_branch(checker, given) else kept;
}

/// The type of a path that no value fits, so the code here does not run. With strict types, an assignment here must not
/// give a variable the type `any`, which hides an error after the branch.
fn type_in_dead_branch(checker: *const Checker, given: Type) Type {
    return if (checker.is_strict) given else .any;
}

fn fits_given(given: Type, member: Type) bool {
    return relations.fits(member, given);
}

/// Forgets what the conditions told about the paths of the variable, because it gets another value.
pub fn forget_paths(checker: *Checker, binding: *const Binding) Error!void {
    return set_known_paths(checker, binding, .any);
}

/// Gives the type to each path of the variable that a condition told something about.
pub fn set_known_paths(checker: *Checker, binding: *const Binding, found: Type) Error!void {
    var next = binding.paths;
    while (next) |path| : (next = path.next) {
        try checker.evaluator.spend(1);
        if (path.binding.current.? != .any) try checker.set(&path.binding, found);
        try set_known_paths(checker, &path.binding, found);
    }
}

const Step = struct { object: *const Expression, key: ast.AccessPath.Key };

fn step_of(expression: *const Expression) ?Step {
    return switch (expression.data) {
        .dot => |dot| .{ .object = dot.object, .key = .{ .field = dot.symbol } },
        .index => |index| .{ .object = index.object, .key = .{ .element = checker_expression.place_of(index.index) orelse return null } },
        else => null,
    };
}

/// Whether the fields and the elements of each value of the type stay the same.
fn never_changes(self: Type) bool {
    for (self.members()) |member| switch (member) {
        .record, .tuple, .sequence, .none => {},
        else => return false,
    };
    return true;
}

fn find(checker: *Checker, whole: *const Binding, key: ast.AccessPath.Key) Error!?*ast.AccessPath {
    var next = whole.paths;
    while (next) |path| : (next = path.next) {
        if (std.meta.eql(path.key, key)) return path;
        try checker.evaluator.spend(1);
    }
    return null;
}

fn create(checker: *Checker, whole: *Binding, key: ast.AccessPath.Key) Error!*ast.AccessPath {
    const path = try checker.heap.create(ast.AccessPath, 0, .{
        .key = key,
        .binding = .{ .symbol = whole.symbol, .kind = .local, .owner = null, .position = whole.position, .current = .any },
        .next = whole.paths,
    });
    whole.paths = path;
    return path;
}
