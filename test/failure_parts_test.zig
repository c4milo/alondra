//! Tests of what a host reads from a failure: the parts of its message, and the range of the wrong code.
const std = @import("std");
const alondra = @import("alondra");

const Evaluator = alondra.Evaluator;
const MessageParts = alondra.MessageParts;
const expect_string = std.testing.expectEqualStrings;

const Protocol = enum { tcp, udp };
const Rule = struct { port: u16, protocol: Protocol = .tcp, cidrs: []const []const u8 = &.{} };

const network = struct {
    const Zone = struct {
        name: []const u8,

        pub const starlark_module = "network";
    };
};

const Host = struct {
    const Firewall = struct {
        name: []const u8,
        rules: []const Rule = &.{},
        tags: alondra.Dict([]const u8, []const u8) = .{ .entries = &.{} },
        zone: ?network.Zone = null,
    };

    fn firewall(_: *Host, evaluator: *Evaluator, given: Firewall) alondra.Error!void {
        for (given.rules, 0..) |rule, i| {
            for (rule.cidrs, 0..) |cidr, j| {
                if (std.mem.findScalar(u8, cidr, '/') != null) continue;
                // The steps lie on the stack, which ends before the failure is complete.
                var name: [5]u8 = "cidrs".*;
                const path = [_]alondra.PathStep{ .{ .name = "rules" }, .{ .index = i }, .{ .name = &name }, .{ .index = j } };
                defer name = @splat('?');
                return evaluator.fail_argument("firewall", &path, "\"{s}\" is not a CIDR block", .{cidr});
            }
        }
        if (given.name.len == 1 and given.name[0] == '%') {
            return evaluator.fail_argument("firewall", &.{.{ .name = "name" }}, "{0s} is {0s}, {1c}, {2d:.1}, {3any}", .{ given.name, 'c', 1.5, null });
        }
        if (given.name.len == 0) return evaluator.fail_argument("firewall", &.{}, "one of {d} checks failed", .{1});
    }

    const Attempt = struct { function: alondra.Value };

    /// Calls the function and forgets its failure.
    fn attempt(_: *Host, evaluator: *Evaluator, given: Attempt) alondra.Error!bool {
        _ = evaluator.call(given.function, &.{}) catch return false;
        return true;
    }
};

const Expected = struct {
    message: []const u8,
    parts: ?MessageParts = null,
    range: []const u8,
    call: ?[]const u8 = null,
};

fn start(evaluator: *Evaluator, host: *Host, options: alondra.Options) !void {
    try evaluator.init(std.testing.allocator, options);
    errdefer evaluator.deinit(std.testing.allocator);
    try evaluator.define("struct", alondra.struct_constructor());
    try evaluator.define("regex", try alondra.create_regex(evaluator));
    try evaluator.define_type(Protocol);
    try evaluator.define_type(Rule);
    try evaluator.define("create_rule", evaluator.predeclared("Rule").?);
    try evaluator.define_module("network", .{network.Zone});
    try evaluator.define_function("firewall", host, Host.firewall);
    try evaluator.define_function("attempt", host, Host.attempt);
}

fn expect_parts(expected: MessageParts, found: MessageParts) !void {
    try std.testing.expectEqualDeep(expected, found);
}

fn expect_range(source: []const u8, expected: Expected, range: alondra.Range, call: ?alondra.Range) !void {
    try expect_string(expected.range, range.text(source));
    if (expected.call) |text| try expect_string(text, (call orelse return error.NoCall).text(source)) else try std.testing.expectEqual(null, call);
}

/// Runs the file, whose failure must be this one.
fn expect_failure(types: alondra.Dialect.Types, source: []const u8, expected: Expected) !void {
    errdefer std.debug.print("in the file:\n{s}\n", .{source});
    var evaluator: Evaluator = undefined;
    var host: Host = .{};
    try start(&evaluator, &host, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = types } });
    defer evaluator.deinit(std.testing.allocator);
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
    const failure = &evaluator.failure;
    try expect_string(expected.message, failure.message());
    if (expected.parts) |parts| try expect_parts(parts, failure.parts());
    try expect_range(source, expected, failure.range, failure.call);
    if (failure.type_errors.len == 0) return;
    const first = &failure.type_errors[0];
    if (expected.parts) |parts| try expect_parts(parts, first.parts());
    try expect_range(source, expected, first.range, first.call);
}

