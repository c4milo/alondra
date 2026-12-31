//! Tests of `Evaluator.evaluate_and_call`: how a host gives values to a function of a file, and what it refuses.
const std = @import("std");
const alondra = @import("alondra");

const Evaluator = alondra.Evaluator;
const Value = alondra.Value;
const expect_string = std.testing.expectEqualStrings;

const Scheme = enum { http, https };
const Zone = struct { name: []const u8, copies: u8 = 1 };
const Named = alondra.Dict([]const u8, Value);

const Fixture = struct {
    evaluator: Evaluator = undefined,
    printed: usize = 0,

    fn init(fixture: *Fixture, types: alondra.Dialect.Types) !*Evaluator {
        fixture.printed = 0;
        try fixture.evaluator.init(std.testing.allocator, .{
            .heap_bytes = 1 << 20,
            .dialect = .{ .types = types },
            .loader = .{ .find = find },
            .printer = .{ .context = fixture, .write = count },
        });
        errdefer fixture.deinit();
        try fixture.evaluator.define_type(Scheme);
        try fixture.evaluator.define_type(Zone);
        return &fixture.evaluator;
    }

    fn deinit(fixture: *Fixture) void {
        fixture.evaluator.deinit(std.testing.allocator);
    }

    fn count(context: ?*anyopaque, _: []const u8) void {
        const fixture: *Fixture = @ptrCast(@alignCast(context.?));
        fixture.printed += 1;
    }

    fn find(_: ?*anyopaque, _: []const u8) ?[]const u8 {
        return "def shared(x: int) -> None:\n    pass\n";
    }
};

/// Calls `main` with the arguments, and compares the text of its result.
fn expect_result(source: []const u8, arguments: anytype, expected: []const u8) !void {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.required);
    defer fixture.deinit();
    const result = evaluator.evaluate_and_call("test.star", source, "main", arguments) catch |err| {
        std.debug.print("{f}", .{evaluator.failure});
        return err;
    };
    try expect_string(expected, try evaluator.representation_of(result));
}

/// Calls `main` with the arguments. It must fail with this text before any code runs.
fn expect_refusal(source: []const u8, arguments: anytype, expected: []const u8) !void {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.required);
    defer fixture.deinit();
    try std.testing.expectError(error.Failed, evaluator.evaluate_and_call("test.star", source, "main", arguments));
    var buffer: [1024]u8 = undefined;
    try expect_string(expected, try std.fmt.bufPrint(&buffer, "{f}", .{evaluator.failure}));
    try std.testing.expectEqual(@as(usize, 0), fixture.printed);
}

const network =
    \\print("runs")
    \\def main(
    \\    region: str,
    \\    zones: list[str],
    \\    prefix_length: int = 20,
    \\) -> str:
    \\    return "%s %s %d" % (region, zones, prefix_length)
;

test "a struct gives the named arguments" {
    try expect_result(network, .{ .region = "us", .zones = &.{ "a", "b" } }, "\"us [\\\"a\\\", \\\"b\\\"] 20\"");
    const Inputs = struct { region: []const u8, zones: []const []const u8, prefix_length: u8 = 24 };
    const inputs: Inputs = .{ .region = "eu", .zones = &.{} };
    try expect_result(network, inputs, "\"eu [] 24\"");
}

test "a literal and a value of each type" {
    const source =
        \\def main(a: int, b: int, c: float, d: Scheme, e: Scheme, f: str | None, g: list[list[int]], h: Zone, i: bool, j: dict[str, int]) -> list[typing.Any]:
        \\    return [a, b, c, d, e, f, g, h.name, h.copies, i, j]
    ;
    try expect_result(source, .{
        .a = -5,
        .b = std.math.maxInt(u64),
        .c = 1.5,
        .d = .http,
        .e = Scheme.https,
        .f = null,
        .g = &.{ &.{ 1, 2 }, &.{} },
        .h = Zone{ .name = "z" },
        .i = true,
        .j = alondra.Dict([]const u8, u8){ .entries = &.{.{ .key = "k", .value = 3 }} },
    }, "[-5, 18446744073709551615, 1.5, \"http\", \"https\", None, [[1, 2], []], \"z\", 1, True, {\"k\": 3}]");
    try expect_result("def main() -> int:\n    return 7\n", .{}, "7");
}

