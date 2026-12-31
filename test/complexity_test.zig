//! `Evaluator.measure_cognitive_complexity` scores each function by the rules of cognitive complexity.
const std = @import("std");
const alondra = @import("alondra");

const Evaluator = alondra.Evaluator;
const gpa = std.testing.allocator;

/// Scores the source, whose functions must have these scores, in the order of the file.
fn expect_scores(source: []const u8, expected: []const u64) !void {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 1 << 20 });
    defer evaluator.deinit(gpa);
    const functions = try evaluator.measure_cognitive_complexity("test.star", source);
    try std.testing.expectEqual(expected.len, functions.len);
    for (expected, functions) |score, function| try std.testing.expectEqual(score, function.score);
}

/// The score of a function that returns the expression.
fn expect_expression(comptime expression: []const u8, score: u64) !void {
    try expect_scores("def f(a, b, c, d):\n    return " ++ expression ++ "\n", &.{score});
}

test "code without branches scores zero" {
    try expect_scores("", &.{});
    try expect_scores("def f(a, *b, **c):\n    x = [a, (b, {1: c})]\n    x[0] += -a.b(c, d = 1)[1:2]\n    return\n", &.{0});
}

test "a branch adds one, and one more for each level around it" {
    try expect_scores("def f(a):\n    if a:\n        pass\n", &.{1});
    try expect_scores("def f(a):\n    if a:\n        for x in a:\n            if x:\n                break\n    if a:\n        pass\n", &.{1 + 2 + 3 + 1});
}

test "an elif and an else add one at any level" {
    try expect_scores("def f(a):\n    if a:\n        pass\n    elif a:\n        pass\n    elif a:\n        pass\n    else:\n        pass\n", &.{4});
    try expect_scores("def f(a):\n    for x in a:\n        if x:\n            pass\n        elif a:\n            if x:\n                pass\n        else:\n            pass\n", &.{1 + 2 + 1 + 3 + 1});
    // An `if` in the block of an `else` is not an `elif`.
    try expect_scores("def f(a):\n    if a:\n        pass\n    else:\n        if a:\n            pass\n", &.{1 + 1 + 2});
}

test "a run of one logical operator adds one" {
    try expect_expression("a and b and c", 1);
    try expect_expression("a and (b and c)", 1);
    try expect_expression("a and b or c", 2);
    try expect_expression("a and b or c and d", 3);
    try expect_expression("a or b and c or d", 3);
    try expect_expression("a and (b or c) and d", 3);
    try expect_expression("a and [b or c] and d", 2);
    try expect_expression("not (a and b)", 1);
    try expect_expression("a and not (b and c)", 2);
}

test "a conditional expression counts as an if without an else" {
    try expect_expression("a if b else c", 1);
    try expect_expression("a if b else (c if d else a)", 1 + 2);
    try expect_expression("a if (b if c else d) else a", 1 + 1);
}

test "a comprehension counts as a loop, and each clause after the first adds one" {
    try expect_expression("[x for x in a]", 1);
    try expect_expression("{x: b for x in a if x if b}", 3);
    try expect_expression("[y for x in a for y in x]", 2);
    try expect_expression("[y for x in a for y in (x if b else c)]", 2 + 2);
    try expect_expression("[x if x else b for x in a]", 1 + 2);
    try expect_expression("[x for x in (a if b else c)]", 1 + 1);
}

test "a logical operator counts in every part of an expression or a statement" {
    try expect_expression("a(b and c, b and c, d = b and c, *(b and c), **(b and c))", 5);
    try expect_expression("(b and c)(a)[b and c].d[b and c:b and c:b and c]", 5);
    try expect_expression("[(b and c, {b and c: b and c}), -(b and c)] + (b and c)", 5);
    try expect_scores("def f(a):\n    a[a and a] = a or a\n    a[a and a] += a or a\n    f(a and a)\n    for a[a and a] in a or a:\n        pass\n", &.{8});
}

test "the body of a function inside another is one level deeper, and has a score of its own" {
    try expect_scores("def f(a):\n    def g(b):\n        if b:\n            return lambda: a if b else 1\n    if a:\n        return g\ndef h(a):\n    if a:\n        pass\n", &.{ 2 + 4 + 1, 1 + 3, 1 });
    // A default value is outside the body.
    try expect_scores("def f(a = 1 if x else 2):\n    return lambda b = 1 if x else 2: b\n", &.{1 + 1});
}

test "code outside a function has no score" {
    try expect_scores("if a:\n    def f(b):\n        if b:\n            pass\nx = [y for y in a]\n", &.{1});
}

test "a result has the name and the position of each function" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = .none } });
    defer evaluator.deinit(gpa);
    // The dialect has no types, but a linter reads files of every dialect.
    const functions = try evaluator.measure_cognitive_complexity("test.star", "# é\ndef first(a: Unknown):\r\n    def inner(): pass\r\n\ndef last(): pass");
    const lines = [_]u32{ 2, 3, 5 };
    const columns = [_]u32{ 1, 5, 1 };
    const names = [_][]const u8{ "first", "inner", "last" };
    const source_lines = [_][]const u8{ "def first(a: Unknown):", "    def inner(): pass", "def last(): pass" };
    try std.testing.expectEqual(3, functions.len);
    for (functions, lines, columns, names, source_lines) |function, line, column, name, source_line| {
        try std.testing.expectEqualStrings(name, function.name);
        try std.testing.expectEqualStrings("test.star", function.position.file);
        try std.testing.expectEqual(line, function.position.line);
        try std.testing.expectEqual(column, function.position.column);
        try std.testing.expectEqualStrings(source_line, function.position.source_line);
    }
}

test "a comment says that a function can have any score" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 1 << 20 });
    defer evaluator.deinit(gpa);
    const functions = try evaluator.measure_cognitive_complexity("test.star", "def f():\n    # alondra: disable=complexity -- why\n    def g(): pass\ndef h(): pass # alondra: disable=unused-name -- why\n");
    for ([_]bool{ false, true, false }, functions) |is_suppressed, function| try std.testing.expectEqual(is_suppressed, function.is_suppressed);
}

test "a syntax error and the limit of steps are failures with the name of the file" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 1 << 20, .steps_max = 3 });
    defer evaluator.deinit(gpa);
    try std.testing.expectError(error.Failed, evaluator.measure_cognitive_complexity("test.star", "def f(:\n"));
    try std.testing.expectEqual(.syntax, evaluator.failure.kind);
    try std.testing.expectEqualStrings("test.star", evaluator.failure.position.file);
    try std.testing.expectError(error.Failed, evaluator.measure_cognitive_complexity("test.star", "x = [1, 2, 3]\n"));
    try std.testing.expectEqual(.step_limit, evaluator.failure.kind);
    try std.testing.expectEqualStrings("test.star", evaluator.failure.position.file);
}

test "an evaluator scores a file and then runs one" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 1 << 20 });
    defer evaluator.deinit(gpa);
    const source = "def f(a):\n    return a if a else 1\nx = f(0)\n";
    const functions = try evaluator.measure_cognitive_complexity("test.star", source);
    const module = try evaluator.evaluate("test.star", source);
    try std.testing.expectEqual(1, module.get("x").?.small());
    try std.testing.expectEqualStrings("f", functions[0].name);
}
