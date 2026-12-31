//! Finds what each name of a file refers to, before any of it runs. It gives each variable a register, or a
//! global number, and lists the variables that a nested function shares with the functions around it.
//!
//! A name means one thing in its whole block, even before the statement that binds it. So the resolver
//! first binds all the names of a block, and then reads its code. A symbol points to its innermost binding,
//! and each block restores the bindings that it hid when it ends, so a lookup is one load.
const std = @import("std");
const ast = @import("../syntax/ast.zig");
const evaluator_module = @import("../run/evaluator.zig");
const failure = @import("../run/failure.zig");
const limits = @import("../limits.zig");
const message = @import("../run/message.zig");
const stack_module = @import("../syntax/stack.zig");

const Binding = ast.Binding;
const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Expression = ast.Expression;
const Function = ast.Function;
const Statement = ast.Statement;
const Symbol = ast.Symbol;

const Resolver = struct {
    evaluator: *Evaluator,
    function: *Function,
    /// Whether the evaluator has the names and the dialect of the host. The linter does not know them, so for it the
    /// resolver accepts each name and each dialect.
    knows_host: bool,
    /// The loops around the statement, inside its function.
    loops: u32 = 0,
    /// The bindings of the open blocks, the innermost last.
    bindings: stack_module.Stack(*Binding) = .{},

    fn fail(resolver: *Resolver, position: u32, comptime format: []const u8, arguments: anytype) Error {
        return resolver.evaluator.fail_syntax(position, format, arguments);
    }

    fn is_file(resolver: *const Resolver) bool {
        return resolver.function.parent == null;
    }

    /// Binds the name in the block that starts at `mark`, or gives the binding that the block has.
    fn bind(resolver: *Resolver, mark: usize, symbol: *Symbol, position: u32, kind: Binding.Kind) Error!*Binding {
        if (symbol.binding) |binding| {
            if (binding.owner == resolver.function and binding.block == mark) return binding;
        }
        const function = resolver.function;
        const binding = try resolver.evaluator.heap.create_scratch(Binding, .{
            .symbol = symbol,
            .kind = kind,
            .owner = function,
            .position = position,
            .index = function.locals_len,
            .block = mark,
            .hidden = symbol.binding,
        });
        function.locals_len += 1;
        const max = if (kind == .global) limits.globals_max else limits.registers_max / 2;
        if (function.locals_len > max) return resolver.fail(position, "more than {d} variables in one block", .{max});
        symbol.binding = binding;
        try function.names.push(&resolver.evaluator.heap, symbol);
        try resolver.bindings.push(&resolver.evaluator.heap, binding);
        return binding;
    }

    /// Ends the block that starts at `mark`.
    fn end_block(resolver: *Resolver, mark: usize) void {
        while (resolver.bindings.len > mark) {
            resolver.bindings.len -= 1;
            const binding = resolver.bindings.items[resolver.bindings.len];
            binding.symbol.binding = binding.hidden;
        }
    }
};

pub fn resolve(evaluator: *Evaluator, file: ast.File) Error!void {
    return resolve_file(evaluator, file, true);
}

/// Resolves a file when the host is not known. A name that nothing binds counts as predeclared.
pub fn resolve_without_host(evaluator: *Evaluator, file: ast.File) Error!void {
    return resolve_file(evaluator, file, false);
}

fn resolve_file(evaluator: *Evaluator, file: ast.File, knows_host: bool) Error!void {
    var resolver: Resolver = .{ .evaluator = evaluator, .function = file.function, .knows_host = knows_host };
    const statements = file.function.body.statements;
    try bind_statements(&resolver, 0, statements);
    file.function.globals_len = file.function.locals_len;
    for (statements) |statement| {
        if (statement.data != .load) try resolve_statement(&resolver, statement);
    }
}

// The names that a block binds.

