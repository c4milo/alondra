//! Tests of the type checker: what it refuses with each setting of `Dialect.types`, and what it accepts.
const std = @import("std");
const alondra = @import("alondra");

const expect_string = std.testing.expectEqualStrings;

const Case = struct { source: []const u8, message: ?[]const u8 = null };

fn check_all(types: alondra.Dialect.Types, cases: []const Case) !void {
    var evaluator: alondra.Evaluator = undefined;
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = types } });
    defer evaluator.deinit(std.testing.allocator);
    for (cases) |case| {
        evaluator.reset();
        try evaluator.define("struct", alondra.struct_constructor());
        try check(&evaluator, case);
    }
}

fn check(evaluator: *alondra.Evaluator, case: Case) !void {
    errdefer std.debug.print("in the file:\n{s}\n", .{case.source});
    if (evaluator.evaluate("test.star", case.source)) |_| {
        if (case.message) |message| {
            std.debug.print("expected the failure: {s}\n", .{message});
            return error.TestUnexpectedResult;
        }
    } else |_| {
        try expect_string(case.message orelse "", evaluator.failure.message());
        try std.testing.expect(evaluator.failure.kind != .evaluation);
    }
}

test "an argument must have the type of its parameter" {
    try check_all(.optional, &.{
        .{ .source = "def f(x: int): pass\nf(1)\nf(x = 2)\n" },
        .{ .source = "def f(x: int): pass\ndef g(): f(\"a\")\n", .message = "f: for parameter x: got str, want int" },
        .{ .source = "def f(x: int): pass\ndef g(): f(True)\n", .message = "f: for parameter x: got bool, want int" },
        .{ .source = "def f(x: float): pass\ndef g(): f(1)\n", .message = "f: for parameter x: got int, want float" },
        .{ .source = "def f(x: int): pass\ndef g(): f()\n", .message = "f: missing argument for x" },
        .{ .source = "def f(x: int): pass\ndef g(): f(1, 2)\n", .message = "f: got 2 arguments, want at most 1" },
        .{ .source = "def f(port): pass\ndef g(): f(prot = 2)\n", .message = "f: unexpected keyword argument prot (did you mean port?)" },
        .{ .source = "def f(x): pass\ndef g(): f(1, x = 2)\n", .message = "f: got multiple values for parameter x" },
        .{ .source = "def f(x, *, y: str = \"\"): pass\nf(1, y = \"a\")\ndef g(): f(1, y = 2)\n", .message = "f: for parameter y: got int, want str" },
        .{ .source = "def f(*xs: int, **ys: str): pass\nf(1, 2, a = \"b\")\ndef g(): f(1, \"a\")\n", .message = "f: for parameter xs: got str, want int" },
        .{ .source = "def f(*xs: int): return xs[0] + \"a\"\n", .message = "unknown binary op: int + str" },
        .{ .source = "def f(x: int = \"a\"): pass\n", .message = "x: got str, want int" },
        .{ .source = "xs = [1]\nxs()\n", .message = "invalid call of non-function (list)" },
    });
}

test "a result must have the type after the arrow" {
    try check_all(.optional, &.{
        .{ .source = "def f(x) -> int:\n    return x\n" },
        .{ .source = "def f() -> int:\n    return \"a\"\n", .message = "the result of f: got str, want int" },
        .{ .source = "def f() -> int:\n    return\n", .message = "the result of f: got None, want int" },
        .{ .source = "def f(x) -> int:\n    if x:\n        return 1\n", .message = "f can end without a return, and its result is int" },
        .{ .source = "def f(x) -> int:\n    if x:\n        return 1\n    else:\n        fail(\"no\")\n" },
        .{ .source = "def f(x) -> int:\n    for y in x:\n        return 1\n", .message = "f can end without a return, and its result is int" },
        .{ .source = "def f() -> int: return 1\ndef g(): return f() + \"a\"\n", .message = "unknown binary op: int + str" },
        .{ .source = "def f() -> None: pass\nx = f()\n" },
    });
}