test "a dict gives names that Zig does not know" {
    const zones: Named = .{ .entries = &.{.{ .key = "copies", .value = .from_small(3) }} };
    try expect_result("def main(copies: int) -> int:\n    return copies + 1\n", zones, "4");
    try expect_refusal("def main(copies: str) -> str:\n    return copies\n", zones, "test.star:1:10: main: for parameter copies: got int, want str\n");
    const twice: Named = .{ .entries = &.{ .{ .key = "copies", .value = .from_small(3) }, .{ .key = "copies", .value = .from_small(4) } } };
    try expect_refusal("print(1)\ndef main(copies: int) -> int:\n    return copies\n", twice, "test.star:2:1: main: got multiple values for parameter copies\n");
}

test "every wrong argument is an error at its parameter, before any code runs" {
    try expect_refusal(network, .{ .regoin = "us", .zones = "a", .prefix_length = null },
        \\test.star:2:1: main: unexpected keyword argument regoin (did you mean region?)
        \\test.star:3:5: main: missing argument for region
        \\test.star:4:5: main: for parameter zones: got str, want list[str]
        \\test.star:5:5: main: for parameter prefix_length: got None, want int
        \\
    );
}

test "an error names the wrong element" {
    const Case = struct { []const u8, usize, []const u8 };
    const wrong = .{ .x = &.{ "a", 2 } };
    for ([_]Case{
        .{ "list[str]", 1, "got int, want str" },
        .{ "list[str] | None", 1, "got int, want str" },
        .{ "list[Scheme]", 0, "\"a\" is not a Scheme, want \"http\" or \"https\"" },
    }) |case| {
        const annotation, const index, const message = case;
        var source_buffer: [128]u8 = undefined;
        var expected_buffer: [128]u8 = undefined;
        const source = try std.fmt.bufPrint(&source_buffer, "def main(x: {s}) -> None:\n    pass\n", .{annotation});
        const expected = try std.fmt.bufPrint(&expected_buffer, "test.star:1:10: main: for parameter x[{d}]: {s}\n", .{ index, message });
        try expect_refusal(source, wrong, expected);
    }
    const tags = alondra.Dict([]const u8, []const []const u8){ .entries = &.{.{ .key = "team", .value = &.{"web"} }} };
    try expect_refusal("def main(x: dict[str, list[int]]) -> None:\n    pass\n", .{ .x = tags }, "test.star:1:10: main: for parameter x.team[0]: got str, want int\n");
    try expect_refusal("def main(x: dict[int, typing.Any]) -> None:\n    pass\n", .{ .x = tags }, "test.star:1:10: main: for parameter x: a key: got str, want int\n");
    try expect_refusal("def main(x: Scheme) -> None:\n    pass\n", .{ .x = "htps" }, "test.star:1:10: main: for parameter x: \"htps\" is not a Scheme (did you mean \"https\"?)\n");
    try expect_refusal("def main(x: Scheme | None) -> None:\n    pass\n", .{ .x = "ftp" }, "test.star:1:10: main: for parameter x: \"ftp\" is not a Scheme, want \"http\" or \"https\"\n");
    try expect_refusal("def main(x: int) -> None:\n    pass\n", .{ .x = Zone{ .name = "z" } }, "test.star:1:10: main: for parameter x: got Zone, want int\n");
}

test "the example of the README" {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.required);
    defer fixture.deinit();
    const source = "def main(region: str, zones: list[str], copies: int = 2) -> None:\n    pass\n";
    const arguments = .{ .region = "us-east-1", .zones = &.{ "a", 1 } };
    try std.testing.expectError(error.Failed, evaluator.evaluate_and_call("sites.star", source, "main", arguments));
    var buffer: [512]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    try evaluator.failure.render(.{ .writer = &writer, .mode = .no_color });
    try expect_string(
        \\  ✗ main: for parameter zones[1]: got int, want str
        \\    sites.star:1:23
        \\
        \\    1 │ def main(region: str, zones: list[str], copies: int = 2) -> None:
        \\      │                       ^^^^^
    , std.mem.trim(u8, writer.buffered(), "\n"));
}

test "other names go to the options of the function" {
    try expect_result("def main(a: int, **rest: int) -> dict[str, int]:\n    return rest\n", .{ .a = 1, .b = 2 }, "{\"b\": 2}");
    try expect_refusal("def main(**rest: int) -> None:\n    pass\n", .{ .b = "x" }, "test.star:1:10: main: for parameter b: got str, want int\n");
}

test "the file must define the function" {
    try expect_refusal("def mian() -> None:\n    pass\n", .{}, "test.star: the file defines no function main (did you mean mian?)\n");
    for ([_][]const u8{
        "x = 1\n",
        "print(1)\nmain = 5\n",
        "main = len\n",
        "load(\"other.star\", main = \"shared\")\n",
        "load(\"other.star\", \"shared\")\nmain = shared\n",
        "load(\"other.star\", \"shared\")\nmain: typing.Callable[[int], None] = shared\n",
    }) |source| try expect_refusal(source, .{ .x = "a" }, "test.star: the file defines no function main\n");
}

