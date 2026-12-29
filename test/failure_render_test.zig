//! Tests of what a person sees when a run fails: `Failure.render`.
const std = @import("std");
const alondra = @import("alondra");

const Mode = std.Io.Terminal.Mode;

/// Runs the file, which must fail, and compares what the person sees.
fn expect_render(options: alondra.Options, mode: Mode, source: []const u8, expected: []const u8) !void {
    var evaluator: alondra.Evaluator = undefined;
    try evaluator.init(std.testing.allocator, options);
    defer evaluator.deinit(std.testing.allocator);
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
    var buffer: [1 << 14]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    try evaluator.failure.render(.{ .writer = &writer, .mode = mode });
    try std.testing.expectEqualStrings(expected, writer.buffered());
}

const typed: alondra.Options = .{ .heap_bytes = 1 << 20, .dialect = .{ .types = .optional } };
const untyped: alondra.Options = .{ .heap_bytes = 1 << 20 };

test "each type error has its line and a marker" {
    try expect_render(typed, .no_color,
        \\def label(site: str) -> str:
        \\    return site.uper()
        \\port = 8000 + "80"
    ,
        \\
        \\  ✗ str has no .uper field or method
        \\    test.star:2:16
        \\
        \\    2 │     return site.uper()
        \\      │                ^^^^^ did you mean .upper?
        \\
        \\  ✗ unknown binary op: int + str
        \\    test.star:3:13
        \\
        \\    3 │ port = 8000 + "80"
        \\      │             ^
        \\
        \\  2 type errors
        \\
        \\
    );
}

test "one type error has no total" {
    try expect_render(typed, .no_color, "print(-\"a\")\r\n",
        \\
        \\  ✗ unknown unary op: - str
        \\    test.star:1:7
        \\
        \\    1 │ print(-"a")
        \\      │       ^
        \\
        \\
    );
}

test "a terminal gets colors" {
    const expected =
        "\n  \x1b[31m✗ \x1b[0m\x1b[1mundefined: por\x1b[0m\n" ++
        "    \x1b[36mtest.star:2:7\x1b[0m\n" ++
        "\x1b[2m\n    2 │ \x1b[0mprint(por)\n" ++
        "     \x1b[2m │ \x1b[0m      \x1b[31m^^^\x1b[0m \x1b[32mdid you mean port?\x1b[0m\n\n";
    try expect_render(untyped, .escape_codes, "port = 1\nprint(por)\n", expected);
}

test "a failure in a function shows where each call was" {
    try expect_render(untyped, .no_color,
        \\def check(port):
        \\    fail("bad port\nuse 443")
        \\def site(port):
        \\    check(port)
        \\site(80)
    ,
        \\
        \\  ✗ fail: bad port
        \\    use 443
        \\    test.star:2:9
        \\
        \\    2 │     fail("bad port\nuse 443")
        \\      │         ^
        \\
        \\    check called at test.star:4:10
        \\    site called at test.star:5:5
        \\
        \\
    );
}

test "a failure in a call of the host names the function" {
    var evaluator: alondra.Evaluator = undefined;
    try evaluator.init(std.testing.allocator, untyped);
    defer evaluator.deinit(std.testing.allocator);
    const module = try evaluator.evaluate("test.star", "def check(): fail(1)\ndef start(): check()\n");
    try std.testing.expectError(error.Failed, evaluator.call(module.get("start").?, &.{}));
    var buffer: [1 << 10]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    try evaluator.failure.render(.{ .writer = &writer, .mode = .no_color });
    try std.testing.expect(std.mem.endsWith(u8, writer.buffered(), "\n    check called at test.star:2:19\n    in start\n\n"));
}

test "an error at the end of the file has a marker after the code" {
    try expect_render(untyped, .no_color, "x = (1 +\r\n",
        \\
        \\  ✗ got end of file, want primary expression
        \\    test.star:2:1
        \\
        \\    2 │ 
        \\      │ ^
        \\
        \\
    );
}

test "a failure without a line shows its message and its file" {
    try expect_render(.{ .heap_bytes = 1 << 20, .steps_max = 2, .dialect = .{ .types = .optional } }, .no_color, "x = [1, 2, 3]\n",
        \\
        \\  ✗ the limit of 2 steps was reached
        \\    test.star
        \\
        \\
    );
}

test "the total counts the type errors that are not shown" {
    var evaluator: alondra.Evaluator = undefined;
    try evaluator.init(std.testing.allocator, typed);
    defer evaluator.deinit(std.testing.allocator);
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", "print(-\"a\")\n" ** 70));
    var buffer: [1 << 14]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    try evaluator.failure.render(.{ .writer = &writer, .mode = .no_color });
    try std.testing.expect(std.mem.endsWith(u8, writer.buffered(), "\n\n  70 type errors (64 shown)\n\n"));
}

test "a file cannot control the terminal" {
    try expect_render(untyped, .no_color, "fail(\"\\x1b[2J\", \"\u{202e}\\n\\x1b[2J\")\n",
        \\
        \\  ✗ fail: ?[2J ?
        \\    ?[2J
        \\    test.star:1:5
        \\
        \\    1 │ fail("\x1b[2J", "?\n\x1b[2J")
        \\      │     ^
        \\
        \\
    );
}

test "a failure does not need the name that the host gave" {
    var evaluator: alondra.Evaluator = undefined;
    try evaluator.init(std.testing.allocator, untyped);
    defer evaluator.deinit(std.testing.allocator);
    var name = "test.star".*;
    try std.testing.expectError(error.Failed, evaluator.evaluate(&name, "x = = 1\n"));
    @memset(&name, 'x');
    try std.testing.expectEqualStrings("test.star", evaluator.failure.position.file);
}