test "a display gets the type that its place expects" {
    try check_all(.optional, &.{
        .{ .source = "def f(xs: list[int | None]): pass\nf([1, None])\nf([])\n" },
        .{ .source = "x: list[int] = [1, \"a\"]\n", .message = "an element: got str, want int" },
        .{ .source = "x: dict[str, int] = {\"a\": 1, 2: 3}\n", .message = "a key: got int, want str" },
        .{ .source = "x: dict[str, list[int]] = {k: [k] for k in \"ab\".elems()}\n", .message = "an element: got str, want int" },
        .{ .source = "x: tuple[int, str] = (1, \"a\")\ny: tuple[int, ...] = (1, 2, 3)\n" },
        .{ .source = "x: tuple[int, str] = (1, 2)\n", .message = "an element: got int, want str" },
        .{ .source = "x: tuple[int, str] = (1, \"a\", 2)\n", .message = "x: got tuple[int, str, int], want tuple[int, str]" },
        .{ .source = "x: list[int] = [1] if 2 > 1 else [\"a\"]\n", .message = "an element: got str, want int" },
        .{ .source = "x: typing.Iterable[int] = [1]\ny: typing.Iterable[int] = {1: 2}\n" },
    });
}

test "a condition tells the type of a variable" {
    const head = "def f(x: int | None, y: str | int, z: list[int] | None = None):\n";
    try check_all(.optional, &.{
        .{ .source = head ++ "    return x + 1\n", .message = "unknown binary op: (int | None) + int" },
        .{ .source = head ++ "    return x + 1 if x != None else 0\n" },
        .{ .source = head ++ "    if x == None:\n        return 0\n    return x + 1\n" },
        .{ .source = head ++ "    if not x or x > 5:\n        return 0\n    return x + 1\n" },
        .{ .source = head ++ "    if x == None:\n        x = 3\n    return x + 1\n" },
        .{ .source = head ++ "    if x != None and y:\n        pass\n    return x + 1\n", .message = "unknown binary op: (int | None) + int" },
        .{ .source = head ++ "    for i in range(3):\n        if x == None:\n            continue\n        x += i\n    return 1\n" },
        .{ .source = head ++ "    if type(y) == \"string\":\n        return y.upper()\n    return y + 1\n" },
        .{ .source = head ++ "    if type(y) == \"int\":\n        return y.upper()\n", .message = "int has no .upper field or method" },
        .{ .source = head ++ "    z = z or []\n    z.append(1)\n" },
        .{ .source = head ++ "    z = z or []\n    z.append(\"a\")\n", .message = "append: for parameter 1: got str, want int" },
        .{ .source = head ++ "    return [i for i in [x, x] if i != None]\n" },
        .{ .source = head ++ "    return x and x + 1\n" },
        .{ .source = head ++ "    def g(): return x + 1\n    return g\n", .message = "unknown binary op: (int | None) + int" },
    });
}

test "each operand of a condition narrows the variables for the operands after it" {
    const head = "def f(x: int | None, y: int | None, c: bool):\n";
    const wrong = "unknown binary op: (int | None) + int";
    try check_all(.optional, &.{
        .{ .source = head ++ "    return x != None and c and y != None and x + y\n" },
        .{ .source = head ++ "    return x == None or c or y == None or x + y\n" },
        .{ .source = head ++ "    return c and (x != None and y != None) and x + y\n" },
        .{ .source = head ++ "    return not (x == None or y == None) and x + y\n" },
        .{ .source = head ++ "    return not (x != None and not (y == None)) or x + y\n" },
        // One operand can be false while the other one is true.
        .{ .source = head ++ "    return (x != None or c) and x + 1\n", .message = wrong },
        .{ .source = head ++ "    return not (x != None and c) or x and not (x == None and c) and y + 1\n", .message = wrong },
        .{ .source = head ++ "    return (x == None and c) or x + 1\n", .message = wrong },
        // The variables have their types back after the condition.
        .{ .source = head ++ "    z = x != None and c and c\n    return x + 1\n", .message = wrong },
        .{ .source = head ++ "    return [not (x == None or c), x + 1]\n", .message = wrong },
        // An operand with a type error still narrows the variables for the operands after it.
        .{ .source = head ++ "    return x != None and c.a and x + 1\n", .message = "bool has no .a field or method" },
        .{ .source = head ++ "    return c.a != None and x != None and x + 1\n", .message = "bool has no .a field or method" },
        // The checker reads the body of a loop several times. After the condition, the variables have their types back
        // each time, even when the condition has a type error.
        .{ .source = head ++ "    for i in range(3):\n        z = x != None and c and x + 1\n        x = None\n    return 0\n" },
        .{ .source = head ++ "    z = 1\n    for i in range(3):\n        z + 1\n        if x != None and c.a:\n            pass\n        z = x\n", .message = wrong },
    });
}

