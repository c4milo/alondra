//! Tests of the modules of a host: their types in calls, in annotations and in failures.
const std = @import("std");
const alondra = @import("alondra");

const Evaluator = alondra.Evaluator;
const expect_string = std.testing.expectEqualStrings;

const machine = struct {
    const Shell = enum {
        bash,
        zsh,

        pub const starlark_module = "machine";
    };

    const Command = union(enum) {
        text: []const u8,
        list: []const []const u8,

        pub const starlark_module = "machine";
    };

    const User = struct {
        name: []const u8,
        shell: Shell = .bash,
        login: ?Command = null,

        pub const starlark_module = "machine";
    };

    const Disk = struct {
        size: u32,

        pub const starlark_module = "machine";
    };
};

/// Has the same name as a type of the module.
const User = struct { id: u32 };

const types = .{ machine.Shell, machine.Command, machine.User, alondra.Handle(machine.Disk) };

const Host = struct {
    user: machine.User = .{ .name = "" },

    const Parameters = struct { user: machine.User };

    fn add(host: *Host, _: *Evaluator, parameters: Parameters) alondra.Error!alondra.Handle(machine.Disk) {
        host.user = parameters.user;
        return .{ .index = 7 };
    }
};

fn start(evaluator: *Evaluator, host: *Host, wanted: alondra.Dialect.Types) !void {
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = wanted } });
    errdefer evaluator.deinit(std.testing.allocator);
    try evaluator.define_module("machine", types);
    try evaluator.define_type(User);
    try evaluator.define_function("add", host, Host.add);
}

test "a file uses the types of a module beside a global type of the same name" {
    var evaluator: Evaluator = undefined;
    var host: Host = .{};
    try start(&evaluator, &host, .required);
    defer evaluator.deinit(std.testing.allocator);
    const module = try evaluator.evaluate("test.star",
        \\def create(name: str, shell: machine.Shell, login: machine.Command | None) -> machine.User:
        \\    return machine.User(name = name, shell = shell, login = login)
        \\
        \\disk: machine.Disk = add(user = create("ana", "zsh", ["tmux", "attach"]))
        \\users: list[machine.User] = [create("bo", "bash", None)]
        \\other: User = User(id = 3)
        \\names = [type(users[0]), type(other), type(disk), type(machine)]
        \\shown = str(users[0])
    );
    try expect_string("ana", host.user.name);
    try std.testing.expectEqual(machine.Shell.zsh, host.user.shell);
    try expect_string("attach", host.user.login.?.list[1]);
    const names = module.get("names").?.as(alondra.object.List).?;
    for (names.slice(), [_][]const u8{ "machine.User", "User", "machine.Disk", "module" }) |name, wanted| try expect_string(wanted, name.text().?);
    try expect_string("machine.User(login = None, name = \"bo\", shell = \"bash\")", module.get("shown").?.text().?);
}

fn expect_failure(wanted: alondra.Dialect.Types, source: []const u8, message: []const u8) !void {
    var evaluator: Evaluator = undefined;
    var host: Host = .{};
    try start(&evaluator, &host, wanted);
    defer evaluator.deinit(std.testing.allocator);
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
    try expect_string(message, evaluator.failure.message());
}

test "a mistake with a module has a name that the file can use" {
    const cases = [_]struct { []const u8, []const u8 }{
        .{ "machine.User(nam = \"a\")\n", "User: unexpected keyword argument nam (did you mean name?)" },
        .{ "machine.User(name = 1)\n", "User: for parameter name: got int, want str" },
        .{ "machine.Usr(name = \"a\")\n", "module has no .Usr field or method (did you mean .User?)" },
        .{ "machine.User(name = \"a\", shell = \"zs\")\n", "\"zs\" is not a machine.Shell (did you mean \"zsh\"?)" },
        .{ "add(user = User(id = 1))\n", "add: for parameter user: got User, want machine.User" },
        .{ "x: User = machine.User(name = \"a\")\n", "x: got machine.User, want User" },
        .{ "x: machine.Usr = 1\n", "unknown type: machine.Usr (did you mean machine.User?)" },
        .{ "x: other.Thing = 1\n", "unknown type: other.Thing" },
        .{ "x: machine = 1\n", "unknown type: machine" },
        .{ "x: machine.User[int] = 1\n", "machine.User has no type parameters" },
        .{ "x: str.User = 1\n", "unknown type: str.User" },
        .{ "machine.Disk(size = 1)\n", "module has no .Disk field or method" },
    };
    for (cases) |case| try expect_failure(.required, case[0], case[1]);
    // The same words without the checker.
    try expect_failure(.none, "machine.User(name = 1)\n", "User: for parameter name: got int, want str");
    try expect_failure(.none, "add(user = User(id = 1))\n", "add: for parameter user: got User, want machine.User");
}

