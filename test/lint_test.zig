//! `Evaluator.lint_source` finds names that are never used, code that never runs, and expressions whose result is not
//! used.
const std = @import("std");
const alondra = @import("alondra");

const Evaluator = alondra.Evaluator;
const gpa = std.testing.allocator;

/// Lints the source, which must give these lines: the position of each diagnostic and its text.
fn expect_diagnostics(source: []const u8, expected: []const u8) !void {
    var evaluator: Evaluator = undefined;
    // The linter accepts annotations in this dialect too.
    try evaluator.init(gpa, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = .none } });
    defer evaluator.deinit(gpa);
    var output: std.Io.Writer.Allocating = .init(gpa);
    defer output.deinit();
    for (try evaluator.lint_source("test.star", source)) |diagnostic| {
        try output.writer.print("{d}:{d}: {f}\n", .{ diagnostic.position.line, diagnostic.position.column, diagnostic });
    }
    try std.testing.expectEqualStrings(expected, output.written());
}

/// Lints the statement in a function whose parameters `a` and `b` have a use.
fn expect_statement(comptime statement: []const u8, comptime expected: []const u8) !void {
    try expect_diagnostics("def f(a, b):\n    " ++ statement ++ "\n    return a, b\n", expected);
}

const invalid_comment = "the comment must have the form `# alondra: disable=<rule> -- <reason>`, without invisible characters\n";
const unused_expression = "2:5: the result of this expression is not used [unused-expression]\n";

test "a loaded name without a use is found" {
    try expect_diagnostics("load(\"a.star\", \"b\", c = \"d\", _e = \"f\")\n", "1:16: b is never used [unused-name]\n1:21: c is never used [unused-name]\n");
    try expect_diagnostics("load(\"a.star\", \"b\", c = \"d\", _ = \"f\")\nx = b\ndef f(): return c\n", "");
}

test "a global name without a use is found when other files cannot load it" {
    try expect_diagnostics("_a = 1\ndef _f(): pass\nb = 3\ndef g(): pass\n_ = 4\n", "1:1: _a is never used [unused-name]\n2:1: _f is never used [unused-name]\n");
    try expect_diagnostics("_a = 1\ndef _f(): return _a\nb = _f()\n", "");
    // The code needs `c`, but not the names beside it.
    try expect_diagnostics("_b, c = 1, 2\nfor _d in range(3): pass\nfor e, (_f, [_g]) in []: pass\n", "");
}

test "a variable or a parameter of a function without a use is found" {
    try expect_diagnostics("def f(a, b = 1, *c, d, **e):\n    g = 1\n    def h(): pass\n    for i, (j, [k]) in []: pass\n",
        \\1:7: a is never used [unused-name]
        \\1:10: b is never used [unused-name]
        \\1:17: c is never used [unused-name]
        \\1:21: d is never used [unused-name]
        \\1:24: e is never used [unused-name]
        \\2:5: g is never used [unused-name]
        \\3:5: h is never used [unused-name]
        \\4:9: i is never used [unused-name]
        \\4:13: j is never used [unused-name]
        \\4:17: k is never used [unused-name]
        \\
    );
    try expect_diagnostics("def f(_a, *, _b, **_c):\n    _d = 1\n    for _ in []: pass\n    _ = _b\n", "");
    try expect_diagnostics("def f(a, *b, **c):\n    def g(): return a\n    return g(*b, **c)\n", "");
}

test "a variable has one diagnostic, where the file binds it first" {
    try expect_diagnostics("def f():\n    a = 1\n    a = 2\n", "2:5: a is never used [unused-name]\n");
    try expect_diagnostics("def f():\n    a = 1\n    a = 2\n    return lambda: a\n", "");
    // The variable of the comprehension hides the other one.
    try expect_diagnostics("def f():\n    a = 1\n    return [a for a in []]\n", "2:5: a is never used [unused-name]\n");
}

test "the diagnostics are in the order of the file" {
    try expect_diagnostics("def f():\n    a = [[1 for b in []] for c in []]\n", "2:5: a is never used [unused-name]\n2:17: b is never used [unused-name]\n2:30: c is never used [unused-name]\n");
}

test "an unused name in the target of an augmented assignment is found once" {
    try expect_diagnostics("def f(a):\n    a[[1 for b in []][0]] += 1\n", "2:14: b is never used [unused-name]\n");
}

test "the text of a diagnostic has no control character" {
    try expect_diagnostics("load(\"m\", \"\\x1b[31mb\", \"c\\nd:1:1: e\", \"\u{9b}f\")\n", "1:11: ?[31mb is never used [unused-name]\n1:24: c?d:1:1: e is never used [unused-name]\n1:39: ?f is never used [unused-name]\n");
}