fn bind_statements(resolver: *Resolver, mark: usize, statements: []const *Statement) Error!void {
    for (statements) |statement| switch (statement.data) {
        .assign => |assign| try bind_target(resolver, mark, .statement, assign.target),
        .augment => |augment| try bind_target(resolver, mark, .statement, augment.target),
        .def => |function| function.binding = try bind_name(resolver, mark, function.symbol.?, function.position),
        .@"for" => |loop| {
            try bind_target(resolver, mark, .statement, loop.target);
            try bind_statements(resolver, mark, loop.body);
        },
        .@"if" => |branch| {
            try bind_statements(resolver, mark, branch.then);
            try bind_statements(resolver, mark, branch.otherwise);
        },
        .load => |load| for (load.names) |*name| {
            const known = resolver.bindings.len;
            const binding = try bind_name(resolver, mark, name.local, name.position);
            if (resolver.bindings.len == known) return refuse_rebind(resolver, name.position, binding);
            binding.is_loaded = true;
            @constCast(name).binding = binding;
        },
        .expression, .@"return", .@"break", .@"continue", .pass => {},
    };
}

/// The variables of a comprehension are local, even at the top of a file.
fn bind_target(resolver: *Resolver, mark: usize, owner: enum { statement, comprehension }, target: *const Expression) Error!void {
    switch (target.data) {
        .identifier => |identifier| _ = switch (owner) {
            .statement => try bind_name(resolver, mark, identifier.symbol, target.position),
            .comprehension => try resolver.bind(mark, identifier.symbol, target.position, .local),
        },
        .tuple, .list => |items| for (items) |item| try bind_target(resolver, mark, owner, item),
        .index, .dot => {},
        else => return resolver.fail(target.position, "can't assign to {s}", .{describe(target)}),
    }
}

fn describe(expression: *const Expression) []const u8 {
    return switch (expression.data) {
        .constant => "a literal",
        .call => "a call",
        .slice => "a slice",
        .comprehension => "a comprehension",
        .dict => "a dict",
        else => "an expression",
    };
}

fn bind_name(resolver: *Resolver, mark: usize, symbol: *Symbol, position: u32) Error!*Binding {
    if (!resolver.is_file()) return resolver.bind(mark, symbol, position, .local);
    const known = resolver.bindings.len;
    const binding = try resolver.bind(mark, symbol, position, .global);
    if (resolver.bindings.len != known) return binding;
    if (binding.is_loaded or (resolver.knows_host and !resolver.evaluator.options.dialect.global_reassignment)) return refuse_rebind(resolver, position, binding);
    return binding;
}

fn refuse_rebind(resolver: *Resolver, position: u32, binding: *const Binding) Error {
    const first: failure.Position = .find(resolver.evaluator.file_name(), resolver.evaluator.source(), binding.position);
    const kind: []const u8 = if (binding.is_loaded) "loaded" else "global";
    return resolver.fail(position, "cannot reassign {s} {s} declared at {s}:{d}:{d}", .{ kind, binding.symbol.text(), first.file, first.line, first.column });
}

// The names that the code uses.

fn resolve_statements(resolver: *Resolver, statements: []const *Statement) Error!void {
    for (statements) |statement| try resolve_statement(resolver, statement);
}

fn resolve_statement(resolver: *Resolver, statement: *Statement) Error!void {
    switch (statement.data) {
        .expression => |expression| try resolve_expression(resolver, expression),
        .assign => |assign| {
            try resolve_expression(resolver, assign.value);
            try resolve_expression(resolver, assign.target);
        },
        .augment => |augment| {
            if (augment.target.data == .tuple or augment.target.data == .list) return resolver.fail(statement.position, "can't use a tuple or a list in augmented assignment", .{});
            try resolve_expression(resolver, augment.target);
            try resolve_expression(resolver, augment.value);
        },
        .def => |function| try resolve_function(resolver, function),
        .@"return" => |value| {
            if (resolver.is_file()) return resolver.fail(statement.position, "return statement not within a function", .{});
            if (value) |expression| try resolve_expression(resolver, expression);
        },
        .@"if" => |branch| {
            try check_top_level(resolver, statement.position, "if statement");
            try resolve_expression(resolver, branch.condition);
            try resolve_statements(resolver, branch.then);
            try resolve_statements(resolver, branch.otherwise);
        },
        .@"for" => |loop| {
            try check_top_level(resolver, statement.position, "for loop");
            try resolve_expression(resolver, loop.iterable);
            try resolve_expression(resolver, loop.target);
            resolver.loops += 1;
            try resolve_statements(resolver, loop.body);
            resolver.loops -= 1;
        },
        // `resolve` leaves out the ones at the top.
        .load => return resolver.fail(statement.position, "load statement within a {s}", .{block_name(resolver)}),
        .@"break", .@"continue" => if (resolver.loops == 0) return resolver.fail(statement.position, "{t} not in a loop", .{statement.data}),
        .pass => {},
    }
}

