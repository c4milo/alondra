//! Tests of the type errors that one run reports: it reports all of them, and does not report one mistake twice.
const std = @import("std");
const alondra = @import("alondra");

const expect_string = std.testing.expectEqualStrings;

/// Checks the file, which must fail with exactly these lines.
fn expect_failure(options: alondra.Options, source: []const u8, expected: []const u8) !void {
    errdefer std.debug.print("in the file:\n{s}\n", .{source});
    var evaluator: alondra.Evaluator = undefined;
    try evaluator.init(std.testing.allocator, options);
    defer evaluator.deinit(std.testing.allocator);
    try evaluator.define("struct", alondra.struct_constructor());
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
    var buffer: [1 << 14]u8 = undefined;
    try expect_string(expected, try std.fmt.bufPrint(&buffer, "{f}", .{evaluator.failure}));
}

const Report = struct { source: []const u8, failure: []const u8 };

fn expect_reports(types: alondra.Dialect.Types, reports: []const Report) !void {
    for (reports) |report| try expect_failure(.{ .heap_bytes = 1 << 20, .dialect = .{ .types = types } }, report.source, report.failure);
}

test "one check reports every wrong type in the order of the file" {
    try expect_reports(.optional, &.{
        .{ .source =
        \\def port(name: str) -> int:
        \\    return name
        \\limit = 1 + "a"
        \\ports = [port(1), port("b"), port(None)]
        \\def g(x: int):
        \\    for i in 3:
        \\        x.append(i)
        \\    y = -"a" if x else [2]["b"]
        \\    return "a"["b":None:"c"]
        , .failure =
        \\test.star:2:12: the result of port: got str, want int
        \\test.star:3:11: unknown binary op: int + str
        \\test.star:4:15: port: for parameter name: got int, want str
        \\test.star:4:35: port: for parameter name: got None, want str
        \\test.star:6:14: int value is not iterable
        \\test.star:7:10: int has no .append field or method
        \\test.star:8:9: unknown unary op: - str
        \\test.star:8:27: unhandled index operation list[str]
        \\test.star:9:16: slice index: got str, want int
        \\test.star:9:25: slice index: got str, want int
        \\
        },
        .{ .source =
        \\def f(a: int, b: str, c: bool = True): pass
        \\def g():
        \\    f()
        \\    f("x", 2, 3)
        \\    f(1, "x", True, 4, 1 + "y")
        \\    f(1, d = 2, a = 3, c = 4)
        , .failure =
        \\test.star:3:6: f: missing argument for a
        \\test.star:3:6: f: missing argument for b
        \\test.star:4:7: f: for parameter a: got str, want int
        \\test.star:4:12: f: for parameter b: got int, want str
        \\test.star:4:15: f: for parameter c: got int, want bool
        \\test.star:5:21: f: got 5 arguments, want at most 3
        \\test.star:5:26: unknown binary op: int + str
        \\test.star:6:10: f: unexpected keyword argument d
        \\test.star:6:17: f: got multiple values for parameter a
        \\test.star:6:28: f: for parameter c: got int, want bool
        \\
        },
    });
    try expect_reports(.required, &.{.{ .source =
        \\def f(a, b: int, c):
        \\    return b + "x"
    , .failure =
        \\test.star:1:1: f needs the type of its result, such as -> None
        \\test.star:1:7: f: parameter a needs a type
        \\test.star:1:18: f: parameter c needs a type
        \\test.star:2:14: unknown binary op: int + str
        \\
    }});
}

