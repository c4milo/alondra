//! Tests of the modules with functions of a host: their calls, their types and their failures.
const std = @import("std");
const alondra = @import("alondra");

const Evaluator = alondra.Evaluator;
const expect_string = std.testing.expectEqualStrings;

const Network = struct {};

const Host = struct {
    /// The names that the files gave, in the order of the calls.
    names: [4][]const u8 = undefined,
    names_len: u32 = 0,

    const Parameters = struct { name: []const u8, size: u8 = 24 };

    fn find(host: *Host, evaluator: *Evaluator, parameters: Parameters) alondra.Error!alondra.Handle(Network) {
        if (parameters.name.len == 0) return evaluator.fail("the name is empty", .{});
        host.names[host.names_len] = parameters.name;
        host.names_len += 1;
        return .{ .index = host.names_len - 1 };
    }

    fn count(host: *Host, _: *Evaluator, _: struct {}) alondra.Error!u32 {
        return host.names_len;
    }
};

/// Gives the files `cloud.count` and `cloud.data.network`.
fn start(evaluator: *Evaluator, host: *Host, wanted: alondra.Dialect.Types) !void {
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = wanted } });
    errdefer evaluator.deinit(std.testing.allocator);
    try define(evaluator, host);
}

fn define(evaluator: *Evaluator, host: *Host) !void {
    try evaluator.define_type(alondra.Handle(Network));
    try evaluator.define("cloud", try alondra.create_module(evaluator, "cloud", host, .{ .count = Host.count, .data = .{ .network = Host.find } }));
}

test "a file calls the functions of a module and of the module inside it" {
    var evaluator: Evaluator = undefined;
    var host: Host = .{};
    try start(&evaluator, &host, .required);
    defer evaluator.deinit(std.testing.allocator);
    const source =
        \\def find(name: str) -> Network:
        \\    return cloud.data.network(name = name)
        \\
        \\networks: list[Network] = [find("a"), cloud.data.network(name = "b", size = 16)]
        \\total: int = cloud.count()
        \\kinds = [type(cloud), type(cloud.data), type(networks[0])]
    ;
    for (0..2) |_| {
        const module = try evaluator.evaluate("test.star", source);
        try std.testing.expectEqual(2, host.names_len);
        for (host.names[0..2], [_][]const u8{ "a", "b" }) |name, wanted| try expect_string(wanted, name);
        try std.testing.expectEqual(2, alondra.integer.to_i64(module.get("total").?));
        const kinds = module.get("kinds").?.as(alondra.object.List).?;
        for (kinds.slice(), [_][]const u8{ "module", "module", "Network" }) |kind, wanted| try expect_string(wanted, kind.text().?);
        evaluator.reset();
        host = .{};
        try define(&evaluator, &host);
    }
}

fn expect_failure(wanted: alondra.Dialect.Types, source: []const u8, message: []const u8) !void {
    var evaluator: Evaluator = undefined;
    var host: Host = .{};
    try start(&evaluator, &host, wanted);
    defer evaluator.deinit(std.testing.allocator);
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
    try expect_string(message, evaluator.failure.message());
    try std.testing.expectEqual(0, host.names_len);
}

test "the checker finds a mistake in a call before the file runs" {
    const cases = [_]struct { []const u8, []const u8 }{
        .{ "cloud.data.network(name = \"a\")\ncloud.data.network(name = 1)\n", "cloud.data.network: for parameter name: got int, want str" },
        .{ "cloud.data.network(nam = \"a\")\n", "cloud.data.network: unexpected keyword argument nam (did you mean name?)" },
        // The failure has the name of the function, and not the one that the file gave it.
        .{ "find = cloud.data.network\nfind(name = 1)\n", "cloud.data.network: for parameter name: got int, want str" },
        .{ "cloud.data.network()\n", "cloud.data.network: missing argument for name" },
        .{ "cloud.data.netwrk(name = \"a\")\n", "module has no .netwrk field or method (did you mean .network?)" },
        .{ "cloud.dat.network(name = \"a\")\n", "module has no .dat field or method (did you mean .data?)" },
        .{ "x: str = cloud.data.network(name = \"a\")\n", "x: got Network, want str" },
    };
    for (cases) |case| try expect_failure(.required, case[0], case[1]);
}

test "a failure for a wrong argument has the full name of the function" {
    try expect_failure(.none, "cloud.data.network(name = 1)\n", "cloud.data.network: for parameter name: got int, want str");
    try expect_failure(.none, "cloud.data.network()\n", "cloud.data.network: missing argument for name");
    try expect_failure(.none, "cloud.data.network(\"a\")\n", "cloud.data.network: takes named arguments only");
    // The host writes this message itself.
    try expect_failure(.required, "cloud.data.network(name = \"\")\n", "the name is empty");
}

/// A module with 300 functions, each with parameters of its own.
const large = blk: {
    @setEvalBranchQuota(1_000_000);
    var names: [300][]const u8 = undefined;
    for (&names, 0..) |*name, number| name.* = std.fmt.comptimePrint("network_{d}", .{number});
    var types: [names.len]type = undefined;
    for (&types, 0..) |*Type, number| Type.* = @TypeOf(Numbered(number).find);
    var members: @Struct(.auto, null, &names, &types, &@splat(.{})) = undefined;
    for (names, 0..) |name, number| @field(members, name) = Numbered(number).find;
    const made = members;
    break :blk made;
};

fn Numbered(comptime number: u32) type {
    return struct {
        const Parameters = struct { name: []const u8, number: u32 = number, tags: []const []const u8 = &.{} };

        fn find(_: *Host, _: *Evaluator, parameters: Parameters) alondra.Error!alondra.Handle(Network) {
            return .{ .index = parameters.number };
        }
    };
}

test "the checker checks a call to the last function of a large module" {
    var evaluator: Evaluator = undefined;
    var host: Host = .{};
    try start(&evaluator, &host, .required);
    defer evaluator.deinit(std.testing.allocator);
    try evaluator.define("large", try alondra.create_module(&evaluator, "large", &host, .{ .data = large }));
    const module = try evaluator.evaluate("right.star", "network: Network = large.data.network_299(name = \"a\")\n");
    try std.testing.expectEqual(299, module.get("network").?.as(alondra.object.Handle).?.index);
    try std.testing.expectError(error.Failed, evaluator.evaluate("wrong.star", "large.data.network_299(name = 1)\n"));
    try expect_string("large.data.network_299: for parameter name: got int, want str", evaluator.failure.message());
}