/// Together, the functions of these structs have more parts than the checker follows in a struct that it inferred.
const wide = struct {
    const A = struct {
        name: []const u8 = "",
        n0: ?alondra.Dict([]const u8, []const []const u8) = null,
        n1: ?alondra.Dict([]const u8, []const []const u8) = null,
        n2: ?alondra.Dict([]const u8, []const []const u8) = null,
        n3: ?alondra.Dict([]const u8, []const []const u8) = null,
        n4: ?alondra.Dict([]const u8, []const []const u8) = null,
        n5: ?alondra.Dict([]const u8, []const []const u8) = null,
        n6: ?alondra.Dict([]const u8, []const []const u8) = null,
        n7: ?alondra.Dict([]const u8, []const []const u8) = null,
        n8: ?alondra.Dict([]const u8, []const []const u8) = null,
        n9: ?alondra.Dict([]const u8, []const []const u8) = null,
        n10: ?alondra.Dict([]const u8, []const []const u8) = null,
        n11: ?alondra.Dict([]const u8, []const []const u8) = null,

        pub const starlark_module = "wide";
    };
    const B = struct {
        name: []const u8 = "",
        n0: ?alondra.Dict([]const u8, []const []const u8) = null,
        n1: ?alondra.Dict([]const u8, []const []const u8) = null,
        n2: ?alondra.Dict([]const u8, []const []const u8) = null,
        n3: ?alondra.Dict([]const u8, []const []const u8) = null,
        n4: ?alondra.Dict([]const u8, []const []const u8) = null,
        n5: ?alondra.Dict([]const u8, []const []const u8) = null,
        n6: ?alondra.Dict([]const u8, []const []const u8) = null,
        n7: ?alondra.Dict([]const u8, []const []const u8) = null,
        n8: ?alondra.Dict([]const u8, []const []const u8) = null,
        n9: ?alondra.Dict([]const u8, []const []const u8) = null,
        n10: ?alondra.Dict([]const u8, []const []const u8) = null,
        n11: ?alondra.Dict([]const u8, []const []const u8) = null,

        pub const starlark_module = "wide";
    };
    const C = struct {
        name: []const u8 = "",
        n0: ?alondra.Dict([]const u8, []const []const u8) = null,
        n1: ?alondra.Dict([]const u8, []const []const u8) = null,
        n2: ?alondra.Dict([]const u8, []const []const u8) = null,
        n3: ?alondra.Dict([]const u8, []const []const u8) = null,
        n4: ?alondra.Dict([]const u8, []const []const u8) = null,
        n5: ?alondra.Dict([]const u8, []const []const u8) = null,
        n6: ?alondra.Dict([]const u8, []const []const u8) = null,
        n7: ?alondra.Dict([]const u8, []const []const u8) = null,
        n8: ?alondra.Dict([]const u8, []const []const u8) = null,
        n9: ?alondra.Dict([]const u8, []const []const u8) = null,
        n10: ?alondra.Dict([]const u8, []const []const u8) = null,
        n11: ?alondra.Dict([]const u8, []const []const u8) = null,

        pub const starlark_module = "wide";
    };
    const D = struct {
        name: []const u8 = "",
        n0: ?alondra.Dict([]const u8, []const []const u8) = null,
        n1: ?alondra.Dict([]const u8, []const []const u8) = null,
        n2: ?alondra.Dict([]const u8, []const []const u8) = null,
        n3: ?alondra.Dict([]const u8, []const []const u8) = null,
        n4: ?alondra.Dict([]const u8, []const []const u8) = null,
        n5: ?alondra.Dict([]const u8, []const []const u8) = null,
        n6: ?alondra.Dict([]const u8, []const []const u8) = null,
        n7: ?alondra.Dict([]const u8, []const []const u8) = null,
        n8: ?alondra.Dict([]const u8, []const []const u8) = null,
        n9: ?alondra.Dict([]const u8, []const []const u8) = null,
        n10: ?alondra.Dict([]const u8, []const []const u8) = null,
        n11: ?alondra.Dict([]const u8, []const []const u8) = null,

        pub const starlark_module = "wide";
    };
    const E = struct {
        name: []const u8 = "",
        n0: ?alondra.Dict([]const u8, []const []const u8) = null,
        n1: ?alondra.Dict([]const u8, []const []const u8) = null,
        n2: ?alondra.Dict([]const u8, []const []const u8) = null,
        n3: ?alondra.Dict([]const u8, []const []const u8) = null,
        n4: ?alondra.Dict([]const u8, []const []const u8) = null,
        n5: ?alondra.Dict([]const u8, []const []const u8) = null,
        n6: ?alondra.Dict([]const u8, []const []const u8) = null,
        n7: ?alondra.Dict([]const u8, []const []const u8) = null,
        n8: ?alondra.Dict([]const u8, []const []const u8) = null,
        n9: ?alondra.Dict([]const u8, []const []const u8) = null,
        n10: ?alondra.Dict([]const u8, []const []const u8) = null,
        n11: ?alondra.Dict([]const u8, []const []const u8) = null,

        pub const starlark_module = "wide";
    };
    const F = struct {
        name: []const u8 = "",
        n0: ?alondra.Dict([]const u8, []const []const u8) = null,
        n1: ?alondra.Dict([]const u8, []const []const u8) = null,
        n2: ?alondra.Dict([]const u8, []const []const u8) = null,
        n3: ?alondra.Dict([]const u8, []const []const u8) = null,
        n4: ?alondra.Dict([]const u8, []const []const u8) = null,
        n5: ?alondra.Dict([]const u8, []const []const u8) = null,
        n6: ?alondra.Dict([]const u8, []const []const u8) = null,
        n7: ?alondra.Dict([]const u8, []const []const u8) = null,
        n8: ?alondra.Dict([]const u8, []const []const u8) = null,
        n9: ?alondra.Dict([]const u8, []const []const u8) = null,
        n10: ?alondra.Dict([]const u8, []const []const u8) = null,
        n11: ?alondra.Dict([]const u8, []const []const u8) = null,

        pub const starlark_module = "wide";
    };
    const G = struct {
        name: []const u8 = "",
        n0: ?alondra.Dict([]const u8, []const []const u8) = null,
        n1: ?alondra.Dict([]const u8, []const []const u8) = null,
        n2: ?alondra.Dict([]const u8, []const []const u8) = null,
        n3: ?alondra.Dict([]const u8, []const []const u8) = null,
        n4: ?alondra.Dict([]const u8, []const []const u8) = null,
        n5: ?alondra.Dict([]const u8, []const []const u8) = null,
        n6: ?alondra.Dict([]const u8, []const []const u8) = null,
        n7: ?alondra.Dict([]const u8, []const []const u8) = null,
        n8: ?alondra.Dict([]const u8, []const []const u8) = null,
        n9: ?alondra.Dict([]const u8, []const []const u8) = null,
        n10: ?alondra.Dict([]const u8, []const []const u8) = null,
        n11: ?alondra.Dict([]const u8, []const []const u8) = null,

        pub const starlark_module = "wide";
    };
    const H = struct {
        name: []const u8 = "",
        n0: ?alondra.Dict([]const u8, []const []const u8) = null,
        n1: ?alondra.Dict([]const u8, []const []const u8) = null,
        n2: ?alondra.Dict([]const u8, []const []const u8) = null,
        n3: ?alondra.Dict([]const u8, []const []const u8) = null,
        n4: ?alondra.Dict([]const u8, []const []const u8) = null,
        n5: ?alondra.Dict([]const u8, []const []const u8) = null,
        n6: ?alondra.Dict([]const u8, []const []const u8) = null,
        n7: ?alondra.Dict([]const u8, []const []const u8) = null,
        n8: ?alondra.Dict([]const u8, []const []const u8) = null,
        n9: ?alondra.Dict([]const u8, []const []const u8) = null,
        n10: ?alondra.Dict([]const u8, []const []const u8) = null,
        n11: ?alondra.Dict([]const u8, []const []const u8) = null,

        pub const starlark_module = "wide";
    };
};

test "the checker knows every function of a large module" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = .required } });
    defer evaluator.deinit(std.testing.allocator);
    try evaluator.define_module("wide", .{ wide.A, wide.B, wide.C, wide.D, wide.E, wide.F, wide.G, wide.H });
    // The checker stops the file before `fail` can run.
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", "fail(\"ran\")\nwide.H(name = 1)\n"));
    try expect_string("H: for parameter name: got int, want str", evaluator.failure.message());
}

test "two types of one module cannot share a name" {
    const First = struct {
        const Item = struct {
            size: u32,

            pub const starlark_module = "store";
        };
    };
    const Second = struct {
        const Item = struct {
            name: []const u8,

            pub const starlark_module = "store";
        };
    };
    var evaluator: Evaluator = undefined;
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20 });
    defer evaluator.deinit(std.testing.allocator);
    try std.testing.expectError(error.Failed, evaluator.define_module("store", .{ First.Item, Second.Item }));
    try expect_string("define_module: store.Item is already the name of another type", evaluator.failure.message());
}