test "a wrong type gives one error, and not another one where the code uses it" {
    try expect_reports(.optional, &.{
        .{ .source = "x = 1 + \"a\"\ny = x.b + 1\ndef f(): return x() + [x]\n", .failure = "test.star:1:7: unknown binary op: int + str\n" },
        .{ .source = "def f(x: int | None = None):\n    x = \"a\"\n    return x.b\n", .failure = "test.star:2:9: x: got str, want int | None\n" },
        .{ .source = "def f():\n    a = 1\n    a, b = (\"a\", 2, 3)\n    return a.upper() + b.upper()\n", .failure = "test.star:3:13: too many values to unpack (got 3, want 2)\n" },
        .{ .source = "def f(x: int):\n    x[0] += 1\n    x[1 + \"a\"] += 1\n", .failure = "test.star:2:6: unhandled index operation int[int]\ntest.star:3:6: unhandled index operation int[typing.Any]\ntest.star:3:9: unknown binary op: int + str\n" },
        .{ .source = "def f(x: dict[str, int]): x[1] = \"a\"\n", .failure = "test.star:1:29: a key: got int, want str\ntest.star:1:34: a value: got str, want int\n" },
        .{ .source = "def f(x: int): return 1\ndef g(): return f(y = 2) + 1\n", .failure = "test.star:2:19: f: unexpected keyword argument y\n" },
        .{ .source = "x: tuple[int, str] = (1, 2)\n", .failure = "test.star:1:26: an element: got int, want str\n" },
        .{ .source = "x: int = 1\ndef f():\n    x = 1\n    x: str = 2 + \"a\"\n    return x + 1\n", .failure = "test.star:4:5: x already has a value: its first assignment must give the type\ntest.star:4:16: unknown binary op: int + str\n" },
        .{ .source = "def f():\n    for i in range(3):\n        for j in range(3):\n            x = i + \"a\"\n            y = x + 1\n", .failure = "test.star:4:19: unknown binary op: int + str\n" },
    });
    const functions = "def f(x: int) -> int: return x\ndef g(x: str, y: int) -> int: return y\n";
    try expect_reports(.required, &.{
        .{ .source = functions ++ "y = sorted([1], key = g)\n", .failure = "test.star:3:23: sorted: for parameter key: got typing.Callable[[str, int], int], want typing.Callable[[typing.Any], typing.Any] | None\n" },
        .{ .source = functions ++ "h = f if 2 > 1 else g\ny = h(None) + 1\n", .failure = "test.star:4:7: h: for parameter x: got None, want int\n" },
        .{ .source = "def f() -> None:\n    x = ()\n    for i in range(9): x = (x, i)\n    y = x + 1\n    z = 1 + \"a\"\n", .failure = "test.star:3:19: cannot find the type of x in this loop: give it an annotation where it first gets a value\ntest.star:5:11: unknown binary op: int + str\n" },
    });
}

test "a variable that a wrong statement assigns gives no second error" {
    const unary = "unknown unary op: - str\n";
    try expect_reports(.optional, &.{
        .{ .source = "def f():\n    x = 1\n    for i in [1]:\n        x = -\"a\"\n    return x.upper()\n", .failure = "test.star:4:13: " ++ unary },
        .{ .source = "def f():\n    x = 1\n    for i in [1]:\n        for j in 3: x = \"a\"\n    return x.upper()\n", .failure = "test.star:4:18: int value is not iterable\n" },
        .{ .source = "def f():\n    x = 1\n    for i in [1]:\n        if i:\n            x = str(-\"a\")\n            break\n    return x.upper()\n", .failure = "test.star:5:21: " ++ unary },
        .{ .source = "def f():\n    x = 1\n    x += \"a\"\n    return x.upper()\n", .failure = "test.star:3:7: unknown binary op: int + str\n" },
        .{ .source = "def f():\n    x = 1\n    x: str = \"a\"\n    return x.upper()\n", .failure = "test.star:3:5: x already has a value: its first assignment must give the type\n" },
        .{ .source = "def f():\n    x: int | None = None\n    x = -\"a\"\n    return x + 1\n", .failure = "test.star:3:9: " ++ unary },
        .{ .source = "def f():\n    x: int | None = 1\n    x += \"a\"\n    return x + 1\n", .failure = "test.star:3:7: unknown binary op: int + str\n" },
        .{ .source = "def f(x): return x\ny = sorted([1], kee = f).b\n", .failure = "test.star:2:17: sorted: unexpected keyword argument kee (did you mean key?)\n" },
        .{ .source = "def f(x: int | None, y: int):\n    x, y = [-\"a\", 2]\n    return x + y\n", .failure = "test.star:2:13: " ++ unary },
    });
}