test "a variable has the types of its values" {
    try check_all(.optional, &.{
        .{ .source = "def f():\n    x = 1\n    x = \"a\"\n    return x + \"b\"\n" },
        .{ .source = "def f():\n    x = 1\n    x = \"a\"\n    return x + 1\n", .message = "unknown binary op: str + int" },
        .{ .source = "def f(c):\n    x = 1\n    if c: x = \"a\"\n    return x + 1\n" },
        .{ .source = "def f(c):\n    x = 1\n    if c: x = \"a\"\n    return x + None\n", .message = "unknown binary op: (str | int) + None" },
        .{ .source = "def f(c):\n    x = None\n    for i in range(3):\n        if x != None: x.append(i)\n        x = [i]\n    return x\n" },
        .{ .source = "def f():\n    x: int = 1\n    x = \"a\"\n", .message = "x: got str, want int" },
        .{ .source = "def f():\n    x: int = 1\n    x: str = \"a\"\n", .message = "x already has the type int" },
        .{ .source = "def f():\n    x = 1\n    x: int = 2\n", .message = "x already has a value: its first assignment must give the type" },
        .{ .source = "def f():\n    x: int | None = None\n    for i in range(3):\n        if x == None or x < i: x = i\n    return x\n" },
        .{ .source = "def f():\n    a, b = (1, \"b\")\n    return a + b\n", .message = "unknown binary op: int + str" },
        .{ .source = "def f():\n    a, b = (1, 2, 3)\n", .message = "too many values to unpack (got 3, want 2)" },
        .{ .source = "def f(x: int): x[0] = 1\n", .message = "int value does not support item assignment" },
        .{ .source = "def f(x: dict[str, int]): x[\"a\"] = \"b\"\n", .message = "a value: got str, want int" },
        .{ .source = "def f(x: list[int]): x += [\"a\"]\n", .message = "an element: got str, want int" },
        .{ .source = "limit = 3\ndef f(): return limit + \"a\"\n", .message = "unknown binary op: int + str" },
    });
}

test "the check of a loop that nests a type deeper in each iteration ends" {
    try check_all(.optional, &.{
        .{ .source = "def f():\n    x = ()\n    for i in range(9):\n        x = (x, i)\n    return x\n" },
        .{ .source = "def f():\n    a, b, c, d, e = 1, None, (), \"\", 1.5\n    for i in range(9):\n        a = b\n        b = c\n        c = d\n        d = e\n    return a\n" },
    });
    const depth = 40;
    comptime var source: []const u8 = "def f():\n x = ()\n";
    comptime for (1..depth + 1) |i| {
        source = source ++ " " ** i ++ "for i in range(2):\n";
    };
    try check_all(.optional, &.{.{ .source = source ++ " " ** (depth + 1) ++ "x = (x, i)\n" }});
}

test "a wrong attribute, index or iterable fails" {
    try check_all(.optional, &.{
        .{ .source = "x = \"a\".uper()\n", .message = "str has no .uper field or method (did you mean .upper?)" },
        .{ .source = "x = struct(port = 1).prot\n", .message = "struct has no .prot field or method (did you mean .port?)" },
        .{ .source = "x = struct(port = 1).port + \"a\"\n", .message = "unknown binary op: int + str" },
        .{ .source = "x = (1, \"a\")[1] + 1\n", .message = "unknown binary op: str + int" },
        .{ .source = "x = (1, \"a\")[-3]\n", .message = "index -3 out of range of tuple[int, str]" },
        .{ .source = "x = [1][\"a\"]\n", .message = "unhandled index operation list[str]" },
        .{ .source = "x = [i for i in 3]\n", .message = "int value is not iterable" },
        .{ .source = "x = [i for i in \"abc\"]\n", .message = "str value is not iterable" },
        .{ .source = "def f(x: dict[str, int]): return [k + v for k, v in x.items()]\n" },
        .{ .source = "def f(x: dict[str, int]): return x.get(\"a\") + 1\n" },
        .{ .source = "def f(x: dict[str, int]): return x[1]\n", .message = "unhandled index operation dict[str, int][int]" },
        .{ .source = "x = -\"a\"\n", .message = "unknown unary op: - str" },
        .{ .source = "x = 1 < \"a\"\n", .message = "int < str not implemented" },
        .{ .source = "x = \"a\"[\"b\":]\n", .message = "slice index: got str, want int" },
        .{ .source = "x = max([1, 2]) + 1\ny = max(1, 2) + \"a\"\n", .message = "unknown binary op: int + str" },
    });
}

