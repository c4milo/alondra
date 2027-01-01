//! Checks the types of one file before it runs. It follows the code in the order in which it runs, and knows the
//! type of each variable at each place. So `if x == None: return` tells it that `x` is not `None` afterwards.
//!
//! `Binding.current` holds the type of a variable where the checker is. Each change goes to a trail, so the
//! checker can go back to the start of a branch and take the other one. The body of a function comes after all
//! the code around it, because by then the checker has seen each value of the variables that the body shares.
//!
//! With `Dialect.types` as `.optional`, a value must fit each annotation, and code must be right for each type of a
//! union that an annotation gives. For a type that the checker finds itself, it refuses only what fails for every
//! member. So a variable that two branches set to different types passes when one of the types is right. The checker
//! knows nothing of the elements of a list without an annotation, because any code can append to it. With
//! `.required`, each type must be right.
const std = @import("std");
const ast = @import("../syntax/ast.zig");
const checker_expression = @import("checker_expression.zig");
const checker_path = @import("checker_path.zig");
const checker_statement = @import("checker_statement.zig");
const code_module = @import("../compile/code.zig");
const evaluator_module = @import("../run/evaluator.zig");
const failing = @import("../run/failing.zig");
const failure = @import("../run/failure.zig");
const heap_module = @import("../value/heap.zig");
const limits = @import("../limits.zig");
const message = @import("../run/message.zig");
const relations = @import("../types/relations.zig");
const stack_module = @import("../syntax/stack.zig");
const token = @import("../syntax/token.zig");
const type_module = @import("../types/type.zig");
const value_type = @import("value_type.zig");

const Binding = ast.Binding;
const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Stack = stack_module.Stack;
const Type = type_module.Type;
const Place = failure.Place;
const Range = token.Range;

/// The pairs of parts of two types that count as one step.
const step_pairs = 64;
/// Where the count of the parts of a type stops. Only the type of a `def` can have more.
const parts_max = limits.type_parts_max + 1;
/// The bytes of a name that count as one comparison.
const name_block = 64;

/// A type that a variable has at the end of a branch.
pub const State = struct { binding: *Binding, type: Type };