test "a comprehension must use its variables" {
    try expect_diagnostics("x = [1 for a, b in [] if b]\n", "1:12: a is never used [unused-name]\n");
    try expect_diagnostics("x = {a: b for a in [] for b in a for _ in b}\n", "");
}

test "the parameters of a lambda need no use" {
    try expect_diagnostics("x = lambda a, *b, c = 1, **d: 1\n", "");
    try expect_diagnostics("def f(a):\n    return lambda b = a: 1\n", "");
}

test "each place that reads a name counts as a use" {
    const uses = [_][]const u8{
        "print(a)",                 "print(b = a)",       "print(*a)",          "print(**a)",         "a()",
        "a.b()",                    "a[1] = 2",           "x[a] = 2",           "a.b = 2",            "a += [1]",
        "_b = [a]",                 "_b = (1, a)",        "_b = {a: 1}",        "_b = {1: a}",        "_b = -a",
        "_b = a + 1",               "_b = 1 or a",        "_b = a[1:]",         "_b = x[a:]",         "_b = x[:a]",
        "_b = x[::a]",              "_b = 1 if a else 2", "_b = a if x else 2", "_b = 1 if x else a", "_b = [1 for _ in a]",
        "_b = [1 for _ in x if a]", "return a",           "for _ in a: pass",   "if a: pass",         "_b = lambda: a",
    };
    for (uses) |use| {
        var buffer: [128]u8 = undefined;
        try expect_diagnostics(try std.fmt.bufPrint(&buffer, "def f(a):\n    {s}\n", .{use}), "");
    }
}

test "code after a statement that ends its block is found once" {
    try expect_statement("return a; return b; return", "2:15: this code never runs [unreachable-code]\n");
    try expect_statement("fail(a)", "3:5: this code never runs [unreachable-code]\n");
    try expect_statement("for _ in a: break; print(b)", "2:24: this code never runs [unreachable-code]\n");
    try expect_statement("for _ in a: continue; print(b)", "2:27: this code never runs [unreachable-code]\n");
    try expect_diagnostics("fail(\"a\")\nprint(\"b\")\n", "2:1: this code never runs [unreachable-code]\n");
}

test "unreachable code has the position of its start" {
    try expect_diagnostics("def f(a):\n    return a\n    a.b[\n        1] = 2\n", "3:5: this code never runs [unreachable-code]\n");
    try expect_diagnostics("def f(a):\n    return a\n    a.b += 2\n", "3:5: this code never runs [unreachable-code]\n");
    try expect_diagnostics("def f(a):\n    return a\n    (_b, _c) = a\n", "3:5: this code never runs [unreachable-code]\n");
    try expect_diagnostics("def f(a):\n    return a\n    _b: int = a\n", "3:5: this code never runs [unreachable-code]\n");
}

test "a string after the end of a block is a comment" {
    try expect_diagnostics("def f():\n    return\n    \"text\"\n", "");
    try expect_diagnostics("def f():\n    return\n    \"text\"\n    pass\n    pass\n", "4:5: this code never runs [unreachable-code]\n");
}

test "an if ends its block when all its branches do" {
    try expect_diagnostics("def f(a):\n    if a:\n        return\n    elif not a:\n        fail(a)\n    else:\n        return\n    print(a)\n", "8:5: this code never runs [unreachable-code]\n");
    try expect_diagnostics("def f(a):\n    if a:\n        return\n    elif not a:\n        fail(a)\n    print(a)\n", "");
    try expect_diagnostics("def f(a):\n    if a:\n        pass\n    else:\n        return\n    print(a)\n", "");
}

test "code after other statements can run" {
    try expect_statement("for _ in a: return b", "");
    try expect_statement("a.fail(b)", "");
    try expect_diagnostics("def fail(a): return a\nfail(1)\nprint(2)\n", "");
}

test "a result that nothing uses is found" {
    const useless = [_][]const u8{ "a", "1", "a == b", "a.b", "a[b]", "a[b:]", "-a", "not a()", "(a, b)", "[a]", "{a: b}", "a() and b", "a if a() else b", "[a for _ in b]", "lambda: a()" };
    inline for (useless) |statement| try expect_statement(statement, unused_expression);
}

test "a call, or an expression that ends with one, has an effect" {
    const useful = [_][]const u8{ "a()", "a.b(1)", "a and b()", "a or b or a()", "a() if b else a", "a if b else a()", "[a() for _ in b]", "{a(): 1 for _ in b}", "{1: a() for _ in b}", "\"text\"" };
    inline for (useful) |statement| try expect_statement(statement, "");
}

test "the names, the types and the dialect of any host are accepted" {
    try expect_diagnostics("a = machine()\na = 1\nif region:\n    b = 2\nfor c in zones:\n    print(c)\ndef f(d: Unknown) -> Other:\n    return d\n", "");
}

