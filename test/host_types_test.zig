//! Tests of the functions and types that Zig declares: what the checker and the calls do with them.
const std = @import("std");
const alondra = @import("alondra");

const Evaluator = alondra.Evaluator;
const expect = std.testing.expect;
const expect_string = std.testing.expectEqualStrings;

const Scheme = enum { http, https };

const Check = struct {
    path: []const u8,
    every_seconds: u16 = 30,
};

const Site = struct {
    name: []const u8,
    scheme: Scheme = .https,
    port: ?u16 = null,
    weight: f64 = 1,
    checks: []const Check = &.{},
    tags: alondra.Dict([]const u8, i64) = .{ .entries = &.{} },
    extra: alondra.Value = .none,
};

const Address = struct { host: []const u8, port: u16 };

const sites_max = 8;

const Host = struct {
    sites: [sites_max]Site = undefined,
    len: usize = 0,

    fn add(host: *Host, evaluator: *Evaluator, site: Site) alondra.Error!Address {
        if (host.len == sites_max) return evaluator.fail("more than {d} sites", .{sites_max});
        host.sites[host.len] = site;
        host.len += 1;
        return .{ .host = site.name, .port = site.port orelse 443 };
    }
};

fn run(evaluator: *Evaluator, host: *Host, types: alondra.Dialect.Types, source: []const u8) !*alondra.Module {
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = types } });
    errdefer evaluator.deinit(std.testing.allocator);
    try evaluator.define_type(Scheme);
    try evaluator.define_type(Check);
    try evaluator.define_type(Address);
    try evaluator.define_function("site", host, Host.add);
    return evaluator.evaluate("test.star", source) catch |err| {
        std.testing.allocator.free(last_failure);
        last_failure = try std.testing.allocator.dupe(u8, evaluator.failure.message());
        return err;
    };
}

var last_failure: []const u8 = &.{};

test "a call fills the Zig struct" {
    var evaluator: Evaluator = undefined;
    var host: Host = .{};
    const module = try run(&evaluator, &host, .required,
        \\def add(name: str, scheme: Scheme) -> Address:
        \\    return site(name = name, scheme = scheme, port = 80, weight = 2,
        \\        checks = [Check(path = "/" + p) for p in ["a", "b"]], tags = {"zone": 3})
        \\address = add("shop", "http")
        \\where = address.host + ":" + str(address.port)
        \\site(name = "docs")
        \\shown = str(Check(path = "/", every_seconds = 5))
        \\is_same = Check(path = "/") == Check(path = "/", every_seconds = 30)
        \\kind = type(address)
    );
    defer evaluator.deinit(std.testing.allocator);
    try std.testing.expectEqual(@as(usize, 2), host.len);
    const shop = host.sites[0];
    try expect_string("shop", shop.name);
    try std.testing.expectEqual(Scheme.http, shop.scheme);
    try std.testing.expectEqual(@as(?u16, 80), shop.port);
    try std.testing.expectEqual(@as(f64, 2), shop.weight);
    try expect_string("/b", shop.checks[1].path);
    try expect_string("zone", shop.tags.entries[0].key);
    try std.testing.expectEqual(@as(i64, 3), shop.tags.entries[0].value);
    try std.testing.expectEqual(@as(?u16, null), host.sites[1].port);
    try expect_string("shop:80", module.get("where").?.text().?);
    try expect_string("Check(every_seconds = 5, path = \"/\")", module.get("shown").?.text().?);
    try expect_string("Address", module.get("kind").?.text().?);
    try expect(module.get("is_same").? == .true);
}

fn expect_failure(types: alondra.Dialect.Types, source: []const u8, message: []const u8) !void {
    var evaluator: Evaluator = undefined;
    var host: Host = .{};
    try std.testing.expectError(error.Failed, run(&evaluator, &host, types, source));
    defer {
        std.testing.allocator.free(last_failure);
        last_failure = &.{};
    }
    try expect_string(message, last_failure);
}

test "the checker knows the types of the host" {
    const cases = [_]struct { []const u8, []const u8 }{
        .{ "site(name = 1)\n", "site: for parameter name: got int, want str" },
        .{ "site()\n", "site: missing argument for name" },
        .{ "site(name = \"a\", prot = 1)\n", "site: unexpected keyword argument prot (did you mean port?)" },
        .{ "site(\"a\")\n", "site: takes named arguments only" },
        .{ "site(name = \"a\", scheme = \"htp\")\n", "\"htp\" is not a Scheme (did you mean \"http\"?)" },
        .{ "site(name = \"a\", checks = [Check(path = \"/\"), \"b\"])\n", "an element: got str, want Check" },
        .{ "site(name = \"a\", tags = {\"b\": \"c\"})\n", "a value: got str, want int" },
        .{ "x = site(name = \"a\").prt\n", "Address has no .prt field or method (did you mean .port?)" },
        .{ "x: Chek = Check(path = \"/\")\n", "unknown type: Chek (did you mean Check?)" },
        .{ "x: Check = site(name = \"a\")\n", "x: got Address, want Check" },
    };
    for (cases) |case| try expect_failure(.optional, case[0], case[1]);
}