test "an annotation with an unknown type fails" {
    try check_all(.optional, &.{
        .{ .source = "x: typing.Callable[[int], str] = lambda i: str(i)\n" },
        .{ .source = "def g(a: str) -> str: return a\nx: typing.Callable[[int], str] = g\n", .message = "x: got typing.Callable[[str], str], want typing.Callable[[int], str]" },
        .{ .source = "x: strng = 1\n", .message = "unknown type: strng (did you mean str?)" },
        .{ .source = "x: int[str] = 1\n", .message = "int has no type parameters" },
        .{ .source = "x: typing.Text = 1\n", .message = "unknown type: typing.Text" },
        .{ .source = "x: 3 = 1\n", .message = "got int literal, not an identifier" },
        .{ .source = "x: " ++ "tuple[" ++ "int, " ** 300 ++ "] = ()\n", .message = "the type has more than 256 names" },
        .{ .source = "x: typing.Any = 1\ny = x + \"a\" if False else 0\n" },
    });
}

test "required types refuse a missing annotation and a type that could be wrong" {
    try check_all(.required, &.{
        .{ .source = "def f(x: int): return x\n", .message = "f needs the type of its result, such as -> None" },
        .{ .source = "def f(x) -> int: return 1\n", .message = "f: parameter x needs a type" },
        .{ .source = "def f(*, x: int) -> int: return x\ny = f(x = 1)\n" },
        .{ .source = "x = sorted([3, 1], key = lambda i: -i)[0] + 1\n" },
        .{ .source = "x = [1]\nx.append(\"a\")\n", .message = "append: for parameter 1: got str, want int" },
        .{ .source = "def f(x: dict[str, int]) -> int: return x.get(\"a\") + 1\n", .message = "unknown binary op: (int | None) + int" },
        .{ .source = "def f(x: dict[str, int]) -> int: return x.get(\"a\", 0) + 1\n" },
        .{ .source = "def f(c: bool) -> int:\n    x = 1\n    if c: x = \"a\"\n    return x + 1\n", .message = "unknown binary op: (str | int) + int" },
        .{ .source = "x = [a + b for a, b in zip([1, 2], [\"a\", \"b\"])]\n", .message = "unknown binary op: int + str" },
        .{ .source = "x = [i + s for i, s in enumerate(\"a b\".split())]\n", .message = "unknown binary op: int + str" },
        .{ .source = "x = [1, [2]]\nx[1][0] = 3\n", .message = "int | list[int] value does not support item assignment" },
        .{ .source = "def f(x: list[int] | dict[int, str]) -> None: x[0] = 3\n", .message = "a value: got int, want str" },
        .{ .source = "x = {\"a\": 1}[\"a\"] + \"b\"\n", .message = "unknown binary op: int + str" },
    });
}

test "a loop has the types of all its iterations" {
    const filled_later = "def f(lines):\n    current = None\n    for line in lines:\n        if line.startswith(\"#\"): current = []\n        else: current.append(line)\nf([\"#a\", \"b\"])\n";
    const shift = "def f():\n    a, b, c, d, e = None, \"\", (), [], 5\n    for i in range(4):\n        a = b\n        b = c\n        c = d\n        d = e\n    g = lambda: a + 1\n    return g()\nf()\n";
    try check_all(.optional, &.{
        .{ .source = filled_later },
        .{ .source = shift },
        .{ .source = "def f():\n    prev = None\n    for i in range(3):\n        if i > 0: y = prev + 1\n        prev = i\nf()\n" },
        .{ .source = "def f():\n    for i in range(3):\n        for j in range(3):\n            def g(x = 1 + \"a\"): pass\n", .message = "unknown binary op: int + str" },
    });
    const too_hard = "cannot find the type of x in this loop: give it an annotation where it first gets a value";
    try check_all(.required, &.{
        .{ .source = "def f() -> None:\n    x = 1\n    for i in range(2):\n        for j in range(2):\n            for k in range(2):\n                x = 1\n                for l in range(2):\n                    y = x + 1\n                    x = \"a\"\n", .message = "unknown binary op: (int | str) + int" },
        .{ .source = "def f() -> None:\n    x = ()\n    for i in range(9): x = (x, i)\n", .message = too_hard },
        .{ .source = "def f() -> None:\n    x: tuple = ()\n    for i in range(9): x = (x, i)\n" },
    });
}

