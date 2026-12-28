//! Checks the types of one file before it runs. It follows the code in the order in which it runs, and knows the
//! type of each variable at each place. So `if x == None: return` tells it that `x` is not `None` afterwards.
//!
//! `Binding.current` holds the type of a variable where the checker is. Each change goes to a trail, so the
//! checker can go back to the start of a branch and take the other one. The body of a function comes after all
//! the code around it, because by then the checker has seen each value of the variables that the body shares.
//!
//! With `Dialect.types` as `.optional`, the checker refuses only what must fail. A variable that two branches set
//! to different types passes when one of the types is right, and nothing is known of the elements of a list
//! without an annotation, because any code can append to it. With `.required`, each type must be right.
const std = @import("std");
const ast = @import("../syntax/ast.zig");
const checker_expression = @import("checker_expression.zig");
const checker_statement = @import("checker_statement.zig");
const code_module = @import("../compile/code.zig");
const evaluator_module = @import("../run/evaluator.zig");
const heap_module = @import("../value/heap.zig");
const limits = @import("../limits.zig");
const relations = @import("../types/relations.zig");
const stack_module = @import("../syntax/stack.zig");
const type_module = @import("../types/type.zig");
const value_type = @import("value_type.zig");

const Binding = ast.Binding;
const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Stack = stack_module.Stack;
const Type = type_module.Type;

/// A type that a variable has at the end of a branch.
pub const State = struct { binding: *Binding, type: Type };

/// A loop around the code that the checker reads.
pub const Loop = struct {
    /// Where the trail was when the body began.
    mark: usize,
};

/// What a value is for, as the failure about its type says it.
pub const Role = union(enum) {
    variable: []const u8,
    parameter: struct { function: []const u8, name: []const u8, number: usize },
    result: []const u8,
    item,
    key,
    value,

    pub fn format(role: Role, writer: *std.Io.Writer) std.Io.Writer.Error!void {
        switch (role) {
            .variable => |name| try writer.print("{s}", .{name}),
            .parameter => |parameter| {
                try writer.print("{s}: for parameter ", .{parameter.function});
                if (parameter.name.len > 0) try writer.writeAll(parameter.name) else try writer.print("{d}", .{parameter.number});
            },
            .result => |function| try writer.print("the result of {s}", .{function}),
            .item => try writer.writeAll("an element"),
            .key => try writer.writeAll("a key"),
            .value => try writer.writeAll("a value"),
        }
    }
};

