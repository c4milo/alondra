//! Finds valid code that is probably a mistake: names that are never used, code that never runs, and expressions whose
//! result is not used. "The linter" in README.md has the rules.
const std = @import("std");
const ast = @import("../syntax/ast.zig");
const evaluator_module = @import("../run/evaluator.zig");
const failure = @import("../run/failure.zig");
const loading = @import("../run/loading.zig");
const object = @import("../value/object.zig");
const parser = @import("../syntax/parser.zig");
const position_finder = @import("position_finder.zig");
const resolver = @import("../compile/resolver.zig");
const source_excerpt = @import("../run/source_excerpt.zig");
const stack_module = @import("../syntax/stack.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;

/// One probable mistake. The format `{f}` writes what is wrong, without the position.
pub const Diagnostic = struct {
    rule: Rule,
    position: failure.Position,
    /// The unused name, or an empty text for the other rules. A name from a `load` can have any character, also one that
    /// is not safe to show. `format` writes `?` in place of such a character.
    name: []const u8 = "",

    pub const Rule = enum { unused_name, unreachable_code, unused_expression };

    pub fn format(diagnostic: Diagnostic, writer: *std.Io.Writer) std.Io.Writer.Error!void {
        switch (diagnostic.rule) {
            .unused_name => {
                try source_excerpt.write_visible(writer, diagnostic.name);
                try writer.writeAll(" is never used");
            },
            .unreachable_code => try writer.writeAll("this code never runs"),
            .unused_expression => try writer.writeAll("the result of this expression is not used"),
        }
    }
};

/// A possible diagnostic. One with a binding is dropped when the file reads that binding anywhere.
const Candidate = struct {
    rule: Diagnostic.Rule,
    offset: u32,
    binding: ?*const ast.Binding = null,

    fn is_before(_: void, left: Candidate, right: Candidate) bool {
        if (left.offset != right.offset) return left.offset < right.offset;
        return @intFromEnum(left.rule) < @intFromEnum(right.rule);
    }
};

/// How a statement or a block completes. After an abrupt completion, such as a `return`, the next statement never runs.
const Completion = enum { normal, abrupt };

const Linter = struct {
    evaluator: *Evaluator,
    candidates: stack_module.Stack(Candidate) = .{},

    fn add(linter: *Linter, candidate: Candidate) Error!void {
        try linter.candidates.push(&linter.evaluator.heap, candidate);
    }

    // Statements.

    fn visit_block(linter: *Linter, statements: []const *ast.Statement) Error!Completion {
        var completion: Completion = .normal;
        for (statements, 1..) |statement, next| {
            const statement_completion = try linter.visit_statement(statement);
            if (completion == .abrupt or statement_completion == .normal) continue;
            completion = .abrupt;
            const unreachable_code = for (statements[next..]) |later| {
                if (!is_comment(later)) break later;
            } else continue;
            try linter.add(.{ .rule = .unreachable_code, .offset = unreachable_code.start });
        }
        return completion;
    }

    fn visit_statement(linter: *Linter, statement: *const ast.Statement) Error!Completion {
        try linter.evaluator.spend(1);
        switch (statement.data) {
            .expression => |expression| {
                if (!is_comment(statement) and !ends_with_call(expression)) try linter.add(.{ .rule = .unused_expression, .offset = statement.start });
                try linter.visit_expression(expression);
                return if (is_call_of_fail(expression)) .abrupt else .normal;
            },
            .assign => |assign| {
                try linter.visit_expression(assign.value);
                switch (assign.target.data) {
                    .identifier => |identifier| try linter.visit_binding(identifier.binding.?, assign.target.position),
                    else => try linter.visit_target(assign.target),
                }
            },
            .augment => |augment| {
                // `items += [1]` changes a list that other code can see, so it counts as a use of the name.
                try linter.visit_expression(augment.target);
                try linter.visit_expression(augment.value);
            },
            .def => |function| {
                try linter.visit_binding(function.binding.?, function.position);
                try linter.visit_function(function);
            },
            .@"return" => |value| {
                try linter.visit_optional(value);
                return .abrupt;
            },
            .@"if" => |branch| {
                try linter.visit_expression(branch.condition);
                const then = try linter.visit_block(branch.then);
                const otherwise = try linter.visit_block(branch.otherwise);
                return if (then == .abrupt and otherwise == .abrupt) .abrupt else .normal;
            },
            .@"for" => |loop| {
                try linter.visit_expression(loop.iterable);
                try linter.visit_target(loop.target);
                _ = try linter.visit_block(loop.body);
            },
            .load => |load| for (load.names) |name| try linter.visit_binding(name.binding.?, name.position),
            .@"break", .@"continue" => return .abrupt,
            .pass => {},
        }
        return .normal;
    }

    // Names.

    /// A place that binds the name. Only the first one can get a diagnostic.
    fn visit_binding(linter: *Linter, binding: *const ast.Binding, position: u32) Error!void {
        try linter.evaluator.spend(1);
        const name = binding.symbol.text();
        const is_private = name[0] == '_';
        // Other files can load a global name, except one that a `load` binds or that starts with `_`. For any other
        // name, a `_` at its start says that it has no use.
        const needs_use = if (binding.kind == .global and !binding.is_loaded) is_private and name.len > 1 else !is_private;
        if (needs_use and binding.position == position) try linter.add(.{ .rule = .unused_name, .offset = position, .binding = binding });
    }

    /// The target of a loop, or several targets of an assignment. The code can need only some of these names, so a `_`
    /// at the start of one says that it has no use, also for a global name.
    fn visit_target(linter: *Linter, target: *const ast.Expression) Error!void {
        try linter.evaluator.spend(1);
        switch (target.data) {
            .identifier => |identifier| {
                const binding = identifier.binding.?;
                if (binding.symbol.text()[0] != '_') try linter.visit_binding(binding, target.position);
            },
            .tuple, .list => |items| for (items) |item| try linter.visit_target(item),
            else => try linter.visit_expression(target),
        }
    }

    fn visit_function(linter: *Linter, function: *const ast.Function) Error!void {
        for (function.parameters) |parameter| {
            try linter.visit_optional(parameter.default);
            // The code that calls a lambda often decides its parameters.
            if (function.body == .expression) continue;
            if (parameter.binding) |binding| try linter.visit_binding(binding, parameter.position);
        }
        switch (function.body) {
            .statements => |statements| _ = try linter.visit_block(statements),
            .expression => |expression| try linter.visit_expression(expression),
        }
    }

    // Expressions.

    fn visit_optional(linter: *Linter, expression: ?*const ast.Expression) Error!void {
        if (expression) |known| try linter.visit_expression(known);
    }

    fn visit_all(linter: *Linter, expressions: []const *ast.Expression) Error!void {
        for (expressions) |expression| try linter.visit_expression(expression);
    }

    fn visit_expression(linter: *Linter, expression: *const ast.Expression) Error!void {
        try linter.evaluator.spend(1);
        switch (expression.data) {
            .identifier => |identifier| identifier.binding.?.is_read = true,
            .constant => {},
            .list, .tuple => |items| try linter.visit_all(items),
            .dict => |entries| for (entries) |entry| try linter.visit_all(&.{ entry.key, entry.value }),
            .comprehension => |comprehension| try linter.visit_comprehension(comprehension),
            .conditional => |conditional| try linter.visit_all(&.{ conditional.condition, conditional.if_true, conditional.if_false }),
            .unary => |unary| try linter.visit_expression(unary.operand),
            .binary => |binary| try linter.visit_all(&.{ binary.left, binary.right }),
            .logical => |logical| try linter.visit_all(&.{ logical.left, logical.right }),
            .call => |call| try linter.visit_call(call),
            .dot => |dot| try linter.visit_expression(dot.object),
            .index => |index| try linter.visit_all(&.{ index.object, index.index }),
            .slice => |slice| {
                try linter.visit_expression(slice.object);
                for ([_]?*const ast.Expression{ slice.start, slice.stop, slice.step }) |bound| try linter.visit_optional(bound);
            },
            .lambda => |function| try linter.visit_function(function),
        }
    }

    fn visit_comprehension(linter: *Linter, comprehension: *const ast.Comprehension) Error!void {
        for (comprehension.clauses) |clause| switch (clause) {
            .loop => |loop| {
                try linter.visit_expression(loop.iterable);
                try linter.visit_target(loop.target);
            },
            .condition => |condition| try linter.visit_expression(condition),
        };
        try linter.visit_optional(comprehension.key);
        try linter.visit_expression(comprehension.value);
    }

    fn visit_call(linter: *Linter, call: *const ast.Call) Error!void {
        try linter.visit_expression(call.function);
        try linter.visit_all(call.positional);
        for (call.named) |named| try linter.visit_expression(named.value);
        try linter.visit_optional(call.rest);
        try linter.visit_optional(call.options);
    }

    /// The candidates whose variable has no use, in the order of the file.
    fn finish(linter: *Linter) Error![]const Diagnostic {
        const candidates = linter.candidates.all();
        try linter.evaluator.spend(candidates.len);
        var len: usize = 0;
        for (candidates) |candidate| {
            if (candidate.binding) |binding| if (binding.is_read) continue;
            candidates[len] = candidate;
            len += 1;
        }
        std.mem.sortUnstable(Candidate, candidates[0..len], {}, Candidate.is_before);
        const diagnostics = try linter.evaluator.heap.allocate_array(Diagnostic, len);
        var finder: position_finder.PositionFinder = .init(linter.evaluator.file_name(), linter.evaluator.source());
        for (diagnostics, candidates[0..len]) |*diagnostic, candidate| diagnostic.* = .{
            .rule = candidate.rule,
            .position = finder.find(candidate.offset),
            .name = if (candidate.binding) |binding| binding.symbol.text() else "",
        };
        return diagnostics;
    }
};

/// A string alone is a comment, such as the description of a function.
fn is_comment(statement: *const ast.Statement) bool {
    if (statement.data != .expression) return false;
    const expression = statement.data.expression;
    return expression.data == .constant and expression.data.constant.as(object.String) != null;
}

/// Whether the last thing that the expression does can be a call, as in `ok or fail("no zone")` or
/// `[add(zone) for zone in zones]`. The author of such an expression probably wants the side effect of the call.
fn ends_with_call(expression: *const ast.Expression) bool {
    return switch (expression.data) {
        .call => true,
        .logical => |logical| ends_with_call(logical.right),
        .conditional => |conditional| ends_with_call(conditional.if_true) or ends_with_call(conditional.if_false),
        .comprehension => |comprehension| ends_with_call(comprehension.value) or
            (comprehension.key != null and ends_with_call(comprehension.key.?)),
        else => false,
    };
}

fn is_call_of_fail(expression: *const ast.Expression) bool {
    if (expression.data != .call) return false;
    const function = expression.data.call.function;
    if (function.data != .identifier) return false;
    const binding = function.data.identifier.binding.?;
    return binding.kind == .predeclared and std.mem.eql(u8, binding.symbol.text(), "fail");
}

/// Finds the probable mistakes of the file, in the order of the file.
pub fn lint(evaluator: *Evaluator, name: []const u8, source: []const u8) error{Failed}![]const Diagnostic {
    return loading.analyze(evaluator, name, source, []const Diagnostic, lint_file);
}

fn lint_file(evaluator: *Evaluator, source: []const u8) Error![]const Diagnostic {
    const file = try parser.parse_without_types(evaluator, source);
    try resolver.resolve_without_host(evaluator, file);
    var linter: Linter = .{ .evaluator = evaluator };
    _ = try linter.visit_block(file.function.body.statements);
    return linter.finish();
}