test "a test of a type tells the type of a variable" {
    const head = "def f(x: typing.Iterable[int], y: str | int, z: int | None):\n";
    try check_all(.optional, &.{
        .{ .source = head ++ "    if type(x) == \"list\": x.append(1)\n" },
        .{ .source = head ++ "    if type(x) == \"list\": x.append(\"a\")\n", .message = "append: for parameter 1: got str, want int" },
        .{ .source = head ++ "    if type(y) == type(\"\"): return y.upper()\n    return y + 1\n" },
        .{ .source = head ++ "    if type(y) in (\"string\", \"bytes\"): return y.upper()\n    return y + 1\n" },
        .{ .source = head ++ "    if z in (None, 0): return 0\n    return z + 1\n" },
        .{ .source = head ++ "    if z in (1, 2): return z + 1\n    return z + 1\n", .message = "unknown binary op: (int | None) + int" },
        .{ .source = head ++ "    if type(z) == type(None): return 0\n    return z + 1\n" },
        .{ .source = "s = struct(a = 1)\ny = s.b if hasattr(s, \"b\") else 0\n" },
        .{ .source = "s = struct(a = 1)\ny = 0 if not hasattr(s, \"a\") else s.b\n", .message = "struct has no .b field or method" },
    });
}

test "the type of a built-in call follows from its arguments" {
    try check_all(.optional, &.{
        .{ .source = "d = {}\nd.update([[\"a\", 1]])\nd.update([(\"a\", 1)], b = 2)\n" },
        .{ .source = "def f(x: dict[str, int]): return x.setdefault(\"a\") + 1\n" },
    });
    const functions = "def f(x: int) -> int: return x + 1\ndef g(x: int) -> int: return x + 2\n";
    try check_all(.required, &.{
        .{ .source = functions ++ "y = (f if 2 > 1 else g)(1) + 1\n" },
        .{ .source = functions ++ "y = (f if 2 > 1 else g)(\"a\")\n", .message = "function: for parameter x: got str, want int" },
        .{ .source = functions ++ "y = sorted([1, 2], key = f)\nz = max([1, 2], key = f) + 1\n" },
        .{ .source = functions ++ "y = sorted([\"a\"], key = f)\n", .message = "sorted: for parameter key: got typing.Callable[[int], int], want typing.Callable[[str], typing.Any] | None" },
        .{ .source = functions ++ "y = max(\"a\", \"b\", key = f)\n", .message = "max: for parameter key: got typing.Callable[[int], int], want typing.Callable[[str], typing.Any] | None" },
        .{ .source = "x: typing.Callable[[str], int] = abs\n", .message = "x: got typing.Callable[[int | float], typing.Any], want typing.Callable[[str], int]" },
        .{ .source = "def f(x: dict[str, int]) -> int: return x.setdefault(\"a\") + 1\n", .message = "setdefault: without argument 2 it uses None, want int" },
        .{ .source = "def f(x: dict[str, int]) -> int: return x.setdefault(\"a\", 2) + 1\n" },
        .{ .source = "def f(x: typing.Iterable[int]) -> int: return x[0]\n", .message = "unhandled index operation typing.Iterable[int][int]" },
        .{ .source = "def f(x: typing.Iterable[int]) -> bool: return 1 in x\n", .message = "unknown binary op: int in typing.Iterable[int]" },
        .{ .source = "def f(x: list[int], y: list[str]) -> bool: return x < y\n", .message = "list[int] < list[str] not implemented" },
        .{ .source = "def f(x: list[tuple[int, str]]) -> bool: return x < [(1, \"a\")]\n" },
    });
}

/// Two structs whose fields share the struct of the line before, so that each line doubles their size.
fn write_shared_structs(writer: *std.Io.Writer, lines: usize) !void {
    for ([_][]const u8{ "a", "b" }) |name| {
        try writer.print("{s}0 = 1\n", .{name});
        for (1..lines) |i| try writer.print("{0s}{1d} = struct(x = {0s}{2d}, y = {0s}{2d})\n", .{ name, i, i - 1 });
    }
    try writer.print("c = a{0d} if a0 else b{0d}\n", .{lines - 1});
}

test "the check of structs that share structs ends" {
    var buffer: [1 << 14]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    try write_shared_structs(&writer, 100);
    try check_all(.optional, &.{.{ .source = writer.buffered() }});
}

test "the check of a variable with many types ends" {
    var buffer: [1 << 15]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    try writer.writeAll("def f(c):\n    x = 1\n");
    for (0..70) |i| {
        try writer.writeAll("    if c: x = (");
        for (0..7) |bit| try writer.writeAll(if (i >> @intCast(bit) & 1 == 1) "1, " else "\"\", ");
        try writer.writeAll(")\n");
    }
    for (0..300) |_| try writer.writeAll("    for i in c: y = x + x\n");
    try check_all(.optional, &.{.{ .source = writer.buffered() }});
}

