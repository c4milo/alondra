//! Tests of the errors for a text that an enum of a host does not have: the texts that they list, and in which order.
const std = @import("std");
const alondra = @import("alondra");

const Evaluator = alondra.Evaluator;
const expect_string = std.testing.expectEqualStrings;

const Scheme = enum { http, https };

const Mode = enum { delay, poweroff, reboot };

const Only = enum { always };

/// As many texts as an error lists.
const Full = enum { t01, t02, t03, t04, t05, t06, t07, t08, t09, t10 };

/// The order of the texts is not the one of the alphabet.
const Long = enum { t12, t11, t10, t09, t08, t07, t06, t05, t04, t03, t02, t01 };

const Site = struct {
    scheme: Scheme = .https,
    mode: ?Mode = null,
    only: Only = .always,
    full: Full = .t01,
    long: Long = .t01,
    schemes: []const Scheme = &.{},
    named: alondra.Dict([]const u8, Scheme) = .{ .entries = &.{} },
};

const Host = struct {
    fn site(_: *Host, _: *Evaluator, _: Site) alondra.Error!void {}
};

fn start(evaluator: *Evaluator, host: *Host, types: alondra.Dialect.Types) !void {
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = types } });
    errdefer evaluator.deinit(std.testing.allocator);
    try evaluator.define_type(Scheme);
    try evaluator.define_type(Mode);
    try evaluator.define_function("site", host, Host.site);
}

fn expect_failure(types: alondra.Dialect.Types, source: []const u8, message: []const u8) !void {
    var evaluator: Evaluator = undefined;
    var host: Host = .{};
    try start(&evaluator, &host, types);
    defer evaluator.deinit(std.testing.allocator);
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
    try expect_string(message, evaluator.failure.message());
}

const Case = struct { arguments: []const u8, path: []const u8, message: []const u8 };

const cases = [_]Case{
    .{ .arguments = "scheme = \"ftp\"", .path = "scheme", .message = "\"ftp\" is not a Scheme, want \"http\" or \"https\"" },
    .{ .arguments = "scheme = \"htps\"", .path = "scheme", .message = "\"htps\" is not a Scheme (did you mean \"https\"?)" },
    .{ .arguments = "mode = \"x\"", .path = "mode", .message = "\"x\" is not a Mode, want \"delay\", \"poweroff\" or \"reboot\"" },
    .{ .arguments = "only = \"x\"", .path = "only", .message = "\"x\" is not a Only, want \"always\"" },
    .{
        .arguments = "full = \"x\"",
        .path = "full",
        .message = "\"x\" is not a Full, want \"t01\", \"t02\", \"t03\", \"t04\", \"t05\", \"t06\", \"t07\", \"t08\", \"t09\" or \"t10\"",
    },
    .{
        .arguments = "long = \"x\"",
        .path = "long",
        .message = "\"x\" is not a Long, want \"t12\", \"t11\", \"t10\", \"t09\", \"t08\", \"t07\", \"t06\", \"t05\", \"t04\", \"t03\" and 2 more",
    },
    .{ .arguments = "schemes = [\"http\", \"ftp\"]", .path = "schemes[1]", .message = "\"ftp\" is not a Scheme, want \"http\" or \"https\"" },
    .{ .arguments = "named = {\"a\": \"ftp\"}", .path = "named.a", .message = "\"ftp\" is not a Scheme, want \"http\" or \"https\"" },
};

test "the checker and a call list the texts of an enum" {
    for (cases) |case| {
        var source_buffer: [128]u8 = undefined;
        var message_buffer: [256]u8 = undefined;
        const source = try std.fmt.bufPrint(&source_buffer, "site({s})\n", .{case.arguments});
        try expect_failure(.optional, source, case.message);
        const message = try std.fmt.bufPrint(&message_buffer, "site: for parameter {s}: {s}", .{ case.path, case.message });
        try expect_failure(.none, source, message);
    }
}

test "the checker lists no texts for a union of two enums" {
    // The error names only `Mode`, so a list would leave out the texts of `Scheme`.
    try expect_failure(.optional, "x: Scheme | Mode = \"ftp\"\n", "\"ftp\" is not a Mode");
}

test "the problem of a failure has the list" {
    for ([_]alondra.Dialect.Types{ .none, .optional }) |types| {
        var evaluator: Evaluator = undefined;
        var host: Host = .{};
        try start(&evaluator, &host, types);
        defer evaluator.deinit(std.testing.allocator);
        try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", "site(scheme = \"ftp\")\n"));
        const parts = evaluator.failure.parts();
        try expect_string("\"ftp\" is not a Scheme, want \"http\" or \"https\"", parts.problem);
        try std.testing.expect(parts.mismatch == null and parts.suggestion == null);
    }
}