test "the parts of a wrong argument of a host function" {
    try expect_failure(.none, "firewall(name = 'a', rules = [Rule(port = 1), Rule(port = 2, cidrs = ['10.0.0.0/8', ('x')])])", .{
        .message = "firewall: for parameter rules[1].cidrs[1]: \"x\" is not a CIDR block",
        .parts = .{ .problem = "\"x\" is not a CIDR block", .function = "firewall", .parameter = "rules[1].cidrs[1]" },
        .range = "('x')",
        .call = "firewall(name = 'a', rules = [Rule(port = 1), Rule(port = 2, cidrs = ['10.0.0.0/8', ('x')])])",
    });
    try expect_failure(.none, "x = firewall(name = '')", .{
        .message = "firewall: one of 1 checks failed",
        .parts = .{ .problem = "one of 1 checks failed", .function = "firewall", .starts_with_word = true },
        .range = "firewall",
        .call = "firewall(name = '')",
    });
}

test "the text of the host can have any format of Zig" {
    try expect_failure(.none, "firewall(name = '%')", .{
        .message = "firewall: for parameter name: % is %, c, 1.5, null",
        .parts = .{ .problem = "% is %, c, 1.5, null", .function = "firewall", .parameter = "name" },
        .range = "'%'",
        .call = "firewall(name = '%')",
    });
}

test "the parts of an argument that is no value of its Zig type" {
    try expect_failure(.none, "firewall(name = 1 + 2)", .{
        .message = "firewall: for parameter name: got int, want str",
        .parts = .{
            .problem = "got int, want str",
            .function = "firewall",
            .parameter = "name",
            .mismatch = .{ .subject = null, .got = "int", .want = "str" },
            .starts_with_word = true,
        },
        .range = "1 + 2",
        .call = "firewall(name = 1 + 2)",
    });
    try expect_failure(.none, "firewall(name = 'a', rules = [{'port': 1, 'cidrs': [10]}])", .{
        .message = "firewall: for parameter rules[0]: got dict, want Rule",
        .range = "{'port': 1, 'cidrs': [10]}",
        .call = "firewall(name = 'a', rules = [{'port': 1, 'cidrs': [10]}])",
    });
    try expect_failure(.none, "firewall(name = 'a', tags = {'b.c': 'd', 'e': 5, 6: 'f'})", .{
        .message = "firewall: for parameter tags.e: got int, want str",
        .range = "5",
        .call = "firewall(name = 'a', tags = {'b.c': 'd', 'e': 5, 6: 'f'})",
    });
    try expect_failure(.none, "firewall(name = 'a', tags = {'b': 'c', 6: 'd'})", .{
        .message = "firewall: for parameter tags: a key: got int, want str",
        .parts = .{
            .problem = "a key: got int, want str",
            .function = "firewall",
            .parameter = "tags",
            .mismatch = .{ .subject = null, .got = "int", .want = "str" },
            .starts_with_word = true,
        },
        .range = "6",
        .call = "firewall(name = 'a', tags = {'b': 'c', 6: 'd'})",
    });
    try expect_failure(.none, "Rule(port = 1, protocol = 'tcpp')", .{
        .message = "Rule: for parameter protocol: \"tcpp\" is not a Protocol (did you mean \"tcp\"?)",
        .parts = .{ .problem = "\"tcpp\" is not a Protocol", .function = "Rule", .parameter = "protocol", .suggestion = "tcp" },
        .range = "'tcpp'",
        .call = "Rule(port = 1, protocol = 'tcpp')",
    });
    try expect_failure(.none, "network.Zone(name = 7)", .{
        .message = "Zone: for parameter name: got int, want str",
        .range = "7",
        .call = "network.Zone(name = 7)",
    });
}