const with_module: alondra.Options = .{
    .dialect = .{ .types = .optional },
    .loader = .{ .find = find_module },
    .heap_bytes = 1 << 20,
};

fn find_module(_: ?*anyopaque, name: []const u8) ?[]const u8 {
    if (std.mem.eql(u8, name, "ports.star")) return "def port(name: str) -> int: return 80\nhttp = 80\nprint(\"ports\")\n";
    if (std.mem.eql(u8, name, "wrong.star")) return "def f(): return 1 + \"a\"\n";
    return null;
}

fn count_line(context: ?*anyopaque, _: []const u8) void {
    const lines: *u32 = @ptrCast(@alignCast(context.?));
    lines.* += 1;
}

test "every file is checked before the first one runs" {
    var lines: u32 = 0;
    var options = with_module;
    options.printer = .{ .context = &lines, .write = count_line };
    var evaluator: alondra.Evaluator = undefined;
    try evaluator.init(std.testing.allocator, options);
    defer evaluator.deinit(std.testing.allocator);
    const load = "load(\"ports.star\", \"port\", \"http\")\n";
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", load ++ "x = port(1)\n"));
    try expect_string("port: for parameter name: got int, want str", evaluator.failure.message());
    try std.testing.expectEqual(.type, evaluator.failure.kind);
    try std.testing.expectEqual(@as(u32, 2), evaluator.failure.position.line);
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", load ++ "load(\"wrong.star\", \"f\")\n"));
    try expect_string("wrong.star", evaluator.failure.position.file);
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", load ++ "x = http + \"a\"\n"));
    try std.testing.expectEqual(@as(u32, 0), lines);
    _ = try evaluator.evaluate("test.star", load ++ "x = port(\"a\") + http\n");
    try std.testing.expectEqual(@as(u32, 1), lines);
}

/// A source that the host corrects after the first run.
var changing_source: []const u8 = "";

fn find_changing(_: ?*anyopaque, _: []const u8) ?[]const u8 {
    return changing_source;
}

test "a module that did not compile can load again" {
    var evaluator: alondra.Evaluator = undefined;
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20, .loader = .{ .find = find_changing } });
    defer evaluator.deinit(std.testing.allocator);
    const source = "load(\"module.star\", \"x\")\ny = x\n";
    changing_source = "x = :\n";
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
    changing_source = "x = 1\n";
    _ = try evaluator.evaluate("test.star", source);
}

/// Each group `g` has 60 modules in a row, and its last one loads the first one of the group before.
fn find_in_chain(_: ?*anyopaque, name: []const u8) ?[]const u8 {
    var parts = std.mem.splitScalar(u8, name, '_');
    const group = std.fmt.parseInt(usize, parts.next().?, 10) catch return null;
    const number = std.fmt.parseInt(usize, parts.next().?, 10) catch return null;
    if (group == 0 and number == 59) return "x = 1\n";
    const next: [2]usize = if (number == 59) .{ group - 1, 0 } else .{ group, number + 1 };
    const source = &chain_sources[group][number];
    return std.fmt.bufPrint(source, "load(\"{d}_{d}\", z = \"x\")\nx = 1\n", .{ next[0], next[1] }) catch null;
}

var chain_sources: [2][60][64]u8 = undefined;

test "modules from an earlier evaluation count in the depth of the loads" {
    var evaluator: alondra.Evaluator = undefined;
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = .optional }, .loader = .{ .find = find_in_chain } });
    defer evaluator.deinit(std.testing.allocator);
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", "load(\"0_0\", \"x\")\ny = 1 + \"\"\n"));
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", "load(\"1_0\", \"x\")\n"));
    try expect_string("the modules load each other more than 64 deep", evaluator.failure.message());
}

test "nested calls of a union of functions end the check" {
    const depth = 60;
    const calls = "g(" ** depth ++ "1" ++ ")" ** depth;
    try check_all(.required, &.{.{ .source = "def f(x: int) -> int: return x\ndef h(x: int) -> int: return x\ng = f if 2 > 1 else h\ny = " ++ calls ++ "\n" }});
}

