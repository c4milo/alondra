//! The cognitive complexity of each function of a file: how hard the function is to follow. SonarSource published the
//! measure. "The linter" in README.md has the rules.
const ast = @import("../syntax/ast.zig");
const evaluator_module = @import("../run/evaluator.zig");
const failure = @import("../run/failure.zig");
const loading = @import("../run/loading.zig");
const parser = @import("../syntax/parser.zig");
const stack_module = @import("../syntax/stack.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;

pub const FunctionComplexity = struct {
    name: []const u8,
    /// Where its `def` is.
    position: failure.Position,
    /// It includes the functions and lambdas inside this one. Each `def` among them has a score of its own too.
    score: u64,
};

/// The score of a piece of code. Its parts have scores of their own, so each one is read once, however deep it nests.
const Score = struct {
    total: u64 = 0,
    /// How much each level of nesting around the code adds to `total`.
    per_level: u64 = 0,

    /// What an `if` or a `for` adds by itself.
    const branch: Score = .{ .total = 1, .per_level = 1 };

    fn add(score: *Score, part: Score) void {
        score.total += part.total;
        score.per_level += part.per_level;
    }

    /// Adds code that is one level deeper.
    fn add_nested(score: *Score, part: Score) void {
        score.add(.{ .total = part.total + part.per_level, .per_level = part.per_level });
    }
};

const Scorer = struct {
    evaluator: *Evaluator,
    /// In the order of the file.
    functions: stack_module.Stack(FunctionComplexity) = .{},
    /// Where the line of the last function starts, and how many lines are before it.
    line_start: usize = 0,
    lines_before: u32 = 0,

    /// The position of a function that comes after the last one. The search starts at the line of the last one, so all
    /// the searches together read the source once.
    fn find_position(scorer: *Scorer, offset: usize) failure.Position {
        const source = scorer.evaluator.source()[scorer.line_start..];
        var position: failure.Position = .find(scorer.evaluator.file_name(), source, offset - scorer.line_start);
        position.line += scorer.lines_before;
        scorer.lines_before = position.line - 1;
        scorer.line_start = offset - (position.column - 1);
        return position;
    }

    fn score_block(scorer: *Scorer, statements: []const *ast.Statement) Error!Score {
        var score: Score = .{};
        for (statements) |statement| score.add(try scorer.score_statement(statement));
        return score;
    }

    fn score_statement(scorer: *Scorer, statement: *const ast.Statement) Error!Score {
        try scorer.evaluator.spend(1);
        return switch (statement.data) {
            .expression => |expression| scorer.score_expression(expression),
            .assign => |assign| scorer.score_all(&.{ assign.target, assign.value }),
            .augment => |augment| scorer.score_all(&.{ augment.target, augment.value }),
            .def => |function| scorer.score_def(function),
            .@"return" => |value| scorer.score_optional(value),
            .@"if" => |branch| scorer.score_if(branch),
            .@"for" => |loop| scorer.score_for(loop),
            .load, .@"break", .@"continue", .pass => .{},
        };
    }

    fn score_if(scorer: *Scorer, branch: ast.If) Error!Score {
        // The levels around an `elif` have counted for its `if`.
        var score: Score = if (branch.is_elif) .{ .total = 1 } else .branch;
        score.add(try scorer.score_expression(branch.condition));
        score.add_nested(try scorer.score_block(branch.then));
        if (branch.otherwise.len == 0) return score;
        const first = branch.otherwise[0].data;
        if (first == .@"if" and first.@"if".is_elif) {
            score.add(try scorer.score_statement(branch.otherwise[0]));
        } else {
            score.total += 1;
            score.add_nested(try scorer.score_block(branch.otherwise));
        }
        return score;
    }

    fn score_for(scorer: *Scorer, loop: *const ast.For) Error!Score {
        var score: Score = .branch;
        score.add(try scorer.score_all(&.{ loop.target, loop.iterable }));
        score.add_nested(try scorer.score_block(loop.body));
        return score;
    }

    fn score_def(scorer: *Scorer, function: *const ast.Function) Error!Score {
        const index = scorer.functions.len;
        try scorer.functions.push(&scorer.evaluator.heap, .{ .name = function.symbol.?.text(), .position = scorer.find_position(function.position), .score = 0 });
        const defaults = try scorer.score_defaults(function);
        const body = try scorer.score_block(function.body.statements);
        scorer.functions.items[index].score = defaults.total + body.total;
        var score = defaults;
        score.add_nested(body);
        return score;
    }

    fn score_lambda(scorer: *Scorer, function: *const ast.Function) Error!Score {
        var score = try scorer.score_defaults(function);
        score.add_nested(try scorer.score_expression(function.body.expression));
        return score;
    }

    fn score_defaults(scorer: *Scorer, function: *const ast.Function) Error!Score {
        var score: Score = .{};
        for (function.parameters) |parameter| score.add(try scorer.score_optional(parameter.default));
        return score;
    }

    fn score_all(scorer: *Scorer, expressions: []const *ast.Expression) Error!Score {
        var score: Score = .{};
        for (expressions) |expression| score.add(try scorer.score_expression(expression));
        return score;
    }

    fn score_optional(scorer: *Scorer, expression: ?*const ast.Expression) Error!Score {
        return if (expression) |known| scorer.score_expression(known) else .{};
    }

    fn score_expression(scorer: *Scorer, expression: *const ast.Expression) Error!Score {
        try scorer.evaluator.spend(1);
        return switch (expression.data) {
            .identifier, .constant => .{},
            .list, .tuple => |items| scorer.score_all(items),
            .dict => |entries| scorer.score_dict(entries),
            .comprehension => |comprehension| scorer.score_comprehension(comprehension),
            .conditional => |conditional| scorer.score_conditional(conditional),
            .unary => |unary| scorer.score_expression(unary.operand),
            .binary => |binary| scorer.score_all(&.{ binary.left, binary.right }),
            .logical => |logical| scorer.score_logical(logical),
            .call => |call| scorer.score_call(call),
            .dot => |dot| scorer.score_expression(dot.object),
            .index => |index| scorer.score_all(&.{ index.object, index.index }),
            .slice => |slice| scorer.score_slice(slice),
            .lambda => |function| scorer.score_lambda(function),
        };
    }

    fn score_dict(scorer: *Scorer, entries: []const ast.Entry) Error!Score {
        var score: Score = .{};
        for (entries) |entry| score.add(try scorer.score_all(&.{ entry.key, entry.value }));
        return score;
    }

    fn score_comprehension(scorer: *Scorer, comprehension: *const ast.Comprehension) Error!Score {
        var score: Score = .branch;
        score.total += comprehension.clauses.len - 1;
        const first = comprehension.clauses[0].loop;
        score.add(try scorer.score_all(&.{ first.target, first.iterable }));
        for (comprehension.clauses[1..]) |clause| score.add_nested(switch (clause) {
            .loop => |loop| try scorer.score_all(&.{ loop.target, loop.iterable }),
            .condition => |condition| try scorer.score_expression(condition),
        });
        score.add_nested(try scorer.score_optional(comprehension.key));
        score.add_nested(try scorer.score_expression(comprehension.value));
        return score;
    }

    fn score_conditional(scorer: *Scorer, conditional: *const ast.Conditional) Error!Score {
        var score: Score = .branch;
        score.add(try scorer.score_expression(conditional.condition));
        score.add_nested(try scorer.score_all(&.{ conditional.if_true, conditional.if_false }));
        return score;
    }

    /// Each run of `and`, and each run of `or`, adds one, in the order of the source: `a and b and c` adds one, and
    /// `a or b and c or d` adds three.
    fn score_logical(scorer: *Scorer, logical: ast.Logical) Error!Score {
        var is_after_and: ?bool = null;
        return scorer.score_operators(logical, &is_after_and);
    }

    /// `is_after_and` has the kind of the operator before these in the source, or null when there is none.
    fn score_operators(scorer: *Scorer, logical: ast.Logical, is_after_and: *?bool) Error!Score {
        var score = try scorer.score_operand(logical.left, is_after_and);
        if (is_after_and.* != logical.is_and) score.total += 1;
        is_after_and.* = logical.is_and;
        score.add(try scorer.score_operand(logical.right, is_after_and));
        return score;
    }

    fn score_operand(scorer: *Scorer, operand: *const ast.Expression, is_after_and: *?bool) Error!Score {
        if (operand.data != .logical) return scorer.score_expression(operand);
        try scorer.evaluator.spend(1);
        return scorer.score_operators(operand.data.logical, is_after_and);
    }

    fn score_call(scorer: *Scorer, call: *const ast.Call) Error!Score {
        var score = try scorer.score_expression(call.function);
        score.add(try scorer.score_all(call.positional));
        for (call.named) |named| score.add(try scorer.score_expression(named.value));
        score.add(try scorer.score_optional(call.rest));
        score.add(try scorer.score_optional(call.options));
        return score;
    }

    fn score_slice(scorer: *Scorer, slice: *const ast.Slice) Error!Score {
        var score = try scorer.score_expression(slice.object);
        for ([_]?*const ast.Expression{ slice.start, slice.stop, slice.step }) |bound| score.add(try scorer.score_optional(bound));
        return score;
    }
};

/// Scores each `def` of the file, in the order of the file.
pub fn measure(evaluator: *Evaluator, name: []const u8, source: []const u8) error{Failed}![]const FunctionComplexity {
    const outer = evaluator.compiled;
    evaluator.compiled = .{ .name = name, .source = source };
    defer evaluator.compiled = outer;
    const mark = evaluator.heap.scratch_start;
    defer evaluator.heap.release_scratch(mark);
    return score_file(evaluator, source) catch |err| return loading.fail_in(evaluator, name, err);
}

fn score_file(evaluator: *Evaluator, source: []const u8) Error![]const FunctionComplexity {
    const file = try parser.parse_without_types(evaluator, source);
    var scorer: Scorer = .{ .evaluator = evaluator };
    _ = try scorer.score_block(file.function.body.statements);
    return scorer.functions.keep(&evaluator.heap);
}
