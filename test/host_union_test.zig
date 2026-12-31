//! Tests of the tagged unions of a host: which variant a value fills, and where a wrong value fails.
const std = @import("std");
const alondra = @import("alondra");

const Evaluator = alondra.Evaluator;
const expect_equal = std.testing.expectEqual;
const expect_string = std.testing.expectEqualStrings;

const Command = union(enum) { text: []const u8, list: []const []const u8 };

const Scheme = enum { http, https };

const Setting = union(enum) { switched: bool, count: u8, scheme: Scheme };

const Script = struct { path: []const u8, command: Command };

const Disk = struct { size: u16 };

const Step = union(enum) { script: Script, disk: Disk, name: []const u8 };

const Target = struct {};

/// More variants than the default quota of Zig for compile-time code allows.
const Large = union(enum) {
    a: struct { x: u8 },
    b: struct { x: u8 },
    c: struct { x: u8 },
    d: struct { x: u8 },
    e: struct { x: u8 },
    f: struct { x: u8 },
    g: struct { x: u8 },
    h: struct { x: u8 },
    i: struct { x: u8 },
    j: struct { x: u8 },
    k: struct { x: u8 },
    l: struct { x: u8 },
    m: Disk,
    target: alondra.Handle(Target),
    setting: Setting,
    sizes: alondra.Dict([]const u8, u16),
};

const Tree = struct { child: union(enum) { leaf: []const u8, trees: []const Tree } };

const Job = struct {
    command: Command = .{ .text = "" },
    commands: []const Command = &.{},
    last: ?Command = null,
    named: alondra.Dict([]const u8, Command) = .{ .entries = &.{} },
    setting: Setting = .{ .switched = false },
    amount: union(enum) { switched: bool, number: f64 } = .{ .switched = false },
    step: Step = .{ .name = "" },
    tree: ?Tree = null,
    large: Large = .{ .setting = .{ .switched = false } },
};

const Host = struct {
    job: Job = .{},

    /// Returns the command, so that a file can read what the host writes.
    fn add(host: *Host, _: *Evaluator, job: Job) alondra.Error!Command {
        host.job = job;
        return job.command;
    }
};

fn start(evaluator: *Evaluator, host: *Host, types: alondra.Dialect.Types) !void {
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = types } });
    errdefer evaluator.deinit(std.testing.allocator);
    inline for (.{ Command, Script, Disk, Tree }) |Type| try evaluator.define_type(Type);
    try evaluator.define_function("job", host, Host.add);
}

test "the type of a value selects the variant" {
    inline for (.{ .none, .required }) |types| {
        var evaluator: Evaluator = undefined;
        var host: Host = .{};
        try start(&evaluator, &host, types);
        defer evaluator.deinit(std.testing.allocator);
        const module = try evaluator.evaluate("test.star",
            \\script = Script(path = "/a", command = ["run", "a"])
            \\kept = script.command
            \\result = job(command = ["ls", "-l"], commands = ["ls", ["ls", "-a"], []], last = "exit",
            \\    named = {"a": "ls", "b": ["ls"]}, setting = 3, amount = 2, step = script,
            \\    tree = Tree(child = [Tree(child = "a")]))
        );
        const job = host.job;
        try expect_string("-l", job.command.list[1]);
        try expect_string("ls", job.commands[0].text);
        try expect_string("-a", job.commands[1].list[1]);
        try expect_equal(@as(usize, 0), job.commands[2].list.len);
        try expect_string("exit", job.last.?.text);
        try expect_string("ls", job.named.entries[0].value.text);
        try expect_string("ls", job.named.entries[1].value.list[0]);
        try expect_equal(Setting{ .count = 3 }, job.setting);
        try expect_equal(@as(f64, 2), job.amount.number);
        try expect_string("a", job.step.script.command.list[1]);
        try expect_string("a", job.tree.?.child.trees[0].child.leaf);
        try expect_equal(.list, module.get("kept").?.kind());
        try expect_equal(.list, module.get("result").?.kind());
    }
}