test "a condition narrows a field of a struct and an element of a tuple" {
    const head = "def port() -> int | None: return None\ns = struct(port = port(), zone = struct(name = port()))\nt = (port(), \"a\")\n";
    for ([_]alondra.Dialect.Types{ .optional, .required }) |types| try check_all(types, &.{
        .{ .source = head ++ "x = s.port + 1\n", .message = "unknown binary op: (int | None) + int" },
        .{ .source = head ++ "x = s.port + 1 if s.port != None else 0\n" },
        .{ .source = head ++ "x = s.port + 1 if s.port == None else 0\n", .message = "unknown binary op: None + int" },
        .{ .source = head ++ "x = s.zone.name + 1 if s.zone.name else 0\n" },
        .{ .source = head ++ "x = t[0] + 1 if type(t[0]) == \"int\" else 0\n" },
        .{ .source = head ++ "x = t[-2] + 1 if t[-2] not in (None, 0) else 0\n" },
        .{ .source = head ++ "x = [s.port + i for i in range(3) if s.port]\n" },
        // A condition on one field tells nothing about another one.
        .{ .source = head ++ "x = s.zone.name + 1 if s.port else 0\n", .message = "unknown binary op: (int | None) + int" },
        .{ .source = head ++ "def f() -> int:\n    if s.port == None: return 0\n    return s.port + 1\n" },
        .{ .source = head ++ "def f() -> None:\n    if s.port: print(s.port + 1)\n    print(s.port + 1)\n", .message = "unknown binary op: (int | None) + int" },
    });
}

test "a condition on a field and one on its struct work together" {
    const head = "def name() -> str | None: return \"x\"\ndef port() -> int | None: return None\n";
    const both = head ++ "def f(c: bool) -> int:\n    s = struct(p = 1, b = 1) if c else struct(p = name(), a = 1)\n";
    for ([_]alondra.Dialect.Types{ .optional, .required }) |types| try check_all(types, &.{
        .{ .source = both ++ "    if s.p != None:\n        if hasattr(s, \"b\"): return s.p + 1\n    return 0\n" },
        .{ .source = head ++ "def f() -> None:\n    s = struct(p = port())\n    if s.p == None: print(1)\n    print(s.p + 1)\n", .message = "unknown binary op: (int | None) + int" },
        .{ .source = head ++ "def f() -> int:\n    s = struct(p = port())\n    for _ in range(3):\n        if s.p == None: break\n        print(s.p + 1)\n    return 1\n" },
        .{ .source = head ++ "def f() -> int:\n    s = struct(p = port())\n    for _ in range(3):\n        if s.p == None: continue\n        print(s.p + 1)\n    return s.p\n", .message = "the result of f: got int | None, want int" },
        .{ .source = head ++ "def f() -> int:\n    s = struct(p = port())\n    if s.p == None: return 0\n    s, _ = struct(p = port()), 1\n    return s.p + 1\n", .message = "unknown binary op: (int | None) + int" },
    });
}

test "a condition narrows at most eight fields after a variable" {
    const head = "def port() -> int | None: return None\ndef f() -> int:\n    v = port()\n";
    try check_all(.optional, &.{
        .{ .source = head ++ "    s = " ++ "struct(a = " ** 8 ++ "v" ++ ")" ** 8 ++ "\n    return s" ++ ".a" ** 8 ++ " + 1 if s" ++ ".a" ** 8 ++ " else 0\n" },
        .{ .source = head ++ "    s = " ++ "struct(a = " ** 9 ++ "v" ++ ")" ** 9 ++ "\n    return s" ++ ".a" ** 9 ++ " + 1 if s" ++ ".a" ** 9 ++ " else 0\n", .message = "unknown binary op: (int | None) + int" },
    });
}

test "a loop that narrows an element still needs the type of its variable" {
    const source = "def f() -> None:\n    t = ((1,), None)\n    if type(t[0]) == \"tuple\":\n        for i in range(3):\n            t = ((t[0],), None)\n            if type(t[0]) == \"tuple\":\n                pass\n        print(t[0] + 1)\n";
    try check_all(.required, &.{.{ .source = source, .message = "cannot find the type of t in this loop: give it an annotation where it first gets a value" }});
}

test "a field that no value fits has any type only with optional types" {
    const missing = "s = struct(a = struct(b = 1))\nx = s.a.z if hasattr(s.a, \"z\") else 0\n";
    const hidden = "def f(n: str | int) -> int:\n    s = struct(p = n)\n    x = s.p if s.p == None else None\n    return x + 1\n";
    try check_all(.optional, &.{.{ .source = missing }});
    try check_all(.required, &.{
        .{ .source = missing, .message = "struct has no .z field or method" },
        .{ .source = hidden, .message = "unknown binary op: (str | int | None) + int" },
    });
}