test "the range is the last part of the path that the call writes" {
    // Only a function that makes a struct has the fields of the struct as its arguments.
    try expect_failure(.none,
        \\def rule(cidrs):
        \\    return Rule(port = 1, cidrs = cidrs)
        \\firewall(name = 'a', rules = [rule(cidrs = ['x'])])
    , .{
        .message = "firewall: for parameter rules[0].cidrs[0]: \"x\" is not a CIDR block",
        .range = "rule(cidrs = ['x'])",
        .call = "firewall(name = 'a', rules = [rule(cidrs = ['x'])])",
    });
    // The file has its own function of this name.
    try expect_failure(.none,
        \\def Rule(cidrs):
        \\    return create_rule(port = 1, cidrs = cidrs)
        \\firewall(name = 'a', rules = [Rule(cidrs = ['x'])])
    , .{
        .message = "firewall: for parameter rules[0].cidrs[0]: \"x\" is not a CIDR block",
        .range = "Rule(cidrs = ['x'])",
        .call = "firewall(name = 'a', rules = [Rule(cidrs = ['x'])])",
    });
    // A parameter has the name of a constructor.
    try expect_failure(.none,
        \\def build(Rule):
        \\    firewall(name = 'a', rules = [Rule(cidrs = ['x'])])
        \\build(lambda cidrs: create_rule(port = 1, cidrs = cidrs))
    , .{
        .message = "firewall: for parameter rules[0].cidrs[0]: \"x\" is not a CIDR block",
        .range = "Rule(cidrs = ['x'])",
        .call = "firewall(name = 'a', rules = [Rule(cidrs = ['x'])])",
    });
    try expect_failure(.none, "options = {'name': 3}\nfirewall(**options)", .{
        .message = "firewall: for parameter name: got int, want str",
        .range = "options",
        .call = "firewall(**options)",
    });
    try expect_failure(.none, "values = [1]\n'a'.join(*values)", .{
        .message = "join: for parameter 1: got int, want iterable",
        .range = "values",
        .call = "'a'.join(*values)",
    });
}

test "the range of a call with wrong names" {
    try expect_failure(.none, "firewall(nmae = 'a')", .{
        .message = "firewall: unexpected keyword argument \"nmae\" (did you mean name?)",
        .parts = .{
            .problem = "unexpected keyword argument \"nmae\"",
            .function = "firewall",
            .parameter = "nmae",
            .suggestion = "name",
            .starts_with_word = true,
        },
        .range = "nmae",
        .call = "firewall(nmae = 'a')",
    });
    try expect_failure(.none, "firewall()", .{
        .message = "firewall: missing argument for name",
        .parts = .{ .problem = "missing argument for name", .function = "firewall", .parameter = "name", .starts_with_word = true },
        .range = "firewall",
        .call = "firewall()",
    });
    try expect_failure(.none, "def f(a):\n    pass\nf(1, b = 2)", .{
        .message = "function f got an unexpected keyword argument b",
        .parts = .{ .problem = "function f got an unexpected keyword argument b", .function = "f", .parameter = "b", .starts_with_word = true },
        .range = "b",
        .call = "f(1, b = 2)",
    });
}