/// What a value is for, as the failure about its type says it.
pub const Role = union(enum) {
    variable: []const u8,
    /// `index` counts the arguments, for a parameter without a name.
    parameter: struct { function: []const u8, name: []const u8, index: usize },
    result: []const u8,
    item,
    key,
    value,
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
    /// Where the trail was when the body of the innermost loop began.
    loop_mark: ?usize = null,
    loop_depth: usize = 0,
    /// Whether the checker only looks for the types that the variables of a loop get. A statement that fails then
    /// changes nothing: the types that it needs can come from a later iteration.
    is_quiet: bool = false,
    /// Whether the `error.Failed` that `fail` returned is a type error, so that the checker can go on after it.
    is_recoverable: bool = false,
    /// What each variable was before its last changes.
    trail: Stack(struct { binding: *Binding, before: ?Type }) = .{},
    /// The ends of the branches of each `if` around this place.
    states: Stack(State) = .{},
    /// The ends of the iterations of each loop around this place.
    loop_states: Stack(State) = .{},
    /// The functions whose bodies the checker reads when the code around them is done.
    functions: Stack(*ast.Function) = .{},
    /// The pairs of parts of types that the checker has compared since the last step that they took.
    pairs: u64 = 0,
    /// The innermost call whose arguments the checker reads.
    call: ?Range = null,
    /// The types of the parts of a call or of a display, until they are all known.
    types: Stack(Type) = .{},

    /// Adds a type error, unless the checker is quiet. The caller goes on after it with `recover` or `skip`.
    pub fn fail(checker: *Checker, place: Place, comptime format: []const u8, arguments: anytype) Error {
        if (!checker.is_quiet) failing.add_type_error(checker.evaluator, place, format, arguments) catch |err| return err;
        checker.is_recoverable = true;
        return error.Failed;
    }

    /// Adds a type error and returns, so that the caller continues. When the checker is quiet, it returns the error
    /// instead.
    pub fn report(checker: *Checker, place: Place, comptime format: []const u8, arguments: anytype) Error!void {
        _ = try checker.recover(checker.fail(place, format, arguments));
    }

    /// Returns `typing.Any` as the type of an expression that has a type error, so that its uses give no more errors.
    /// When the checker is quiet, it returns the error instead.
    pub fn recover(checker: *Checker, err: Error) Error!Type {
        if (checker.is_quiet) return err;
        try checker.skip(err);
        return .any;
    }

    /// Whether a type error that is found now keeps its message. When it does not, the search for the known name that a
    /// wrong one looks like has no use, and it takes long for many names.
    pub fn keeps_message(checker: *const Checker) bool {
        return !checker.is_quiet and !checker.evaluator.type_errors.is_full();
    }

    pub fn count_errors(checker: *const Checker) usize {
        return checker.evaluator.type_errors.count();
    }

    /// Clears a type error, so that the check can go on. Returns any other error, which ends the check.
    pub fn skip(checker: *Checker, err: Error) Error!void {
        if (!checker.is_recoverable) return err;
        checker.is_recoverable = false;
    }

    /// Reports a value whose type `found` does not fit its role. Returns the type that the checker goes on with.
    pub fn expect(checker: *Checker, place: Place, found: Type, wanted: Type, role: Role) Error!Type {
        if (checker.is_quiet or try checker.fits(found, wanted)) return found;
        try checker.report_mismatch(place, message.got(found), message.want(wanted), role);
        return wanted;
    }

    fn report_mismatch(checker: *Checker, place: Place, got: anytype, want: anytype, role: Role) Error!void {
        const part = checker.argument_place(place.offset, place.range);
        switch (role) {
            .variable => |name| try checker.report(place, "{f}: got {f}, want {f}", .{ message.subject(name), got, want }),
            .result => |name| try checker.report(place, "{f}: got {f}, want {f}", .{ message.phrase("the result of ", name), got, want }),
            .item => try checker.report(part, "{f}: got {f}, want {f}", .{ message.phrase("an element", ""), got, want }),
            .key => try checker.report(part, "{f}: got {f}, want {f}", .{ message.phrase("a key", ""), got, want }),
            .value => try checker.report(part, "{f}: got {f}, want {f}", .{ message.phrase("a value", ""), got, want }),
            .parameter => |parameter| if (parameter.name.len > 0) {
                try checker.report(place, "{f}: for parameter {f}: got {f}, want {f}", .{ message.function(parameter.function), message.parameter(parameter.name), got, want });
            } else {
                try checker.report(place, "{f}: for parameter {f}: got {f}, want {f}", .{ message.function(parameter.function), message.parameter(parameter.index), got, want });
            },
        }
    }

    /// The place of an error in an argument of the innermost call.
    pub fn argument_place(checker: *const Checker, offset: u32, range: ?Range) Place {
        return .{ .offset = offset, .range = range, .call = checker.call };
    }

    pub fn fits(checker: *Checker, given: Type, wanted: Type) Error!bool {
        try checker.spend_pairs(given, wanted);
        return relations.fits(given, wanted);
    }

    /// Counts the steps of a comparison of two types, which can compare each part of one with each part of the other.
    pub fn spend_pairs(checker: *Checker, left: Type, right: Type) Error!void {
        const a = type_module.measure(left, parts_max);
        const b = type_module.measure(right, parts_max);
        // The names of the fields of one struct meet those of each struct in the other type.
        const names = @min(a.name_bytes / name_block * b.parts, b.name_bytes / name_block * a.parts);
        try checker.count_pairs(a.parts * b.parts + names);
    }

    /// Counts the steps of an operation that reads each part of the type once.
    pub fn spend_parts(checker: *Checker, self: Type) Error!void {
        try checker.count_pairs(type_module.count_parts(self, parts_max));
    }

    /// Counts the steps to find one type for all items of a tuple. The checker compares each item with the union of
    /// those before it. A union that it makes has a limit, so the count uses that.
    pub fn spend_items(checker: *Checker, self: Type) Error!void {
        if (self != .tuple) return;
        const size = type_module.measure(self, parts_max);
        try checker.count_pairs((size.parts + size.name_bytes / name_block) * limits.union_members_max);
    }

    /// Counts the steps to look for a name among `count` others. A short name takes none.
    pub fn spend_names(checker: *Checker, count: usize, name: []const u8) Error!void {
        if (name.len >= name_block) try checker.evaluator.spend(count * (name.len / name_block));
    }

    /// The pairs that do not fill a step count for the next comparison.
    fn count_pairs(checker: *Checker, count: u64) Error!void {
        const pairs = checker.pairs + count;
        checker.pairs = pairs % step_pairs;
        if (pairs >= step_pairs) try checker.evaluator.spend(std.math.lossyCast(usize, pairs / step_pairs));
    }

    pub fn join(checker: *Checker, left: Type, right: Type) Error!Type {
        try checker.spend_pairs(left, right);
        return relations.join(checker.heap, left, right, checker.is_strict);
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
    pub fn assign(checker: *Checker, binding: *Binding, place: Place, found: Type) Error!void {
        var kept = found;
        if (binding.declared) |declared| {
            kept = try checker.narrow_to(declared, try checker.expect(place, found, declared, .{ .variable = binding.symbol.text() }));
        }
        // A later pass over the loop has all the types.
        if (!checker.is_quiet) binding.assigned = try checker.join(binding.assigned, kept);
        try checker.set(binding, kept);
        try checker_path.forget_paths(checker, binding);
    }

    /// Gives the variable every type that it can have.
    pub fn widen(checker: *Checker, binding: *Binding) Error!void {
        if (binding.declared == null) binding.assigned = .any;
        try checker.set(binding, binding.declared orelse .any);
    }

    /// Allows every use of the variable after a type error. A variable whose declared type is not a union keeps that
    /// type.
    pub fn forget(checker: *Checker, binding: *Binding) Error!void {
        try checker.widen(binding);
        if (binding.current.? == .one_of) try checker.set(binding, .any);
    }

    /// The members of the declared type that a value of the type `found` can have.
    fn narrow_to(checker: *Checker, declared: Type, found: Type) Error!Type {
        if (found == .any or found == .never) return declared;
        try checker.spend_pairs(declared, found);
        const kept = try relations.filter(checker.heap, declared, found, has_member_for);
        return if (kept == .never) declared else kept;
    }

    pub fn has_member_for(found: Type, wanted: Type) bool {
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
                    try checker.report(.at(function.position), "{f} can end without a return, and its result is {f}", .{ message.function(function.symbol.?.text()), result });
                }
            },
        }
        checker.undo(0);
    }
};

/// Checks the file, and returns the types of its globals for the files that load it. The type errors go to
/// `Evaluator.type_errors`. `loaded` has the module of each `load`.
pub fn check(evaluator: *Evaluator, loaded: []const *code_module.Module, file: ast.File) Error![]const Type {
    const heap = &evaluator.heap;
    const errors_start = evaluator.type_errors.len;
    defer evaluator.type_errors.sort_from(errors_start);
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
    var done: usize = 0;
    // A body can add functions.
    while (done < checker.functions.len) : (done += 1) try checker.check_function(checker.functions.items[done]);
    return types;
}