test "a bool, an integer and an enum are different variants" {
    var evaluator: Evaluator = undefined;
    var host: Host = .{};
    try start(&evaluator, &host, .required);
    defer evaluator.deinit(std.testing.allocator);
    _ = try evaluator.evaluate("test.star", "job(setting = True, amount = True, step = Disk(size = 1), last = None)\n");
    try expect_equal(Setting{ .switched = true }, host.job.setting);
    try expect_equal(true, host.job.amount.switched);
    try expect_equal(@as(u16, 1), host.job.step.disk.size);
    try expect_equal(null, host.job.last);
    _ = try evaluator.evaluate("other.star", "job(setting = \"https\", amount = 1.5, step = \"a\")\n");
    try expect_equal(Setting{ .scheme = .https }, host.job.setting);
    try expect_equal(@as(f64, 1.5), host.job.amount.number);
    try expect_string("a", host.job.step.name);
}

test "a handle, a dict and a union are variants" {
    var evaluator: Evaluator = undefined;
    var host: Host = .{};
    try start(&evaluator, &host, .none);
    defer evaluator.deinit(std.testing.allocator);
    const target: alondra.Handle(Target) = .{ .index = 7 };
    const source = "def main(target):\n    job(large = target)\n";
    _ = try evaluator.evaluate_and_call("target.star", source, "main", .{ .target = target });
    try expect_equal(@as(u32, 7), host.job.large.target.index);
    _ = try evaluator.evaluate("sizes.star", "job(large = {\"a\": 3})\n");
    try expect_equal(@as(u16, 3), host.job.large.sizes.entries[0].value);
    _ = try evaluator.evaluate("setting.star", "job(large = \"http\")\n");
    try expect_equal(Setting{ .scheme = .http }, host.job.large.setting);
    _ = try evaluator.evaluate("disk.star", "job(large = Disk(size = 9))\n");
    try expect_equal(@as(u16, 9), host.job.large.m.size);
}

test "a value that holds itself through a union does not reach the host" {
    var evaluator: Evaluator = undefined;
    var host: Host = .{};
    try start(&evaluator, &host, .none);
    defer evaluator.deinit(std.testing.allocator);
    const cycle = "nodes = []\ntree = Tree(child = nodes)\ntree.child.append(tree)\njob(tree = tree)\n";
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", cycle));
    try expect_string("a value of the host nests more than 128 deep", evaluator.failure.message());
}

test "a union adds nothing to the depth of a value" {
    var evaluator: Evaluator = undefined;
    var host: Host = .{};
    try start(&evaluator, &host, .none);
    defer evaluator.deinit(std.testing.allocator);
    // Each tree is a struct and a list, so 50 of them are 100 deep.
    _ = try evaluator.evaluate("test.star",
        \\def nest():
        \\    tree = Tree(child = "a")
        \\    for _ in range(50):
        \\        tree = Tree(child = [tree])
        \\    return tree
        \\job(tree = nest())
    );
    try expect_equal(@as(usize, 1), host.job.tree.?.child.trees.len);
}

test "an annotation uses the name of a union" {
    var evaluator: Evaluator = undefined;
    var host: Host = .{};
    try start(&evaluator, &host, .required);
    defer evaluator.deinit(std.testing.allocator);
    _ = try evaluator.evaluate("test.star",
        \\def add(command: Command, last: Command | None, same: str | list[str]) -> Command:
        \\    return job(command = command, last = last, commands = [same])
        \\result: str | list[str] = add("ls", None, ["ls"])
    );
    try expect_string("ls", host.job.command.text);
}

test "a host gives a union to a function of a file" {
    var evaluator: Evaluator = undefined;
    var host: Host = .{};
    try start(&evaluator, &host, .required);
    defer evaluator.deinit(std.testing.allocator);
    const source = "def main(commands: list[str | list[str]]) -> list[str | list[str]]:\n    return commands\n";
    const commands: []const Command = &.{ .{ .text = "ls" }, .{ .list = &.{ "ls", "-a" } } };
    const result = try evaluator.evaluate_and_call("test.star", source, "main", .{ .commands = commands });
    try expect_string("[\"ls\", [\"ls\", \"-a\"]]", try evaluator.representation_of(result));
}