test "a call checks what the checker does not know" {
    const cases = [_]struct { []const u8, []const u8 }{
        .{ "x = [1]\nsite(name = x[0])\n", "site: for parameter name: got int, want str" },
        .{ "site(name = \"a\", port = 70000)\n", "site: for parameter port: 70000 is not between 0 and 65535" },
        .{ "site(name = \"a\", port = 1 << 70)\n", "site: for parameter port: 1180591620717411303424 is not between 0 and 65535" },
        .{ "site(name = \"a\", scheme = \"ht\" + \"p\")\nsite(name = \"b\", scheme = \"ht\" + \"tpp\")\n", "site: for parameter scheme: \"htp\" is not a Scheme (did you mean \"http\"?)" },
        .{ "x = [Check(path = \"/\"), 3]\nsite(name = \"a\", checks = x)\n", "site: for parameter checks[1]: got int, want Check" },
        .{ "x = {\"zone\": \"b\"}\nsite(name = \"a\", tags = x)\n", "site: for parameter tags.zone: got str, want int" },
        .{ "x = {3: 3}\nsite(name = \"a\", tags = x)\n", "site: for parameter tags: a key: got int, want str" },
        .{ "x = [\"a\"]\nsite(*x)\n", "site: takes named arguments only" },
        .{ "x = {}\nsite(**x)\n", "site: missing argument for name" },
    };
    for (cases) |case| try expect_failure(.optional, case[0], case[1]);
    // The same values without the checker.
    try expect_failure(.none, "site(name = 1)\n", "site: for parameter name: got int, want str");
    try expect_failure(.none, "site(name = \"a\", checks = [site(name = \"b\")])\n", "site: for parameter checks[0]: got Address, want Check");
}

const Numbers = struct { wide: f64 = 0, narrow: f32 = 0 };

fn double(_: *const Host, _: *Evaluator, numbers: Numbers) alondra.Error!f64 {
    return numbers.wide * 2;
}

fn name_scheme(_: *const Host, _: *Evaluator, _: struct {}) alondra.Error![:0]const u8 {
    return @tagName(Scheme.http);
}

fn run_numbers(source: []const u8, message: ?[]const u8) !void {
    var evaluator: Evaluator = undefined;
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = .required } });
    defer evaluator.deinit(std.testing.allocator);
    const host: Host = .{};
    try evaluator.define_type(Numbers);
    try evaluator.define_function("double", &host, double);
    try evaluator.define_function("name_scheme", &host, name_scheme);
    if (evaluator.evaluate("test.star", source)) |_| {
        try expect(message == null);
    } else |_| try expect_string(message orelse "", evaluator.failure.message());
}

test "a number of the host is a float in a file" {
    try run_numbers("x: float = double(wide = 1)\ny: float = Numbers(wide = 2).wide\nz = name_scheme().upper()\n", null);
    try run_numbers("double(wide = float(\"inf\"))\n", null);
    try run_numbers("double(narrow = 1e300)\n", "double: for parameter narrow: 1e+300 is too large");
    const huge = "((1 << 512) << 512) << 512";
    try run_numbers("x = len(str(" ++ huge ++ "))\ndouble(wide = " ++ huge ++ ")\n", "double: for parameter wide: the integer is too large");
}

const Node = struct { name: []const u8, children: []const Node = &.{} };

test "a value that holds itself does not reach the host" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20 });
    defer evaluator.deinit(std.testing.allocator);
    try evaluator.define_type(Node);
    _ = try evaluator.evaluate("test.star", "Node(name = \"b\", children = [Node(name = \"a\")])\n");
    const cycle = "n = Node(name = \"a\")\nn.children.append(n)\nNode(name = \"b\", children = [n])\n";
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", cycle));
    try expect_string("a value of the host nests more than 128 deep", evaluator.failure.message());
}

test "two structs or two enums with the same full name are different types" {
    // Without `self` in `type.Record` and `type.Choice`, a release build gives the two types one address.
    const first = blk: {
        const Token = struct { name: []const u8, size: u32 = 1 };
        const Mode = enum { fast, safe };
        break :blk .{ Token, Mode };
    };
    const second = blk: {
        const Token = struct { name: []const u8, size: u32 = 2 };
        const Mode = enum { fast, safe };
        break :blk .{ Token, Mode };
    };
    var evaluator: Evaluator = undefined;
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20 });
    defer evaluator.deinit(std.testing.allocator);
    inline for (first, second) |First, Second| {
        try expect_string(@typeName(First), @typeName(Second));
        try evaluator.define_type(First);
        try std.testing.expectError(error.Failed, evaluator.define_type(Second));
    }
}
