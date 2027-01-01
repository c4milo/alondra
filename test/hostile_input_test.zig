//! A file cannot crash its host, and `steps_max` ends a run that would take too long. These tests use values
//! at the edges of their types, sources that nest very deep, and searches in long texts.
const builtin = @import("builtin");
const std = @import("std");
const alondra = @import("alondra");

const Evaluator = alondra.Evaluator;
const gpa = std.testing.allocator;

/// Values at the edges of what each type holds.
const values = [_][]const u8{
    "0",                  "-1",                     "1<<61",           "1<<62",
    "-(1<<62)",           "(1<<63)-1",              "-(1<<63)",        "1<<64",
    "1<<500",             "0.0",                    "2e13",            "1e308",
    "float('inf')",       "float('nan')",           "''",              "'ab%d{}'",
    "b'ab'",              "[]",                     "[1, 2]",          "(1,)",
    "{}",                 "{'a': 1}",               "set([1])",        "range(1<<62)",
    "range(-(1<<61), 3)", "range(0, (1<<63)-1, 3)", "range(3, 0, -1)", "None",
    "True",               "len",                    "'ab'.elems()",    "[1].append",
};

/// Uses of one value `a`, and of two values `a` and `b`.
const uses_of_one = [_][]const u8{
    "-a",       "~a",          "not a",        "a[0]",      "a[-1]",    "a[::-1]",   "a[1::1<<62]", "str(a)",
    "int(a)",   "float(a)",    "bool(a)",      "bytes(a)",  "chr(a)",   "ord(a)",    "len(a)",      "abs(a)",
    "hash(a)",  "list(a)",     "tuple(a)",     "set(a)",    "dict(a)",  "sorted(a)", "min(a)",      "all(a)",
    "any(a)",   "reversed(a)", "enumerate(a)", "zip(a, a)", "{a: a}",   "dir(a)",    "type(a)",     "range(a)",
    "'%d' % a", "'%f' % a",    "'%e' % a",     "'%x' % a",  "'%c' % a", "len(*a)",   "dict(**a)",   "[x for x in a]",
};
const uses_of_two = [_][]const u8{
    "a + b",               "a - b",              "a * b",                      "a / b",               "a // b",              "a % b",
    "a | b",               "a & b",              "a ^ b",                      "a << b",              "a >> b",              "a == b",
    "a < b",               "a in b",             "a[b]",                       "a[b:]",               "a[:b:-1]",            "a[1::b]",
    "range(a, b)",         "range(a, b)[1:][0]", "range(a, b, 1<<61)[1]",      "enumerate(a, b)",     "'abc'.find(a, b)",    "'abc'[a:b]",
    "int(a, b)",           "getattr(a, 'x', b)", "'aba'.replace('a', 'b', a)", "'a b c'.split(a, b)", "[1, 2].insert(a, b)", "[1, 2].pop(a)",
    "'{0:}'.format(a, b)", "a.get(b)",
};

fn expect_an_end(evaluator: *Evaluator, comptime format: []const u8, arguments: anytype) !void {
    var storage: [256]u8 = undefined;
    const source = try std.fmt.bufPrint(&storage, format, arguments);
    evaluator.reset();
    _ = evaluator.evaluate("test.star", source) catch {
        try std.testing.expect(evaluator.failure.message().len > 0);
    };
}

test "no value at the edge of its type ends the process" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 1 << 20, .steps_max = 1000 });
    defer evaluator.deinit(gpa);
    for (values) |a| {
        for (uses_of_one) |use| try expect_an_end(&evaluator, "a = {s}\nx = {s}\ny = str(x)\n", .{ a, use });
        for (values) |b| {
            for (uses_of_two) |use| try expect_an_end(&evaluator, "a = {s}\nb = {s}\nx = {s}\ny = str(x)\n", .{ a, b, use });
        }
    }
}

/// Runs a source that is `before`, then `part` many times, then `after`.
fn expect_repeated_failure(before: []const u8, part: []const u8, times: usize, after: []const u8, message: []const u8) !void {
    const source = try gpa.alloc(u8, before.len + part.len * times + after.len);
    defer gpa.free(source);
    @memcpy(source[0..before.len], before);
    for (0..times) |i| @memcpy(source[before.len + i * part.len ..][0..part.len], part);
    @memcpy(source[source.len - after.len ..], after);
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 64 << 20, .steps_max = 100_000, .dialect = .{ .global_reassignment = true } });
    defer evaluator.deinit(gpa);
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
    try std.testing.expectEqualStrings(message, evaluator.failure.message());
}

test "a source that nests without end fails" {
    const too_long = "the expression has more than 1000 levels";
    try expect_repeated_failure("x = [y for y in [1]", " if 1", 300_000, "]\n", too_long);
    // The tree of a parameter's default counts in the height of its lambda.
    try expect_repeated_failure("x = lambda y = 1", " + 1", 300_000, ": 0\n", too_long);
    try expect_repeated_failure("x = lambda y = 1", " + 1", 999, ": 0\n", too_long);
}

