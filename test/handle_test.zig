//! Tests of `alondra.Handle`, which a file can pass on but not read.
const std = @import("std");
const alondra = @import("alondra");

const Evaluator = alondra.Evaluator;
const Types = alondra.Dialect.Types;
const expect_string = std.testing.expectEqualStrings;

const Network = struct { name: []const u8 };
const Secret = opaque {};
const Subnet = struct {
    network: alondra.Handle(Network),
    peers: []const alondra.Handle(Network) = &.{},
    token: ?alondra.Handle(Secret) = null,
};

const subnets_max = 4;

const Plan = struct {
    networks: u32 = 0,
    subnets: [subnets_max]Subnet = undefined,
    subnets_len: usize = 0,

    fn add_network(plan: *Plan, _: *Evaluator, _: Network) alondra.Error!alondra.Handle(Network) {
        defer plan.networks += 1;
        return .{ .index = plan.networks };
    }

    fn add_subnet(plan: *Plan, _: *Evaluator, subnet: Subnet) alondra.Error!void {
        plan.subnets[plan.subnets_len] = subnet;
        plan.subnets_len += 1;
    }

    fn find_secret(_: *Plan, _: *Evaluator, _: struct {}) alondra.Error!alondra.Handle(Secret) {
        return .{ .index = 0 };
    }
};

fn init(evaluator: *Evaluator, plan: *Plan, types: Types) !void {
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = types } });
    errdefer evaluator.deinit(std.testing.allocator);
    try evaluator.define_type(alondra.Handle(Network));
    try evaluator.define_type(alondra.Handle(Secret));
    try evaluator.define_function("network", plan, Plan.add_network);
    try evaluator.define_function("subnet", plan, Plan.add_subnet);
    try evaluator.define_function("secret", plan, Plan.find_secret);
}

test "a file passes a handle from one function of the host to another" {
    var evaluator: Evaluator = undefined;
    var plan: Plan = .{};
    try init(&evaluator, &plan, .required);
    defer evaluator.deinit(std.testing.allocator);
    _ = try evaluator.evaluate("test.star",
        \\first = network(name = "a")
        \\others: list[Network] = [network(name = n) for n in ["b", "c"]]
        \\def connect(to: Network, token: Secret | None = None) -> None:
        \\    subnet(network = to, peers = others, token = token)
        \\def count(x: Network | int) -> int:
        \\    if type(x) == "Network":
        \\        return 1
        \\    return x + 1
        \\count(first)
        \\connect(first)
        \\connect(others[1], token = secret())
    );
    try std.testing.expectEqual(@as(usize, 2), plan.subnets_len);
    try std.testing.expectEqual(@as(u32, 0), plan.subnets[0].network.index);
    try std.testing.expectEqual(@as(u32, 2), plan.subnets[0].peers[1].index);
    try std.testing.expect(plan.subnets[0].token == null);
    try std.testing.expectEqual(@as(u32, 2), plan.subnets[1].network.index);
    try std.testing.expectEqual(@as(u32, 0), plan.subnets[1].token.?.index);
}

test "a file can print, compare and use a handle as a key, but cannot see its index" {
    var evaluator: Evaluator = undefined;
    var plan: Plan = .{};
    try init(&evaluator, &plan, .none);
    defer evaluator.deinit(std.testing.allocator);
    const module = try evaluator.evaluate("test.star",
        \\net = network(name = "a")
        \\token = secret()
        \\shown = [str(net), repr([token]), "%s %r" % (net, token), "{}".format(token), type(net), str(dir(net))]
        \\# The two have the same index, but not the same type.
        \\compared = [net == net, [net] == [net], net == token, net == network(name = "b"), net == 0, token == "a", bool(net)]
        \\names = {net: "net", token: "token"}
        \\found = [names[net], names[token], hasattr(net, "index")]
    );
    const cases = [_]struct { []const u8, []const u8 }{
        .{ "shown", "[\"<Network>\", \"[<Secret>]\", \"<Network> <Secret>\", \"<Secret>\", \"Network\", \"[]\"]" },
        .{ "compared", "[True, True, False, False, False, False, True]" },
        .{ "found", "[\"net\", \"token\", False]" },
    };
    for (cases) |case| try expect_string(case[1], try evaluator.representation_of(module.get(case[0]).?));
}

test "two handles that the host made with the same index are equal, and are the same key" {
    var evaluator: Evaluator = undefined;
    var plan: Plan = .{};
    try init(&evaluator, &plan, .none);
    defer evaluator.deinit(std.testing.allocator);
    const module = try evaluator.evaluate("test.star", "is_equal = secret() == secret()\nfound = {secret(): 1}[secret()]\n");
    try std.testing.expect(module.get("is_equal").? == .true);
    try std.testing.expectEqual(@as(i64, 1), module.get("found").?.small());
}