test "a diagnostic has its rule, its name and its whole position" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 1 << 20 });
    defer evaluator.deinit(gpa);
    const diagnostics = try evaluator.lint_source("test.star", "# é\r\ndef f(): return; 1\r\n_a = 2");
    try std.testing.expectEqual(3, diagnostics.len);
    try std.testing.expectEqual(.unreachable_code, diagnostics[0].rule);
    try std.testing.expectEqual(.unused_expression, diagnostics[1].rule);
    try std.testing.expectEqualStrings("", diagnostics[1].name);
    try std.testing.expectEqualDeep(alondra.Position{ .file = "test.star", .line = 2, .column = 18, .source_line = "def f(): return; 1" }, diagnostics[1].position);
    try std.testing.expectEqual(.unused_name, diagnostics[2].rule);
    try std.testing.expectEqualStrings("_a", diagnostics[2].name);
    try std.testing.expectEqual(3, diagnostics[2].position.line);
}

test "an error in the file and the limit of steps are failures with the name of the file" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 1 << 20, .steps_max = 100 });
    defer evaluator.deinit(gpa);
    const steps = "the limit of 100 steps was reached";
    for ([_][2][]const u8{
        .{ "def f(:\n", "got ':', not an identifier" },
        .{ "return 1\n", "return statement not within a function" },
        .{ "load(\"a\", \"b\")\nb = 1\n", "cannot reassign loaded b declared at test.star:1:11" },
        .{ "a()\n" ** 101, steps },
        .{ "_, " ** 101 ++ "_ = a\n", steps },
        .{ "# alondra:\n" ** 50, steps },
    }) |case| {
        evaluator.reset();
        try std.testing.expectError(error.Failed, evaluator.lint_source("test.star", case[0]));
        try std.testing.expectEqualStrings(case[1], evaluator.failure.message());
        try std.testing.expectEqualStrings("test.star", evaluator.failure.position.file);
    }
}

test "a comment disables a rule for the statement before it, or for the next one" {
    try expect_diagnostics("load(\"a\", \"b\")  # alondra: disable=unused-name -- why\n", "");
    try expect_diagnostics("#alondra:disable=unused-name--why\r\n\n# text\nload(\"a\", \"b\")\n", "");
    try expect_diagnostics("def f():\n    return\n    # alondra: disable=unreachable-code -- why\n    f()\n", "");
    try expect_diagnostics("def f():\n    if f:\n        pass\n    # alondra: disable=unused-expression -- why\n    f\n    f\n", "6:5: the result of this expression is not used [unused-expression]\n");
    try expect_diagnostics("# text\n# alondra: disable=unused-name -- why\nload(\"a\", \"b\")\n", "");
    // Two comments for one statement, and one comment for two rules.
    try expect_diagnostics("# alondra: disable=unused-name -- why\n[_a for _b in [] for c in []] # alondra: disable=unused-expression -- \t\u{e9}\n", "");
    try expect_diagnostics("[1 for b in []] # alondra: disable=unused-name, unused-expression -- why -- and more\n", "");
}

test "a comment applies to one statement of a line, as it does after the formatter splits the line" {
    const result = "the result of this expression is not used [unused-expression]\n";
    const comment = "# alondra: disable=unused-expression -- why";
    try expect_diagnostics("def f(a): a; a; a " ++ comment ++ "\n", "1:11: " ++ result ++ "1:14: " ++ result);
    try expect_diagnostics(comment ++ "\n1; 2;\n", "2:4: " ++ result);
    try expect_diagnostics("1; " ++ comment ++ "\n", "");
    try expect_diagnostics("if a: a " ++ comment ++ "\nelif a: a " ++ comment ++ "\nelse: a " ++ comment ++ "\n", "");
    // Only the colon of the statement ends the part before its block.
    try expect_diagnostics("# alondra: disable=unused-name -- why\nif lambda: [1 for b in a[1:]]: 1 " ++ comment ++ "\n", "");
    try expect_diagnostics("# alondra: disable=unused-name -- why\nx = lambda: [1 for b in []]\n", "");
    try expect_diagnostics("# alondra: disable=unused-name -- why\ndef _f(): 1\n", "2:11: " ++ result);
    try expect_diagnostics("def f():\n    # alondra: disable=complexity -- why\n    def g(): 1\n    g()\n", "3:14: " ++ result);
    try expect_diagnostics("# alondra: disable=unused-name -- why\nx: int = [1 for b in []]\n", "");
}

test "a comment applies to a whole statement that continues on more lines" {
    const parameters = "def f(\n    a,\n    b,\n)";
    try expect_diagnostics(parameters ++ ":  # alondra: disable=unused-name -- why\n    c = 1\n", "5:5: c is never used [unused-name]\n");
    try expect_diagnostics("# alondra: disable=unused-name -- why\n" ++ parameters ++ ": pass\n", "");
    try expect_diagnostics("def f(  # alondra: disable=unused-name -- why\n    a,\n    b,\n): pass\n", "");
    try expect_diagnostics("def f(a, \\\n    b): # alondra: disable=unused-name -- why\n    pass", "");
}