test "an error of a file comes before those of the arguments" {
    try expect_refusal("def main(x: int) -> str:\n    return x\n", .{ .x = "a" }, "test.star:2:12: the result of main: got int, want str\n");
}

test "a failure in the function has its call" {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.required);
    defer fixture.deinit();
    const source = "def main(x: list[int]) -> None:\n    x.append(1)\n";
    try std.testing.expectError(error.Failed, evaluator.evaluate_and_call("test.star", source, "main", .{ .x = &.{1} }));
    var buffer: [256]u8 = undefined;
    try expect_string("test.star:2:13: cannot append to frozen list\n  test.star:2:13: in main\n", try std.fmt.bufPrint(&buffer, "{f}", .{evaluator.failure}));
}

test "the next run can correct the arguments" {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.required);
    defer fixture.deinit();
    const source = "def main(x: int) -> int:\n    return x\n";
    try std.testing.expectError(error.Failed, evaluator.evaluate_and_call("test.star", source, "main", .{ .x = "a" }));
    try std.testing.expectEqual(@as(i64, 2), (try evaluator.evaluate_and_call("test.star", source, "main", .{ .x = 2 })).small());
}

test "the kind of a failure tells wrong arguments from a wrong file" {
    const main = "def main(x: int) -> None:\n    pass\n";
    const Case = struct { []const u8, @FieldType(alondra.Failure, "kind") };
    for ([_]Case{
        .{ main, .arguments },
        .{ main ++ "main(\"a\")\n", .type },
        .{ main ++ "main(\n", .syntax },
        .{ "def other() -> None:\n    pass\n", .evaluation },
    }) |case| {
        const source, const kind = case;
        var fixture: Fixture = .{};
        const evaluator = try fixture.init(.required);
        defer fixture.deinit();
        try std.testing.expectError(error.Failed, evaluator.evaluate_and_call("test.star", source, "main", .{ .x = "a" }));
        try std.testing.expectEqual(kind, evaluator.failure.kind);
    }
}

test "a value that cannot be one of Starlark" {
    const Nested = struct { children: []const @This() = &.{} };
    var levels = [_]Nested{.{}} ** 200;
    for (levels[1..], 0..) |*level, i| level.children = levels[i..][0..1];
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.required);
    defer fixture.deinit();
    const list = (try evaluator.evaluate("list.star", "x = [1]\n")).get("x").?;
    const entries = [_]alondra.Dict(Value, Value).Entry{.{ .key = list, .value = .none }};
    const source = "def main(x: typing.Any) -> None:\n    pass\n";
    try std.testing.expectError(error.Failed, evaluator.evaluate_and_call("test.star", source, "main", .{ .x = alondra.Dict(Value, Value){ .entries = &entries } }));
    try expect_string("unhashable type: list", evaluator.failure.message());
    try std.testing.expectEqual(.arguments, evaluator.failure.kind);
    try std.testing.expectError(error.Failed, evaluator.evaluate_and_call("test.star", source, "main", .{ .x = levels[levels.len - 1] }));
    try std.testing.expectEqual(.arguments, evaluator.failure.kind);
}

test "without types, the call finds a wrong name" {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.none);
    defer fixture.deinit();
    const source = "def main(x):\n    return x\n";
    try expect_string("[1]", try evaluator.representation_of(try evaluator.evaluate_and_call("test.star", source, "main", .{ .x = &.{1} })));
    try std.testing.expectError(error.Failed, evaluator.evaluate_and_call("test.star", source, "main", .{ .y = 1 }));
    try expect_string("function main got an unexpected keyword argument y", evaluator.failure.message());
}

test "a large list takes steps" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20, .steps_max = 100, .dialect = .{ .types = .required } });
    defer evaluator.deinit(std.testing.allocator);
    const numbers = [_]i32{1} ** 200;
    const source = "def main(a: int, x: list[int]) -> None:\n    pass\n";
    try std.testing.expectError(error.Failed, evaluator.evaluate_and_call("test.star", source, "main", .{ .a = 1, .x = &numbers }));
    try std.testing.expectEqual(.step_limit, evaluator.failure.kind);
    try expect_string("test.star", evaluator.failure.position.file);
    evaluator.reset();
    // The limit does not hide the type error before it.
    try std.testing.expectError(error.Failed, evaluator.evaluate_and_call("test.star", source, "main", .{ .a = "s", .x = &numbers }));
    try expect_string("main: for parameter a: got str, want int", evaluator.failure.message());
}

