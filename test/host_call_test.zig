//! Tests of `Evaluator.evaluate_and_call`: how a host gives values to a function of a file, and what it refuses.
const std = @import("std");
const alondra = @import("alondra");

const Evaluator = alondra.Evaluator;
const expect_string = std.testing.expectEqualStrings;

const Scheme = enum { http, https };
const Zone = struct { name: []const u8, copies: u8 = 1 };
const Named = alondra.Dict([]const u8, alondra.Value);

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
        return "def shared() -> None:\n    pass\n";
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
}

test "every wrong argument is an error at its parameter, before any code runs" {
    try expect_refusal(network, .{ .regoin = "us", .zones = "a", .prefix_length = null },
        \\test.star:3:5: main: missing argument for region
        \\test.star:4:5: main: for parameter zones: got str, want list[str]
        \\test.star:5:5: main: for parameter prefix_length: got None, want int
        \\test.star:2:1: main: unexpected keyword argument regoin (did you mean region?)
        \\
    );
}

test "an error names the wrong element" {
    const Case = struct { []const u8, []const u8 };
    const wrong = .{ .x = &.{ .{ "a", 1 }[0], 2 } };
    for ([_]Case{
        .{ "list[str]", "got int, want str" },
        .{ "list[str] | None", "got int, want str" },
        .{ "list[Scheme]", "\"a\" is not a Scheme" },
    }, [_]usize{ 1, 1, 0 }) |case, index| {
        const annotation, const message = case;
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
    try expect_refusal("def main(x: int) -> None:\n    pass\n", .{ .x = Zone{ .name = "z" } }, "test.star:1:10: main: for parameter x: got Zone, want int\n");
}

test "the example of the README" {
    const source = "def main(region: str, zones: list[str], copies: int = 2) -> None:\n    pass\n";
    try expect_refusal(source, .{ .region = "us-east-1", .zones = &.{ "a", 1 } }, "test.star:1:23: main: for parameter zones[1]: got int, want str\n");
}

test "other names go to the options of the function" {
    try expect_result("def main(a: int, **rest: int) -> dict[str, int]:\n    return rest\n", .{ .a = 1, .b = 2 }, "{\"b\": 2}");
    try expect_refusal("def main(**rest: int) -> None:\n    pass\n", .{ .b = "x" }, "test.star:1:10: main: for parameter b: got str, want int\n");
}

test "the file must define the function" {
    try expect_refusal("def mian() -> None:\n    pass\n", .{}, "test.star: the file has no function main (did you mean mian?)\n");
    try expect_refusal("x = 1\n", .{}, "test.star: the file has no function main\n");
    try expect_refusal("load(\"other.star\", main = \"shared\")\n", .{}, "test.star: the file has no function main\n");
    try expect_refusal("print(1)\nmain = 5\n", .{}, "test.star:1:1: main is not a function, but a value of the type int\n");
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
    const numbers = [_]u8{1} ** 200;
    const source = "def main(x: list[int]) -> None:\n    pass\n";
    try std.testing.expectError(error.Failed, evaluator.evaluate_and_call("test.star", source, "main", .{ .x = @as([]const i32, &([_]i32{1} ** numbers.len)) }));
    try std.testing.expectEqual(.step_limit, evaluator.failure.kind);
    try expect_string("test.star", evaluator.failure.position.file);
}