/// Three quarters of the stack that the README asks of a host, so that this test fails before a host does.
const stack_bytes = if (builtin.mode == .Debug) 3 << 20 else 3 << 19;

/// A function whose variable `x` has a type with nearly `limits.type_parts_max` parts, one inside the other.
const deep_type = "def f(y):\n    x = ()\n" ++ "    x = (x,)\n" ** 508;

fn evaluate_all(sources: []const []const u8, result: *anyerror!void) void {
    result.* = for (sources) |source| {
        evaluate_typed(source) catch |err| break err;
    } else {};
}

fn evaluate_typed(source: []const u8) !void {
    var evaluator: Evaluator = undefined;
    try evaluator.init(std.heap.page_allocator, .{ .heap_bytes = 16 << 20, .dialect = .{ .types = .optional } });
    defer evaluator.deinit(std.heap.page_allocator);
    _ = try evaluator.evaluate("test.star", source);
}

test "the longest expressions need no more stack than the README says" {
    const sources = [_][]const u8{
        "def f(a):\n    return a" ++ ".b" ** 990,
        "def f(a):\n    return a" ++ "[0]" ** 990,
        "def f(a):\n    return a" ++ "[:1]" ** 990,
        "def f(a):\n    return a" ++ "(1)" ** 990,
        "def f(a):\n    return a" ++ " + a" ** 990,
        "def f(a):\n    return a" ++ " and a" ** 990,
        "def f(a):\n    return " ++ "1 if a else " ** 250 ++ "a.b" ++ ".b" ** 700,
        "def f(a):\n    return " ++ "[" ** 120 ++ "a" ++ ".b" ** 800 ++ "]" ** 120,
        "def f(a):\n    return " ++ "lambda: " ** 250 ++ "a" ++ "(1)" ** 740,
        deep_type ++ "    return " ++ "[y for y in " ** 120 ++ "x" ++ " and x" ** 600 ++ "]" ** 120,
        deep_type ++ "    return " ++ "lambda a = " ** 250 ++ "x" ++ " and x" ** 700 ++ ": 0" ** 250,
    };
    var result: anyerror!void = {};
    const thread = try std.Thread.spawn(.{ .stack_size = stack_bytes }, evaluate_all, .{ &sources, &result });
    thread.join();
    try result;
}

test "a line of tabs takes no longer than its length" {
    try expect_repeated_failure("", "\t", 4 << 20, "\nx = fail('the end')\n", "fail: the end");
}

test "values that share their elements end at the limit of steps" {
    const message = "the limit of 100000 steps was reached";
    try expect_repeated_failure("a = []\nb = []\n", "a = [a, a]\nb = [b, b]\n", 40, "c = a == b\n", message);
    try expect_repeated_failure("a = ()\n", "a = (a, a)\n", 100, "c = {a: 1}\n", message);
    try expect_repeated_failure("", "c = all(range(1, 1<<60))\n", 1, "", message);
}

test "searches in long texts end at the limit of steps" {
    const message = "the limit of 100000 steps was reached";
    try expect_repeated_failure("", "a = 'a' * 1000000\nb = a.strip('b' * 1000000 + 'a')\n", 1, "", message);
    for ([_][]const u8{ "a.find(b + 'ba')", "a.rfind('ab' + b)", "a.count(b + 'ba')", "a.split(b + 'ba')", "b + 'ba' in a" }) |use| {
        try expect_repeated_failure("a = 'a' * 1000000\nb = 'a' * 500000\nc = ", use, 1, "\n", message);
    }
}

test "an operation on integers reads no old memory" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 1 << 20 });
    defer evaluator.deinit(gpa);
    _ = try evaluator.evaluate("first.star", "x = 'secret' * 100000\n");
    evaluator.reset();
    const module = try evaluator.evaluate("second.star",
        \\big = (1 << 512 << 512 << 512) + 1
        \\results = [a | b for a in [5, -5, big, -big] for b in [5, -5, big, -big]]
        \\is_right = all([(a | b) == a + b - (a & b) for a in [5, -5, big, -big] for b in [5, -5, big, -big]])
        \\minimal = 5 | -((1 << 65) + 1)
    );
    try std.testing.expect(module.get("is_right").? == .true);
    try std.testing.expectEqualStrings("-36893488147419103233", try evaluator.representation_of(module.get("minimal").?));
}

test "a function that reads a whole list counts its elements" {
    const message = "the limit of 100000 steps was reached";
    for ([_][]const u8{ "sorted(a)", "max(a)", "min(a)", "list(a)", "zip(a, a)", "[].extend(a)", "a.index(2)", "reversed(a)" }) |use| {
        try expect_repeated_failure("a = [1] * 200000\nb = ", use, 1, "\n", message);
    }
}

test "a failure without a line names its file" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 4 << 10 });
    defer evaluator.deinit(gpa);
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", "x = 1\n" ** 500));
    var storage: [200]u8 = undefined;
    const text = try std.fmt.bufPrint(&storage, "{f}", .{evaluator.failure});
    try std.testing.expectEqualStrings("test.star: the heap of 4096 bytes is full\n", text);
}