fn check_top_level(resolver: *Resolver, position: u32, what: []const u8) Error!void {
    if (resolver.is_file() and resolver.knows_host and !resolver.evaluator.options.dialect.top_level_control) {
        return resolver.fail(position, "{f} not within a function", .{message.word(what)});
    }
}

fn block_name(resolver: *const Resolver) []const u8 {
    if (resolver.loops > 0) return "loop";
    return if (resolver.is_file()) "conditional" else "function";
}

fn resolve_function(resolver: *Resolver, function: *Function) Error!void {
    // The defaults belong to the code around the function, and run when it is made.
    for (function.parameters) |parameter| {
        if (parameter.default) |default| try resolve_expression(resolver, default);
    }
    const outer = resolver.function;
    const outer_loops = resolver.loops;
    const mark = resolver.bindings.len;
    function.parent = outer;
    resolver.function = function;
    resolver.loops = 0;
    // The registers of the plain parameters come first, then those of `*rest` and of `**options`.
    for ([_]ast.Parameter.Kind{ .plain, .rest, .options }) |kind| try bind_parameters(resolver, mark, function.parameters, kind);
    switch (function.body) {
        .statements => |statements| {
            try bind_statements(resolver, mark, statements);
            try resolve_statements(resolver, statements);
        },
        .expression => |expression| try resolve_expression(resolver, expression),
    }
    resolver.end_block(mark);
    resolver.function = outer;
    resolver.loops = outer_loops;
}

fn bind_parameters(resolver: *Resolver, mark: usize, parameters: []const *ast.Parameter, kind: ast.Parameter.Kind) Error!void {
    for (parameters) |parameter| {
        if (parameter.kind != kind) continue;
        const symbol = parameter.symbol orelse continue;
        parameter.binding = try resolver.bind(mark, symbol, parameter.position, .local);
    }
}

fn resolve_expression(resolver: *Resolver, expression: *Expression) Error!void {
    switch (expression.data) {
        .identifier => |*identifier| identifier.binding = try find_binding(resolver, expression.position, identifier.symbol),
        .constant => {},
        .list, .tuple => |items| for (items) |item| try resolve_expression(resolver, item),
        .dict => |entries| for (entries) |entry| try resolve_pair(resolver, entry.key, entry.value),
        .comprehension => |comprehension| try resolve_comprehension(resolver, comprehension),
        .conditional => |conditional| {
            try resolve_expression(resolver, conditional.condition);
            try resolve_expression(resolver, conditional.if_true);
            try resolve_expression(resolver, conditional.if_false);
        },
        .unary => |unary| try resolve_expression(resolver, unary.operand),
        .binary => |binary| try resolve_pair(resolver, binary.left, binary.right),
        .logical => |logical| try resolve_pair(resolver, logical.left, logical.right),
        .index => |index| try resolve_pair(resolver, index.object, index.index),
        .dot => |dot| try resolve_expression(resolver, dot.object),
        .slice => |slice| {
            try resolve_expression(resolver, slice.object);
            try resolve_optional(resolver, slice.start);
            try resolve_optional(resolver, slice.stop);
            try resolve_optional(resolver, slice.step);
        },
        .call => |call| try resolve_call(resolver, call),
        .lambda => |function| try resolve_function(resolver, function),
    }
}