test "the range of a wrong argument of a built-in function" {
    const cases = [_]struct { []const u8, Expected }{
        .{ "chr('a' + 'b')", .{ .message = "chr: got string, want int", .range = "'a' + 'b'", .call = "chr('a' + 'b')" } },
        .{ "chr(-1)", .{ .message = "chr: Unicode code point -1 out of range (<0)", .range = "-1", .call = "chr(-1)" } },
        .{ "x = len(5)", .{ .message = "len: value of type int has no len", .range = "5", .call = "len(5)" } },
        .{ "zip([], 3)", .{ .message = "zip: argument #2 is not iterable: int", .range = "3", .call = "zip([], 3)" } },
        .{ "'a'.split('')", .{ .message = "split: empty separator", .range = "''", .call = "'a'.split('')" } },
        .{ "[(1)\n  .\n  index(2)]", .{ .message = "int has no .index field or method", .range = ".\n  index" } },
        .{ "[1].index(2)", .{ .message = "index: value not in list", .range = "2", .call = "[1].index(2)" } },
        .{ "[[] # a\n . # b\n pop(1, 2)]", .{ .message = "pop: got 2 arguments, want at most 1", .range = "pop", .call = "[] # a\n . # b\n pop(1, 2)" } },
        .{ "sorted(3)", .{ .message = "sorted: for parameter iterable: got int, want iterable", .range = "3", .call = "sorted(3)" } },
        .{ "sorted([1], reverse = 2)", .{ .message = "sorted: for parameter reverse: got int, want bool", .range = "2", .call = "sorted([1], reverse = 2)" } },
        .{ "[i for i in range('a')]", .{ .message = "range: got string, want int", .range = "'a'", .call = "range('a')" } },
        .{ "x = 3\nx(1)", .{ .message = "invalid call of non-function (int)", .range = "x", .call = "x(1)" } },
        // The call of `sorted` is right, and its key is not a function.
        .{ "sorted([1], key = 3)", .{ .message = "invalid call of non-function (int)", .range = "(" } },
        .{ "chr(*3)", .{ .message = "argument after * must be iterable, not int", .range = "3", .call = "chr(*3)" } },
        .{ "chr(**[])", .{ .message = "argument after ** must be a mapping, not list", .range = "[]", .call = "chr(**[])" } },
        .{ "'a'.uper()", .{ .message = "string has no .uper field or method (did you mean .upper?)", .range = ".uper" } },
        .{ "regex.search('a)', 'a')", .{ .message = "search: at byte 1: a \")\" closes no group in the pattern \"a)\"", .range = "'a)'", .call = "regex.search('a)', 'a')" } },
        .{ "sorted([1], None, 5)", .{ .message = "sorted: for parameter reverse: got int, want bool", .range = "5", .call = "sorted([1], None, 5)" } },
        .{ "int('1', 'x')", .{ .message = "int: for base, got string, want int", .range = "'x'", .call = "int('1', 'x')" } },
        .{ "int('1', base = 99)", .{ .message = "int: base must be an integer >= 2 && <= 36", .range = "99", .call = "int('1', base = 99)" } },
        .{ "int(1, 2)", .{ .message = "int: can't convert non-string with explicit base", .range = "1", .call = "int(1, 2)" } },
        .{ "'a'.find('a', 0, 'b')", .{ .message = "find: invalid end index: got string, want int", .range = "'b'", .call = "'a'.find('a', 0, 'b')" } },
        .{ "'a'.startswith(1, 0)", .{ .message = "startswith: got int, want string or tuple of string", .range = "1", .call = "'a'.startswith(1, 0)" } },
        .{ "'a'.endswith(('b', 2), 0)", .{ .message = "endswith: want string, got int, for element 1", .range = "('b', 2)", .call = "'a'.endswith(('b', 2), 0)" } },
        .{ "range(1, 2, 'x')", .{ .message = "range: got string, want int", .range = "'x'", .call = "range(1, 2, 'x')" } },
        .{ "range(1, 2, 0)", .{ .message = "range: step argument must not be zero", .range = "0", .call = "range(1, 2, 0)" } },
        .{ "range(1, 1 << 70)", .{ .message = "range: a bound has more than 64 bits", .range = "1 << 70", .call = "range(1, 1 << 70)" } },
        // The function is its own key, and the inner call has the wrong argument.
        .{ "sorted([3], key = sorted)", .{ .message = "sorted: for parameter iterable: got int, want iterable", .range = "(" } },
        .{ "fail('a: b')", .{ .message = "fail: a: b", .range = "fail", .call = "fail('a: b')" } },
        // The call of `sorted` does not write the argument of `chr`.
        .{ "sorted(['a'], key = chr)", .{ .message = "chr: got string, want int", .range = "(" } },
        .{ "f = chr\nf('a')", .{ .message = "chr: got string, want int", .range = "(" } },
        .{ "sorted([1], key = lambda x: chr('b'))", .{ .message = "chr: got string, want int", .range = "'b'", .call = "chr('b')" } },
    };
    for (cases) |case| try expect_failure(.none, case[0], case[1]);
}