/// Whether `main` takes the value for a parameter with this annotation.
fn takes(evaluator: *Evaluator, value: Value, annotation: []const u8) !bool {
    var buffer: [128]u8 = undefined;
    const source = try std.fmt.bufPrint(&buffer, "def main(x: {s}) -> None:\n    pass\n", .{annotation});
    _ = evaluator.evaluate_and_call("test.star", source, "main", .{ .x = value }) catch {
        try std.testing.expectEqual(.arguments, evaluator.failure.kind);
        return false;
    };
    return true;
}

test "the elements of each kind of collection" {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.required);
    defer fixture.deinit();
    const module = try evaluator.evaluate("values.star", "pair = (1, \"a\")\nnumbers = set([1, 2])\nnames = {\"a\": 1}\nfew = range(3)\n");
    const Case = struct { []const u8, []const u8, bool };
    for ([_]Case{
        .{ "pair", "tuple[int, str]", true },
        .{ "pair", "tuple[int, int]", false },
        .{ "pair", "tuple[int]", false },
        .{ "pair", "tuple[int, ...]", false },
        .{ "pair", "tuple[int | str, ...]", true },
        .{ "numbers", "set[int]", true },
        .{ "numbers", "set[str]", false },
        .{ "names", "typing.Iterable[str]", true },
        .{ "names", "typing.Iterable[int]", false },
        .{ "few", "typing.Iterable[int]", true },
        .{ "few", "typing.Iterable[str]", false },
    }) |case| {
        const name, const annotation, const expected = case;
        errdefer std.debug.print("{s} as {s}\n", .{ name, annotation });
        try std.testing.expectEqual(expected, try takes(evaluator, module.get(name).?, annotation));
    }
}

test "each name takes a step" {
    var evaluator: Evaluator = undefined;
    const names_len = 50_000;
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 32 << 20, .steps_max = 10 * names_len, .dialect = .{ .types = .required } });
    defer evaluator.deinit(std.testing.allocator);
    const entries = try std.testing.allocator.alloc(Named.Entry, names_len);
    defer std.testing.allocator.free(entries);
    const texts = try std.testing.allocator.alloc([8]u8, names_len);
    defer std.testing.allocator.free(texts);
    for (entries, texts, 0..) |*entry, *text, i| entry.* = .{ .key = try std.fmt.bufPrint(text, "n{d}", .{i}), .value = .from_small(1) };
    const source = "def main(**rest: int) -> int:\n    return len(rest)\n";
    const steps_before = evaluator.steps_left;
    const result = try evaluator.evaluate_and_call("test.star", source, "main", Named{ .entries = entries });
    try std.testing.expectEqual(@as(i64, names_len), result.small());
    try std.testing.expect(steps_before - evaluator.steps_left >= names_len);
}

test "each def with the name must take the arguments" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = .required, .top_level_control = true, .global_reassignment = true } });
    defer evaluator.deinit(std.testing.allocator);
    const source =
        \\if len("a") == 1:
        \\    def main(x: int) -> int:
        \\        return x
        \\else:
        \\    def main(x: int) -> int:
        \\        return -x
    ;
    try std.testing.expectEqual(@as(i64, 1), (try evaluator.evaluate_and_call("test.star", source, "main", .{ .x = 1 })).small());
    try std.testing.expectError(error.Failed, evaluator.evaluate_and_call("test.star", source, "main", .{ .x = "a" }));
    var buffer: [256]u8 = undefined;
    try expect_string("test.star:2:14: main: for parameter x: got str, want int\ntest.star:5:14: main: for parameter x: got str, want int\n", try std.fmt.bufPrint(&buffer, "{f}", .{evaluator.failure}));
}

test "only typing.Any takes a native value of the host" {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.required);
    defer fixture.deinit();
    const interface: alondra.object.Native.Interface = .{ .type_name = "ledger" };
    var ledger: u8 = 0;
    const value: Value = .from_object(try evaluator.heap.create(alondra.object.Native, 0, .{ .interface = &interface, .pointer = &ledger }));
    try std.testing.expect(try takes(evaluator, value, "typing.Any"));
    for ([_][]const u8{ "int", "Scheme", "dict[str, int]", "tuple[int, int]", "list[int]", "set[int] | None" }) |annotation| {
        try std.testing.expect(!try takes(evaluator, value, annotation));
    }
    try expect_string("main: for parameter x: got ledger, want set[int] | None", evaluator.failure.message());
}