test "the code after a wrong statement still has the declared and the inferred types" {
    try expect_reports(.optional, &.{
        .{ .source = "def f():\n    x: str = 1\n    x.uper()\n    y = str(-\"a\")\n    y.uper()\n", .failure =
        \\test.star:2:14: x: got int, want str
        \\test.star:3:6: str has no .uper field or method (did you mean .upper?)
        \\test.star:4:13: unknown unary op: - str
        \\test.star:5:6: str has no .uper field or method (did you mean .upper?)
        \\
        },
    });
}

test "a loop that is too deep gives one error" {
    comptime var source: []const u8 = "def f() -> str:\n    x = 0\n";
    comptime for (1..11) |depth| {
        source = source ++ "    " ** depth ++ "for i in [1]:\n";
    };
    const code = source ++ "    " ** 11 ++ "x = \"a\"\n    return x.upper()\n";
    try expect_reports(.required, &.{.{ .source = code, .failure = "test.star:8:34: the checker follows loops up to 5 deep: move this one to a function\n" }});
}

test "a file that the compiler refuses shows its type errors" {
    const large = "\ny = max(" ++ "1, " ** 300 ++ ")\n";
    try expect_reports(.optional, &.{
        .{ .source = "x = -\"a\"" ++ large, .failure = "test.star:1:5: unknown unary op: - str\n" },
        .{ .source = "x = 1" ++ large, .failure = "test.star:2:8: the call has more than 255 arguments\n" },
    });
}

/// `both.star` loads two files with type errors, and `broken.star` is not valid Starlark.
fn find_faulty(_: ?*anyopaque, name: []const u8) ?[]const u8 {
    const modules: std.StaticStringMap([]const u8) = .initComptime(.{
        .{ "both.star", "load(\"ports.star\", \"port\")\nload(\"names.star\", \"upper\")\nx = port + 1\n" },
        .{ "ports.star", "load(\"names.star\", \"upper\")\nport = 1 + \"a\"\n" },
        .{ "names.star", "def upper(name: str) -> str: return name.uper()\n" },
        .{ "broken.star", "x = :\n" },
    });
    return modules.get(name);
}

test "one check reports the wrong types of every file" {
    const options: alondra.Options = .{ .heap_bytes = 1 << 20, .dialect = .{ .types = .optional }, .loader = .{ .find = find_faulty } };
    const expected =
        \\names.star:1:41: str has no .uper field or method (did you mean .upper?)
        \\ports.star:2:10: unknown binary op: int + str
        \\test.star:3:7: upper: for parameter name: got int, want str
        \\
    ;
    try expect_failure(options, "load(\"both.star\", \"x\")\nload(\"names.star\", \"upper\")\nupper(1)\n", expected);
    try expect_failure(options, "load(\"both.star\", \"x\")\nload(\"broken.star\", y = \"x\")\n", "broken.star:1:5: got ':', want primary expression\n");
}

test "a file whose loads had type errors can be checked again" {
    var evaluator: alondra.Evaluator = undefined;
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = .optional }, .loader = .{ .find = find_faulty } });
    defer evaluator.deinit(std.testing.allocator);
    for (0..2) |_| {
        try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", "load(\"both.star\", \"x\")\n"));
        try std.testing.expectEqual(@as(usize, 2), evaluator.failure.type_errors.len);
        try expect_string("names.star", evaluator.failure.position.file);
        try expect_string(evaluator.failure.type_errors[0].message, evaluator.failure.message());
    }
    _ = try evaluator.evaluate("test.star", "x = 1\n");
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", "x = 1 // 0\n"));
    try std.testing.expectEqual(@as(usize, 0), evaluator.failure.type_errors.len);
}