test "the range of any other failure is the token at its position" {
    const cases = [_]struct { []const u8, Expected }{
        .{ "x = 1 + 'a'", .{ .message = "unknown binary op: int + string", .parts = .{ .problem = "unknown binary op: int + string", .starts_with_word = true }, .range = "+" } },
        .{ "x = 'a'.uper()", .{
            .message = "string has no .uper field or method (did you mean .upper?)",
            .parts = .{ .problem = "string has no .uper field or method", .suggestion = "upper" },
            .range = ".uper",
        } },
        .{ "x = [1]['a']", .{
            .message = "list index: got string, want int",
            .parts = .{ .problem = "list index: got string, want int", .mismatch = .{ .subject = "list index", .got = "string", .want = "int" }, .starts_with_word = true },
            .range = "[",
        } },
        .{ "name = 1\nx = nme", .{
            .message = "undefined: nme (did you mean name?)",
            .parts = .{ .problem = "undefined: nme", .suggestion = "name", .starts_with_word = true },
            .range = "nme",
        } },
        .{ "x = 'a\ny = 2", .{ .message = "unexpected newline in string", .range = "'a" } },
        .{ "x = 'a\\qb'", .{ .message = "invalid escape sequence \\q", .range = "'a\\qb'" } },
        .{ "x = (1", .{ .message = "got end of file, want ')'", .range = "" } },
        .{ "def f():\n    print(x)\nf()\nx = 1", .{
            .message = "global variable x referenced before assignment",
            .parts = .{ .problem = "global variable x referenced before assignment", .starts_with_word = true },
            .range = "x",
        } },
        .{ "load('a', 'b')", .{ .message = "load not implemented by this application", .range = "'b'" } },
    };
    for (cases) |case| try expect_failure(.none, case[0], case[1]);
}

test "the parts and the ranges of the type errors" {
    const cases = [_]struct { []const u8, Expected }{
        .{ "x: str = 1 + 2", .{
            .message = "x: got int, want str",
            .parts = .{ .problem = "x: got int, want str", .mismatch = .{ .subject = "x", .got = "int", .want = "str" } },
            .range = "1 + 2",
        } },
        .{ "def f() -> int:\n    return ('a' + 'b') + 'c'", .{
            .message = "the result of f: got str, want int",
            .parts = .{ .problem = "the result of f: got str, want int", .mismatch = .{ .subject = "the result of f", .got = "str", .want = "int" }, .starts_with_word = true },
            .range = "('a' + 'b') + 'c'",
        } },
        .{ "firewall(name = 'a', rules = [Rule(port = 1), 'b'])", .{
            .message = "an element: got str, want Rule",
            .parts = .{ .problem = "an element: got str, want Rule", .mismatch = .{ .subject = "an element", .got = "str", .want = "Rule" }, .starts_with_word = true },
            .range = "'b'",
            .call = "firewall(name = 'a', rules = [Rule(port = 1), 'b'])",
        } },
        .{ "firewall(name = 'a', rules = [Rule(port = 1, protocol = 'tcpp')])", .{
            .message = "\"tcpp\" is not a Protocol (did you mean \"tcp\"?)",
            .parts = .{ .problem = "\"tcpp\" is not a Protocol", .suggestion = "tcp" },
            .range = "'tcpp'",
            .call = "Rule(port = 1, protocol = 'tcpp')",
        } },
        .{ "firewall(name = 3)", .{
            .message = "firewall: for parameter name: got int, want str",
            .parts = .{ .problem = "got int, want str", .function = "firewall", .parameter = "name", .mismatch = .{ .subject = null, .got = "int", .want = "str" }, .starts_with_word = true },
            .range = "3",
            .call = "firewall(name = 3)",
        } },
        .{ "chr('a')", .{
            .message = "chr: for parameter 1: got str, want int",
            .parts = .{ .problem = "got str, want int", .function = "chr", .parameter = "1", .mismatch = .{ .subject = null, .got = "str", .want = "int" }, .starts_with_word = true },
            .range = "'a'",
            .call = "chr('a')",
        } },
        .{ "network.Zone(nam = 'a')", .{
            .message = "Zone: unexpected keyword argument nam (did you mean name?)",
            .parts = .{ .problem = "unexpected keyword argument nam", .function = "Zone", .parameter = "nam", .suggestion = "name", .starts_with_word = true },
            .range = "nam",
            .call = "network.Zone(nam = 'a')",
        } },
        .{ "network.Zone()", .{ .message = "Zone: missing argument for name", .range = "Zone", .call = "network.Zone()" } },
        .{ "x = 'a'.uper", .{ .message = "str has no .uper field or method (did you mean .upper?)", .range = ".uper" } },
        .{ "x = -'a'", .{ .message = "unknown unary op: - str", .range = "-" } },
    };
    for (cases) |case| try expect_failure(.optional, case[0], case[1]);
}