pub const Checker = struct {
    evaluator: *Evaluator,
    heap: *heap_module.Heap,
    /// Whether every type must be right, and every `def` needs annotations.
    is_strict: bool,
    /// The function whose code the checker reads.
    function: *ast.Function,
    /// Whether the code at this place can run: not after a `return`, a `break` or a call of `fail`.
    is_reachable: bool = true,
    loop: ?Loop = null,
    loop_depth: usize = 0,
    /// Whether the checker only looks for the types that the variables of a loop get. A statement that fails then
    /// changes nothing: the types that it needs can come from a later turn.
    is_quiet: bool = false,
    /// Whether the error on its way is a failure of a quiet statement.
    is_refused: bool = false,
    /// What each variable was before its last changes.
    trail: Stack(struct { binding: *Binding, before: ?Type }) = .{},
    /// The ends of the branches of each `if` around this place.
    states: Stack(State) = .{},
    /// The ends of the turns of each loop around this place.
    loop_states: Stack(State) = .{},
    /// The functions whose bodies come later, from `functions_done` on.
    functions: Stack(*ast.Function) = .{},
    functions_done: usize = 0,
    /// The types of the parts of a call or of a display, until they are all known.
    types: Stack(Type) = .{},

    pub fn fail(checker: *Checker, position: u32, comptime format: []const u8, arguments: anytype) Error {
        checker.is_refused = checker.is_quiet;
        return if (checker.is_quiet) error.Failed else checker.evaluator.fail_type(position, format, arguments);
    }

    /// Goes on after a failure of a quiet statement. Any other error ends the check.
    pub fn skip(checker: *Checker, err: Error) Error!void {
        if (!checker.is_refused) return err;
        checker.is_refused = false;
    }

    /// Fails unless a value of the type `found` can have this role.
    pub fn expect(checker: *Checker, position: u32, found: Type, wanted: Type, role: Role) Error!void {
        if (checker.is_quiet or relations.fits(found, wanted)) return;
        return checker.fail(position, "{f}: got {f}, want {f}", .{ role, found, wanted });
    }

    pub fn join(checker: *Checker, left: Type, right: Type) Error!Type {
        const joined = try relations.join(checker.heap, left, right, checker.is_strict);
        const count = joined.members().len;
        // An annotation can have a longer union.
        const is_new = count > left.members().len and count > right.members().len;
        return if (is_new and count > limits.union_members_max) .any else joined;
    }

    // The types of the variables.

    pub fn set(checker: *Checker, binding: *Binding, found: Type) Error!void {
        try checker.trail.push(checker.heap, .{ .binding = binding, .before = binding.current });
        binding.current = found;
    }

    /// Goes back to where the trail had `mark` changes.
    pub fn undo(checker: *Checker, mark: usize) void {
        while (checker.trail.len > mark) {
            checker.trail.len -= 1;
            const change = checker.trail.items[checker.trail.len];
            change.binding.current = change.before;
        }
    }

    /// The type of the variable for the code at this place. Nothing is known of one that has no value yet: such
    /// a use fails when the file runs.
    pub fn read(checker: *Checker, binding: *Binding) Error!Type {
        if (binding.kind == .predeclared and binding.declared == null) {
            binding.declared = try value_type.of(checker.heap, binding.value);
        }
        const found = binding.current orelse binding.declared orelse binding.assigned;
        return if (found == .never) .any else found;
    }

    /// The type of the variable when a branch does not change it. It is `never` for one without a value.
    pub fn read_unchanged(checker: *Checker, binding: *Binding) Error!Type {
        if (binding.current == null and binding.owner == checker.function) return .never;
        return checker.read(binding);
    }

    /// Gives the variable a value of the type `found`.
    pub fn assign(checker: *Checker, binding: *Binding, position: u32, found: Type) Error!void {
        var kept = found;
        if (binding.declared) |declared| {
            try checker.expect(position, found, declared, .{ .variable = binding.symbol.text() });
            kept = try checker.narrow_to(declared, found);
        }
        // A later reading of the loop has all the types.
        if (!checker.is_quiet) binding.assigned = try checker.join(binding.assigned, kept);
        try checker.set(binding, kept);
    }

    /// The members of the declared type that a value of the type `found` can have.
    fn narrow_to(checker: *Checker, declared: Type, found: Type) Error!Type {
        if (found == .any or found == .never) return declared;
        const kept = try relations.filter(checker.heap, declared, found, has_member_for);
        return if (kept == .never) declared else kept;
    }

    fn has_member_for(found: Type, wanted: Type) bool {
        for (found.members()) |member| {
            if (relations.fits(member, wanted)) return true;
        }
        return false;
    }

    // Branches.

    /// Adds to `states` the type of each variable that changed since `mark`.
    pub fn save_states(checker: *Checker, states: *Stack(State), mark: usize) Error!void {
        const changes = checker.trail.items[mark..checker.trail.len];
        // Each `break` of a loop reads the changes of the whole loop.
        try checker.evaluator.spend(changes.len);
        for (changes) |change| {
            try states.push(checker.heap, .{ .binding = change.binding, .type = change.binding.current orelse .never });
        }
    }

    /// Joins the end of a branch, whose states start at `states_mark`, with the end of another one, which is here
    /// and began where the trail had `mark` changes.
    pub fn join_branches(checker: *Checker, mark: usize, states_mark: usize) Error!void {
        const first_end = checker.states.len;
        try checker.save_states(&checker.states, mark);
        checker.undo(mark);
        const first = checker.states.items[states_mark..first_end];
        const second = checker.states.items[first_end..checker.states.len];
        checker.states.len = states_mark;
        for (first) |state| state.binding.joined = state.type;
        for (second) |state| {
            // A variable with two changes has two equal states.
            if (state.binding.is_joined) continue;
            const other = state.binding.joined orelse try checker.read_unchanged(state.binding);
            try checker.set_joined(state.binding, other, state.type);
        }
        for (first) |state| {
            if (!state.binding.is_joined) try checker.set_joined(state.binding, state.type, try checker.read_unchanged(state.binding));
            state.binding.joined = null;
        }
        for (first) |state| state.binding.is_joined = false;
        for (second) |state| state.binding.is_joined = false;
    }

    fn set_joined(checker: *Checker, binding: *Binding, first: Type, second: Type) Error!void {
        try checker.set(binding, try checker.join(first, second));
        binding.is_joined = true;
    }

    // Functions.

    /// Reads the body of the function when the code around it is done.
    pub fn add_function(checker: *Checker, function: *ast.Function) Error!void {
        try checker.functions.push(checker.heap, function);
    }

    fn check_function(checker: *Checker, function: *ast.Function) Error!void {
        checker.function = function;
        checker.is_reachable = true;
        for (function.parameters) |parameter| {
            const binding = parameter.binding orelse continue;
            binding.declared = switch (parameter.kind) {
                .plain => parameter.annotation,
                .rest => try relations.collection(checker.heap, .sequence, parameter.annotation orelse .any),
                .options => try relations.dict(checker.heap, .string, parameter.annotation orelse .any),
            };
            binding.assigned = binding.declared orelse .any;
            try checker.set(binding, binding.assigned);
        }
        switch (function.body) {
            .expression => |expression| _ = try checker_expression.infer(checker, expression),
            .statements => |statements| {
                try checker_statement.check_all(checker, statements);
                const result = function.result orelse return checker.undo(0);
                if (checker.is_reachable and !relations.fits(.none, result)) {
                    return checker.fail(function.position, "{s} can end without a return, and its result is {f}", .{ function.symbol.?.text(), result });
                }
            },
        }
        checker.undo(0);
    }
};

/// Checks the file, and returns the types of its globals for the files that load it.
/// `loaded` has the module of each `load`.
pub fn check(evaluator: *Evaluator, loaded: []const *code_module.Module, file: ast.File) Error![]const Type {
    const heap = &evaluator.heap;
    var checker: Checker = .{
        .evaluator = evaluator,
        .heap = heap,
        .is_strict = evaluator.options.dialect.types == .required,
        .function = file.function,
    };
    for (file.loads, loaded) |load, module| {
        for (load.names) |name| name.binding.?.declared = module.type_of(name.original.text());
    }
    try checker_statement.check_all(&checker, file.function.body.statements);
    const types = try heap.allocate_array(Type, file.function.globals_len);
    for (types, file.function.names.items[0..types.len]) |*kept, symbol| kept.* = try checker.read(symbol.binding.?);
    checker.undo(0);
    while (checker.functions_done < checker.functions.len) : (checker.functions_done += 1) {
        try checker.check_function(checker.functions.items[checker.functions_done]);
    }
    return types;
}