test "a failure counts the type errors that it has no room for" {
    const max = alondra.limits.type_errors_max;
    var evaluator: alondra.Evaluator = undefined;
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = .optional } });
    defer evaluator.deinit(std.testing.allocator);
    const source = "x = [\n" ++ "-\"a\",\n" ** (max + 3) ++ "]\n";
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
    try std.testing.expectEqual(max, evaluator.failure.type_errors.len);
    try std.testing.expectEqual(@as(usize, 3), evaluator.failure.type_errors_omitted);
    var buffer: [1 << 14]u8 = undefined;
    const text = try std.fmt.bufPrint(&buffer, "{f}", .{evaluator.failure});
    try std.testing.expect(std.mem.endsWith(u8, text, "\ntype errors not shown: 3\n"));
}

test "a file with too many wrong names has a message and a suggestion for each error that is shown" {
    const max = alondra.limits.type_errors_max;
    const cases = [_]struct { start: []const u8, item: []const u8, message: []const u8 }{
        .{ .start = "s = \"\"\n", .item = "s.uper,\n", .message = "str has no .uper field or method (did you mean .upper?)" },
        .{ .start = "def f(port = 0): pass\n", .item = "f(prt = 1),\n", .message = "f: unexpected keyword argument prt (did you mean port?)" },
    };
    for (cases) |case| {
        var source: std.Io.Writer.Allocating = .init(std.testing.allocator);
        defer source.deinit();
        try source.writer.print("{s}x = [\n", .{case.start});
        for (0..max + 3) |_| try source.writer.writeAll(case.item);
        try source.writer.writeAll("]\n");
        var evaluator: alondra.Evaluator = undefined;
        try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = .optional } });
        defer evaluator.deinit(std.testing.allocator);
        try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source.written()));
        try std.testing.expectEqual(@as(usize, 3), evaluator.failure.type_errors_omitted);
        try std.testing.expectEqual(max, evaluator.failure.type_errors.len);
        for (evaluator.failure.type_errors) |found| try expect_string(case.message, found.message);
    }
}

/// Cancels the run at its second module. The first one has a type error.
fn find_and_cancel(context: ?*anyopaque, name: []const u8) ?[]const u8 {
    const evaluator: *alondra.Evaluator = @ptrCast(@alignCast(context.?));
    if (std.mem.eql(u8, name, "faulty.star")) return "x = 1 + \"a\"\n";
    evaluator.cancel();
    return "y = 1\n";
}

test "a cancelled run does not report its type errors" {
    var evaluator: alondra.Evaluator = undefined;
    try evaluator.init(std.testing.allocator, .{
        .heap_bytes = 1 << 20,
        .dialect = .{ .types = .optional },
        .loader = .{ .context = &evaluator, .find = find_and_cancel },
    });
    defer evaluator.deinit(std.testing.allocator);
    const source = "load(\"faulty.star\", \"x\")\nload(\"other.star\", \"y\")\n";
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
    try std.testing.expect(evaluator.failure.kind == .cancelled);
    try expect_string("the run was cancelled", evaluator.failure.message());
    try std.testing.expectEqual(0, evaluator.failure.type_errors.len);
}

test "a check that ends at a limit keeps the type errors before it" {
    const first = "x = 1 + \"a\"\n";
    const source = first ++ "y = [" ++ "struct(a = 1), " ** 200 ++ "]\nz = -\"a\"\n";
    const options: alondra.Options = .{ .heap_bytes = 1 << 20, .steps_max = 100, .dialect = .{ .types = .optional } };
    try expect_failure(options, source, "test.star:1:7: unknown binary op: int + str\n");
    // Among heaps of growing sizes, one is full between the two errors.
    var counts: [3]usize = @splat(0);
    for (16..256) |size| {
        var evaluator: alondra.Evaluator = undefined;
        try evaluator.init(std.testing.allocator, .{ .heap_bytes = size << 10, .dialect = .{ .types = .optional } });
        defer evaluator.deinit(std.testing.allocator);
        try evaluator.define("struct", alondra.struct_constructor());
        try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
        const count = evaluator.failure.type_errors.len;
        try std.testing.expectEqual(count == 0, evaluator.failure.kind == .heap_full);
        counts[count] += 1;
    }
    for (counts) |count| try std.testing.expect(count > 0);
}