test "a format refuses a handle whose target is not formattable" {
    const Token = opaque {
        pub const is_formattable = false;
    };
    const Host = struct {
        fn find(_: *const @This(), _: *Evaluator, _: struct {}) alondra.Error!alondra.Handle(Token) {
            return .{ .index = 0 };
        }
    };
    for ([_][]const u8{
        "\"%s\" % token",         "\"%r\" % token",              "\"a %s %s\" % (1, token)", "\"%(t)s\" % {\"t\": token}",
        "\"%s\" % [token]",       "\"%s\" % {\"t\": [token]}",   "\"%s\" % {token: 1}",      "\"%s\" % struct(t = token)",
        "\"a {}\".format(token)", "\"{t!r}\".format(t = token)", "\"{}\".format((token,))",
    }) |expression| {
        var evaluator: Evaluator = undefined;
        try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20 });
        defer evaluator.deinit(std.testing.allocator);
        try evaluator.define("struct", alondra.struct_constructor());
        try evaluator.define_function("find", &Host{}, Host.find);
        const source = try std.fmt.allocPrint(std.testing.allocator, "token = find()\nshown = str(token) + repr([token])\nx = {s}\n", .{expression});
        defer std.testing.allocator.free(source);
        try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
        try expect_string("cannot format a value of type Token", evaluator.failure.message());
        try std.testing.expectEqual(3, evaluator.failure.position.line);
    }
}

fn expect_failure(types: Types, kind: @FieldType(alondra.Failure, "kind"), source: []const u8, message: []const u8) !void {
    var evaluator: Evaluator = undefined;
    var plan: Plan = .{};
    try init(&evaluator, &plan, types);
    defer evaluator.deinit(std.testing.allocator);
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
    try expect_string(message, evaluator.failure.message());
    try std.testing.expectEqual(kind, evaluator.failure.kind);
}

const values = "net = network(name = \"a\")\ntoken = secret()\n";

test "a run and the checker refuse the same uses of a handle" {
    const cases = [_]struct { source: []const u8, message: []const u8, checker_message: ?[]const u8 = null }{
        .{ .source = "x = net.id\n", .message = "Network has no .id field or method" },
        .{ .source = "x = net + net\n", .message = "unknown binary op: Network + Network" },
        .{ .source = "x = \"Bearer \" + token\n", .message = "unknown binary op: string + Secret", .checker_message = "unknown binary op: str + Secret" },
        .{ .source = "x = net < net\n", .message = "Network < Network not implemented" },
        .{ .source = "x = net[0]\n", .message = "unhandled index operation Network[int]" },
        .{ .source = "x = [y for y in net]\n", .message = "Network value is not iterable" },
        .{ .source = "subnet(network = token)\n", .message = "subnet: for parameter network: got Secret, want Network" },
        .{ .source = "subnet(network = 0)\n", .message = "subnet: for parameter network: got int, want Network" },
        .{
            .source = "subnet(network = net, token = net)\n",
            .message = "subnet: for parameter token: got Network, want Secret",
            .checker_message = "subnet: for parameter token: got Network, want Secret | None",
        },
    };
    inline for (cases) |case| {
        try expect_failure(.none, .evaluation, values ++ case.source, case.message);
        try expect_failure(.required, .type, values ++ case.source, case.checker_message orelse case.message);
    }
}

test "the checker knows that a handle is not a struct, and is never false" {
    try expect_failure(.required, .type, values ++ "x: struct = net\n", "x: got Network, want struct");
    try expect_failure(.required, .type, values ++ "x: str = net and 1\n", "x: got int, want str");
}

test "a file cannot make a handle" {
    try expect_failure(.none, .syntax, "x = Network(name = \"a\")\n", "undefined: Network (did you mean network?)");
}

test "two targets with the same full name have different types" {
    // Without `self` in `type.Handle`, a release build gives the two types one address.
    const Development = blk: {
        const Token = struct { name: []const u8 };
        break :blk Token;
    };
    const Production = blk: {
        const Token = struct { name: []const u8 };
        break :blk Token;
    };
    try expect_string(@typeName(Development), @typeName(Production));
    const Host = struct {
        fn find(_: *const @This(), _: *Evaluator, _: struct {}) alondra.Error!alondra.Handle(Development) {
            return .{ .index = 0 };
        }

        fn deploy(_: *const @This(), _: *Evaluator, _: struct { token: alondra.Handle(Production) }) alondra.Error!void {}
    };
    inline for (.{ Types.none, Types.required }) |types| {
        var evaluator: Evaluator = undefined;
        try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = types } });
        defer evaluator.deinit(std.testing.allocator);
        try evaluator.define_function("find", &Host{}, Host.find);
        try evaluator.define_function("deploy", &Host{}, Host.deploy);
        try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", "deploy(token = find())\n"));
        try expect_string("deploy: for parameter token: got Token, want Token", evaluator.failure.message());
    }
}

test "a name can be defined again for the same type, but not for another" {
    var evaluator: Evaluator = undefined;
    var plan: Plan = .{};
    try init(&evaluator, &plan, .none);
    defer evaluator.deinit(std.testing.allocator);
    try evaluator.define_type(alondra.Handle(Network));
    try std.testing.expectError(error.Failed, evaluator.define_type(Network));
    try expect_string("define_type: Network is already the name of another type", evaluator.failure.message());
}