test "a comment on the first statement that never runs accepts the rest of its block" {
    const start = "def f():\n    return\n    # alondra: disable=unreachable-code -- why\n";
    try expect_diagnostics(start ++ "    g()\n    g()\n", "");
    // A block inside that one has a result of its own.
    try expect_diagnostics(
        start ++ "    if g():\n        return\n        g()\n",
        "6:9: this code never runs [unreachable-code]\n",
    );
}

test "a comment still applies to its statement after the formatter has moved it" {
    const comment = " # alondra: disable=unused-name,unused-expression -- why\n";
    const names = "a" ** 50 ++ ", " ++ "b" ** 50;
    for ([_][]const u8{
        "def f(" ++ names ++ "):" ++ " # alondra: disable=unused-name -- why\n    pass\n",
        "x = 1; [1 for b in []]" ++ comment,
        comment ++ "[1 for b in []]; x = 1\n",
        "if x: [1 for b in []]" ++ comment,
    }) |source| {
        try expect_diagnostics(source, "");
        var evaluator: Evaluator = undefined;
        try evaluator.init(gpa, .{ .heap_bytes = 1 << 20 });
        defer evaluator.deinit(gpa);
        var formatted: std.Io.Writer.Allocating = .init(gpa);
        defer formatted.deinit();
        try evaluator.format_source("test.star", source, &formatted.writer);
        try std.testing.expect(!std.mem.eql(u8, source, formatted.written()));
        try expect_diagnostics(formatted.written(), "");
    }
}

test "a comment without the right form disables nothing" {
    const name = "1:16: b is never used [unused-name]\n";
    for ([_][]const u8{ "disable=unused-name", "disable=unused-name -- ", "disable=unused-name why", "disable= -- why", "enable=unused-name -- why", "" }) |comment| {
        var source: [100]u8 = undefined;
        try expect_diagnostics(try std.fmt.bufPrint(&source, "load(\"a.star\", \"b\") # alondra: {s}\n", .{comment}), name ++ "1:21: " ++ invalid_comment);
    }
    try expect_diagnostics("load(\"a.star\", \"b\") # alondra: disable=unused-name, -- why\n", name ++ "1:21: " ++ invalid_comment);
    try expect_diagnostics("load(\"a.star\", \"b\") # alondra: disable=name -- why\n", name ++ "1:40: unknown rule name: the rules are unused-name, unreachable-code, unused-expression and complexity\n");
    for ([_][]const u8{ "\x1b[2K", "why\r\x1b[2K", "\u{200b}", "\u{a0}", "\u{202e}why", "\x00" }) |reason| {
        var source: [100]u8 = undefined;
        try expect_diagnostics(try std.fmt.bufPrint(&source, "load(\"a.star\", \"b\") # alondra: disable=unused-name -- {s}\n", .{reason}), name ++ "1:21: " ++ invalid_comment);
    }
    // Text that is no comment of the linter.
    try expect_diagnostics("a = \"# alondra: x\"\n# This is alondra: a\n", "");
}

test "a comment that disables nothing is found" {
    const unused = "nothing here breaks the rule unused-name, so remove it from the comment\n";
    try expect_diagnostics("a = 1 # alondra: disable=unused-name -- why\n", "1:26: " ++ unused);
    try expect_diagnostics("load(\"a\", \"b\") # alondra: disable=unused-name,unused-name -- why\n", "1:47: " ++ unused);
    try expect_diagnostics("def f():\n    pass\n    # alondra: disable=unused-name -- why\n", "3:24: " ++ unused);
    // A comment skips blank lines, and applies only to the first statement after them.
    try expect_diagnostics("# alondra: disable=unused-name -- why\na = 1\nload(\"a\", \"b\")\n", "1:20: " ++ unused ++ "3:11: b is never used [unused-name]\n");
    try expect_diagnostics("def f(): # alondra: disable=complexity -- why\n    pass\na = 1 # alondra: disable=complexity -- why\n", "3:26: nothing here breaks the rule complexity, so remove it from the comment\n");
}

test "a long line with many diagnostics takes little time" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 1 << 30 });
    defer evaluator.deinit(gpa);
    // A search from the start of the line for each diagnostic would read 125 GB.
    const diagnostics = try evaluator.lint_source("test.star", "1;" ** 500_000 ++ "1");
    try std.testing.expectEqual(500_001, diagnostics.len);
    try std.testing.expectEqual(1_000_001, diagnostics[500_000].position.column);
}