fn resolve_pair(resolver: *Resolver, left: *Expression, right: *Expression) Error!void {
    try resolve_expression(resolver, left);
    try resolve_expression(resolver, right);
}

fn resolve_optional(resolver: *Resolver, expression: ?*Expression) Error!void {
    if (expression) |known| try resolve_expression(resolver, known);
}

fn resolve_call(resolver: *Resolver, call: *ast.Call) Error!void {
    try resolve_expression(resolver, call.function);
    for (call.positional) |argument| try resolve_expression(resolver, argument);
    for (call.named) |argument| try resolve_expression(resolver, argument.value);
    try resolve_optional(resolver, call.rest);
    try resolve_optional(resolver, call.options);
}

/// The variables of a comprehension are its own, and all its clauses share them. Only the first iterable
/// belongs to the code around it.
fn resolve_comprehension(resolver: *Resolver, comprehension: *ast.Comprehension) Error!void {
    try resolve_expression(resolver, comprehension.clauses[0].loop.iterable);
    const mark = resolver.bindings.len;
    for (comprehension.clauses) |clause| switch (clause) {
        .loop => |loop| try bind_target(resolver, mark, .comprehension, loop.target),
        .condition => {},
    };
    const own = resolver.bindings.items[mark..resolver.bindings.len];
    comprehension.bindings = try resolver.evaluator.heap.allocate_scratch(*Binding, own.len);
    @memcpy(comprehension.bindings, own);
    for (comprehension.clauses, 0..) |clause, i| switch (clause) {
        .loop => |loop| {
            if (i > 0) try resolve_expression(resolver, loop.iterable);
            try resolve_expression(resolver, loop.target);
        },
        .condition => |condition| try resolve_expression(resolver, condition),
    };
    try resolve_optional(resolver, comprehension.key);
    try resolve_expression(resolver, comprehension.value);
    resolver.end_block(mark);
}

fn find_binding(resolver: *Resolver, position: u32, symbol: *Symbol) Error!*Binding {
    const binding = symbol.binding orelse return find_predeclared(resolver, position, symbol);
    if (binding.kind == .local and binding.owner != resolver.function) try capture(resolver, binding);
    return binding;
}

/// Adds the variable to each function between its owner and the code that uses it.
fn capture(resolver: *Resolver, binding: *Binding) Error!void {
    binding.is_captured = true;
    var function = resolver.function;
    while (function != binding.owner.?) : (function = function.parent.?) {
        const known = function.captured.all();
        if (std.mem.findScalar(*Binding, known, binding) != null) return;
        if (known.len == limits.parameters_max) return resolver.fail(binding.position, "a function shares more than {d} variables", .{limits.parameters_max});
        try function.captured.push(&resolver.evaluator.heap, binding);
    }
}

/// A name that no block binds is predeclared, or nothing. The first use keeps the binding for the others.
fn find_predeclared(resolver: *Resolver, position: u32, symbol: *Symbol) Error!*Binding {
    const value = resolver.evaluator.predeclared(symbol.text()) orelse
        if (resolver.knows_host) return refuse_undefined(resolver, position, symbol) else .unbound;
    const binding = try resolver.evaluator.heap.create_scratch(Binding, .{
        .symbol = symbol,
        .kind = .predeclared,
        .owner = null,
        .position = 0,
        .value = value,
    });
    symbol.binding = binding;
    return binding;
}

fn refuse_undefined(resolver: *Resolver, position: u32, symbol: *const Symbol) Error {
    const text = symbol.text();
    var nearest: evaluator_module.Nearest = .init(text);
    for (resolver.bindings.all()) |binding| nearest.consider(binding.symbol.text());
    resolver.evaluator.consider_predeclared(&nearest);
    if (nearest.found) |near| return resolver.fail(position, "undefined: {s} (did you mean {f}?)", .{ text, message.suggestion(near) });
    return resolver.fail(position, "undefined: {s}", .{text});
}