const Case = struct {
    source: []const u8,
    /// The message of the checker, before the file runs.
    checked: []const u8,
    /// The text that the checker points to.
    place: []const u8,
    /// The message of the call, without the checker.
    called: []const u8,
};

const cases = [_]Case{
    .{
        .source = "job(command = 17)\n",
        .checked = "job: for parameter command: got int, want str | list[str]",
        .place = "17",
        .called = "job: for parameter command: got int, want str | list[str]",
    },
    .{
        .source = "job(last = 17)\n",
        .checked = "job: for parameter last: got int, want str | list[str] | None",
        .place = "17",
        .called = "job: for parameter last: got int, want str | list[str]",
    },
    .{
        .source = "job(command = [\"ls\", 17])\n",
        .checked = "an element: got int, want str",
        .place = "17",
        .called = "job: for parameter command[1]: got int, want str",
    },
    .{
        .source = "job(commands = [\"ls\", 17])\n",
        .checked = "an element: got int, want str | list[str]",
        .place = "17",
        .called = "job: for parameter commands[1]: got int, want str | list[str]",
    },
    .{
        .source = "job(commands = [\"ls\", [\"ls\", 17]])\n",
        .checked = "an element: got int, want str",
        .place = "17",
        .called = "job: for parameter commands[1][1]: got int, want str",
    },
    .{
        .source = "job(named = {\"a\": 17})\n",
        .checked = "a value: got int, want str | list[str]",
        .place = "17",
        .called = "job: for parameter named.a: got int, want str | list[str]",
    },
    .{
        .source = "Script(path = \"/a\", command = 17)\n",
        .checked = "Script: for parameter command: got int, want str | list[str]",
        .place = "17",
        .called = "Script: for parameter command: got int, want str | list[str]",
    },
    .{
        .source = "job(setting = \"htps\")\n",
        .checked = "\"htps\" is not a Scheme (did you mean \"https\"?)",
        .place = "\"htps\"",
        .called = "job: for parameter setting: \"htps\" is not a Scheme (did you mean \"https\"?)",
    },
    .{
        .source = "job(setting = \"ftp\")\n",
        .checked = "\"ftp\" is not a Scheme, want \"http\" or \"https\"",
        .place = "\"ftp\"",
        .called = "job: for parameter setting: \"ftp\" is not a Scheme, want \"http\" or \"https\"",
    },
    .{
        .source = "job(setting = 1.5)\n",
        .checked = "job: for parameter setting: got float, want bool | int | Scheme",
        .place = "1.5",
        .called = "job: for parameter setting: got float, want bool | int | Scheme",
    },
    .{
        .source = "job(step = Tree(child = \"a\"))\n",
        .checked = "job: for parameter step: got Tree, want Script | Disk | str",
        .place = "(child",
        .called = "job: for parameter step: got Tree, want Script | Disk | str",
    },
};

test "the checker points to a wrong value in a union" {
    for (cases) |case| {
        var evaluator: Evaluator = undefined;
        var host: Host = .{};
        try start(&evaluator, &host, .optional);
        defer evaluator.deinit(std.testing.allocator);
        try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", case.source));
        try expect_equal(.type, evaluator.failure.kind);
        const errors = evaluator.failure.type_errors;
        try expect_equal(@as(usize, 1), errors.len);
        try expect_string(case.checked, errors[0].message);
        try expect_equal(std.mem.find(u8, case.source, case.place).? + 1, errors[0].position.column);
    }
}

test "a call refuses the same values as the checker" {
    for (cases) |case| try expect_call_fails(case.source, case.called);
    try expect_call_fails("job(setting = 256)\n", "job: for parameter setting: 256 is not between 0 and 255");
    try expect_call_fails("job(command = (\"ls\",))\n", "job: for parameter command: got tuple, want str | list[str]");
}

fn expect_call_fails(source: []const u8, message: []const u8) !void {
    var evaluator: Evaluator = undefined;
    var host: Host = .{};
    try start(&evaluator, &host, .none);
    defer evaluator.deinit(std.testing.allocator);
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
    try expect_string(message, evaluator.failure.message());
}