test "a branch that does not run changes no field after it" {
    const head = "def f(n: str | None) -> str:\n    s = struct(name = n)\n    if s.name == None: return \"\"\n";
    const tail = "    return s.name.upper()\n";
    for ([_]alondra.Dialect.Types{ .optional, .required }) |types| try check_all(types, &.{
        .{ .source = head ++ "    if hasattr(s, \"port\"): print(s.name + 1)\n" ++ tail },
        .{ .source = head ++ "    if s == None: print(1)\n" ++ tail },
        .{ .source = head ++ "    for _ in range(2):\n        if hasattr(s, \"port\"): continue\n" ++ tail },
        .{ .source = head ++ "    if hasattr(s, \"port\"): s = struct(name = n)\n" ++ tail, .message = "str | None has no .upper field or method" },
    });
}

test "a loop that changes an element in its last quiet pass hides no error" {
    const head = "def f(n: int | None) -> int:\n    s = (n, 1)\n    if s[0] == None: return 0\n    b = fail\n    c = fail\n    d = fail\n";
    const loop = "    for i in range(9):\n        if i > 6:\n            d(\"x\")\n            s = (n, 1)\n        d = c\n        c = b\n        b = print\n";
    try check_all(.required, &.{.{ .source = head ++ loop ++ "    return s[0] + 1\n", .message = "cannot find the type of s in this loop: give it an annotation where it first gets a value" }});
}

test "a new value of the variable ends what a condition told about its fields and elements" {
    const head = "def port() -> int | None: return None\ndef f() -> int:\n    s = (port(), (port(), 1))\n    if s[0] == None or s[1][0] == None: return 0\n";
    const message = "unknown binary op: (int | None) + int";
    for ([_]alondra.Dialect.Types{ .optional, .required }) |types| try check_all(types, &.{
        .{ .source = head ++ "    return s[0] + s[1][0]\n" },
        .{ .source = head ++ "    s = (port(), (port(), 1))\n    return s[0] + 1\n", .message = message },
        .{ .source = head ++ "    s = (port(), (port(), 1))\n    return s[1][0] + 1\n", .message = message },
        .{ .source = head ++ "    if s[0] > 1: s = (port(), (port(), 1))\n    return s[0] + 1\n", .message = message },
        .{ .source = head ++ "    for _ in range(3):\n        print(s[0] + 1)\n    return 1\n" },
        .{ .source = head ++ "    for _ in range(3):\n        print(s[0] + 1)\n        s = (port(), (port(), 1))\n    return 1\n", .message = message },
        .{ .source = head ++ "    print([s[0] for s in [(None, 1)]])\n    return s[0]\n" },
    });
}

test "a condition tells nothing about an element that can change" {
    const head = "def port() -> int | None: return None\ndef f(xs: list[int | None], ys: dict[str, int | None]) -> int:\n";
    const message = "unknown binary op: (int | None) + int";
    try check_all(.optional, &.{
        .{ .source = head ++ "    return xs[0] + 1 if xs[0] else 0\n", .message = message },
        .{ .source = head ++ "    return ys[\"a\"] + 1 if ys[\"a\"] else 0\n", .message = message },
        .{ .source = head ++ "    s = struct(xs = xs)\n    return s.xs[0] + 1 if s.xs[0] else 0\n", .message = message },
    });
}

test "a variable that a loop assigns can get its first type from one branch of a conditional" {
    try check_all(.optional, &.{
        .{ .source = "def f():\n    xs = None\n    for i in range(3):\n        xs = [i] if i == 0 else xs + [i]\n    return xs\ny = f()\n" },
        .{ .source = "def f():\n    xs = None\n    for i in range(3):\n        xs = xs + [i] if i > 0 else [i]\n    return xs\ny = f()\n" },
        .{ .source = "def f():\n    xs = None\n    for i in range(3):\n        xs = xs + 1 if i > 0 else \"a\" + 1\n", .message = "unknown binary op: None + int" },
    });
}

test "a field of the host that can be None needs one type that fits, unless types are required" {
    const source = "m = regex.search(\"(a)(b)?\", \"a\")\nx = m.groups[1].upper() if m else \"\"\ny = int(m.groups[1]) if False else 0\nz = m.start + 1\nw = 1 if regex.search == None else 2\n";
    for ([_]alondra.Dialect.Types{ .optional, .required }) |types| {
        var evaluator: alondra.Evaluator = undefined;
        try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = types } });
        defer evaluator.deinit(std.testing.allocator);
        try evaluator.define("regex", try alondra.create_regex(&evaluator));
        try check(&evaluator, .{ .source = source, .message = if (types == .required) "str | None has no .upper field or method" else null });
    }
}