test "the arguments of the host have the parts of their errors" {
    var evaluator: Evaluator = undefined;
    var host: Host = .{};
    try start(&evaluator, &host, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = .optional } });
    defer evaluator.deinit(std.testing.allocator);
    const source = "def main(zones: list[str]):\n    pass";
    const zones: []const i64 = &.{1};
    try std.testing.expectError(error.Failed, evaluator.evaluate_and_call("test.star", source, "main", .{ .zones = zones }));
    try expect_parts(.{
        .problem = "got int, want str",
        .function = "main",
        .parameter = "zones[0]",
        .mismatch = .{ .subject = null, .got = "int", .want = "str" },
        .starts_with_word = true,
    }, evaluator.failure.parts());
    try expect_string("zones", evaluator.failure.range.text(source));
}

// The checker would refuse the files of the tests below, whose failures must occur in a run.

test "a cut message has only the parts that it still shows" {
    const name = "a" ** 1020;
    var evaluator: Evaluator = undefined;
    var host: Host = .{};
    try start(&evaluator, &host, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = .none } });
    defer evaluator.deinit(std.testing.allocator);
    const source = "firewall(name = 'b', " ++ name ++ " = 1)";
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
    const parts = evaluator.failure.parts();
    try std.testing.expectEqual(alondra.limits.message_bytes_max, evaluator.failure.message().len);
    try expect_string("firewall", parts.function.?);
    try std.testing.expectEqual(null, parts.parameter);
    // The range does not come from the message.
    try expect_string(name, evaluator.failure.range.text(source));
}

test "a heap without room for the search keeps the failure and the token at its position" {
    // The list fills the heap until the search has too little room, and later even the run.
    const source = "[1, 2, 3]\n" ** 40 ++ "def fill(count):\n    kept = 'a' * count\n    chr(kept)\nfill(SIZE)\n";
    var evaluator: Evaluator = undefined;
    var host: Host = .{};
    var was_found = false;
    var was_missed = false;
    var size: i64 = 0;
    while (true) : (size += 1024) {
        try start(&evaluator, &host, .{ .heap_bytes = 1 << 18, .dialect = .{ .types = .none } });
        defer evaluator.deinit(std.testing.allocator);
        try evaluator.define("SIZE", .from_small(size));
        try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
        if (evaluator.failure.kind == .heap_full) break;
        try expect_string("chr: got string, want int", evaluator.failure.message());
        const is_found = evaluator.failure.call != null;
        try expect_string(if (is_found) "kept" else "(", evaluator.failure.range.text(source));
        was_found = was_found or is_found;
        was_missed = was_missed or !is_found;
    }
    try std.testing.expect(was_found and was_missed);
}

test "a full heap has no call" {
    const source = "def fill():\n    kept = []\n    for i in range(100000):\n        kept.append([i])\nfill()\n";
    var evaluator: Evaluator = undefined;
    var host: Host = .{};
    try start(&evaluator, &host, .{ .heap_bytes = 1 << 17, .dialect = .{ .types = .none } });
    defer evaluator.deinit(std.testing.allocator);
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
    try std.testing.expectEqual(.heap_full, evaluator.failure.kind);
    try std.testing.expectEqual(null, evaluator.failure.call);
}

test "a run without steps for the search keeps the failure" {
    const source = "[1]\n" ** 100 ++ "chr('a')";
    var evaluator: Evaluator = undefined;
    var host: Host = .{};
    // The search needs a step for each token.
    var found = false;
    var was_missed = false;
    var steps: u64 = 60;
    while (!found) : (steps += 10) {
        try start(&evaluator, &host, .{ .heap_bytes = 1 << 20, .steps_max = steps, .dialect = .{ .types = .none } });
        defer evaluator.deinit(std.testing.allocator);
        try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
        if (evaluator.failure.kind == .step_limit) continue;
        try expect_string("chr: got string, want int", evaluator.failure.message());
        found = evaluator.failure.call != null;
        was_missed = was_missed or !found;
        try expect_string(if (found) "'a'" else "(", evaluator.failure.range.text(source));
        if (steps > 10_000) return error.NeverFound;
    }
    try std.testing.expect(was_missed);
}

test "a failure has no part of the one before it" {
    // The host forgets that `chr` fails. The step limit then ends the loop at the call of `len`.
    const source = "def wrong():\n    chr('a')\ndef many():\n    attempt(function = wrong)\n    for _ in range(100000):\n        len('b')\nmany()\n";
    var evaluator: Evaluator = undefined;
    var host: Host = .{};
    try start(&evaluator, &host, .{ .heap_bytes = 1 << 20, .steps_max = 1000, .dialect = .{ .types = .none } });
    defer evaluator.deinit(std.testing.allocator);
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
    try std.testing.expectEqual(.step_limit, evaluator.failure.kind);
    try std.testing.expectEqual(null, evaluator.failure.call);
    try expect_parts(.{ .problem = evaluator.failure.message(), .starts_with_word = true }, evaluator.failure.parts());
}

test "a search takes steps for the arguments of the call" {
    // The call is at the start of the file, and nearly all of the file is its argument.
    const template = "def wrong():\n    chr('a' if True else {s})\ndef many():\n    for _ in range(5):\n        attempt(function = wrong)\nmany()\n";
    const many_tokens = "[" ++ "1," ** 1000 ++ "]";
    // One token of 1,000 steps, which is more than the run has.
    const long_token = "'" ++ "abcdefgh" ** 8000 ++ "'";
    const cases = [_]struct { []const u8, u64 }{ .{ many_tokens, 3 * 2000 }, .{ long_token, 500 } };
    for (cases) |case| {
        const source = try std.fmt.allocPrint(std.testing.allocator, template, .{case[0]});
        defer std.testing.allocator.free(source);
        var evaluator: Evaluator = undefined;
        var host: Host = .{};
        try start(&evaluator, &host, .{ .heap_bytes = 1 << 20, .steps_max = case[1], .dialect = .{ .types = .none } });
        defer evaluator.deinit(std.testing.allocator);
        try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
        try std.testing.expectEqual(.step_limit, evaluator.failure.kind);
    }
}

test "a failure that the host forgets leaves little in the heap" {
    const source = "def wrong():\n    chr('a')\ndef many():\n    for _ in range({d}):\n        attempt(function = wrong)\nmany()";
    var used: [2]usize = undefined;
    inline for (.{ 10, 110 }, &used) |count, *bytes| {
        var evaluator: Evaluator = undefined;
        var host: Host = .{};
        try start(&evaluator, &host, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = .none } });
        defer evaluator.deinit(std.testing.allocator);
        _ = try evaluator.evaluate("test.star", std.fmt.comptimePrint(source, .{count}));
        bytes.* = evaluator.heap.used_bytes();
    }
    try std.testing.expect(used[1] - used[0] < 100 * 64);
}
