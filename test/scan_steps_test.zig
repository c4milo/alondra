//! Tests of the steps that an operation takes for the entries of a dict or a set, the arguments of a call, and the
//! conversions of a format. The keys are ordinary, so the hash table takes no steps of its own.
const std = @import("std");
const alondra = @import("alondra");

const Evaluator = alondra.Evaluator;
const expect = std.testing.expect;
const gpa = std.testing.allocator;

const List = struct { items: []const i64 };
const Dict = struct { entries: alondra.Dict(i64, i64) };

fn read_list(context: *const void, evaluator: *Evaluator, parameters: List) alondra.Error!void {
    _ = .{ context, evaluator, parameters };
}

fn read_dict(context: *const void, evaluator: *Evaluator, parameters: Dict) alondra.Error!void {
    _ = .{ context, evaluator, parameters };
}

/// Runs the setup and then the operation, and returns the steps that both took.
fn run(setup: []const u8, operation: []const u8, steps_max: u64) !u64 {
    const source = try std.mem.concat(gpa, u8, &.{ setup, operation });
    defer gpa.free(source);
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 8 << 20, .steps_max = steps_max });
    defer evaluator.deinit(gpa);
    try evaluator.define_function("read_list", &{}, read_list);
    try evaluator.define_function("read_dict", &{}, read_dict);
    _ = evaluator.evaluate("test.star", source) catch |err| {
        try expect(evaluator.failure.kind == .step_limit);
        return err;
    };
    return steps_max - evaluator.steps_left;
}

/// The operation takes exactly `steps` more than its setup alone.
const Case = struct { setup: []const u8, operation: []const u8, steps: u64 };

fn expect_steps(cases: []const Case) !void {
    for (cases) |case| {
        const before = try run(case.setup, "", 1_000_000);
        errdefer std.debug.print("{s}", .{case.operation});
        try std.testing.expectError(error.Failed, run(case.setup, case.operation, before + case.steps - 1));
        try std.testing.expectEqual(before + case.steps, try run(case.setup, case.operation, before + case.steps));
    }
}

const set = "s = set(range(1000))\n";
const dict = "d = {i: i for i in range(1000)}\n";
const names = "d = {str(i): i for i in range(1000)}\ndef f(**named): pass\n";

test "an operation takes a step for each element" {
    try expect_steps(&.{
        .{ .setup = set, .operation = "x = s.issubset(s)\n", .steps = 1001 },
        .{ .setup = set, .operation = "x = s.union()\n", .steps = 1001 },
        .{ .setup = set, .operation = "x = s & s\n", .steps = 1000 },
        .{ .setup = set, .operation = "x = s - s\n", .steps = 1000 },
        .{ .setup = set, .operation = "x = s | s\n", .steps = 2000 },
        .{ .setup = set, .operation = "x = s ^ s\n", .steps = 2000 },
        .{ .setup = dict, .operation = "x = d.keys()\n", .steps = 1001 },
        .{ .setup = dict, .operation = "x = d.values()\n", .steps = 1001 },
        .{ .setup = dict, .operation = "x = d.items()\n", .steps = 1001 },
        .{ .setup = names, .operation = "x = f(**d)\n", .steps = 1001 },
        .{ .setup = names, .operation = "x = dict(**d)\n", .steps = 1001 },
        .{ .setup = names ++ "e = {}\n", .operation = "x = e.update(**d)\n", .steps = 1001 },
        .{ .setup = "d = {\"a\": \"\"}\nt = \"%(a)s\" * 1000\n", .operation = "x = t % d\n", .steps = 1000 },
        .{ .setup = "a = (\"\",) * 1000\nt = \"%s%%\" * 1000\n", .operation = "x = t % a\n", .steps = 1000 },
        .{ .setup = "a = list(range(1000))\n", .operation = "read_list(items = a)\n", .steps = 1001 },
        .{ .setup = dict, .operation = "read_dict(entries = d)\n", .steps = 1001 },
    });
}

const removed_dict = "d = {i: i for i in range(8001)}\nt = [d.pop(i) for i in range(8000)]\ne = {8000: 8000}\n";
const removed_set = "s = set(range(8001))\nt = [s.remove(i) for i in range(8000)]\ne = set([8000])\n";
const removed_names = "d = {str(i): i for i in range(8001)}\nt = [d.pop(str(i)) for i in range(8000)]\ndef f(**named): pass\n";
/// The one element is the first, and the removed entries follow it.
const removed_last = "d = {i: i for i in range(8001)}\nt = [d.pop(i) for i in range(1, 8001)]\n";

test "an operation takes a step for eight removed entries" {
    try expect_steps(&.{
        .{ .setup = removed_dict, .operation = "x = any(d)\n", .steps = 1002 },
        .{ .setup = removed_dict, .operation = "x = [k for k in d]\n", .steps = 1001 },
        .{ .setup = removed_last, .operation = "x = [k for k in d]\n", .steps = 1001 },
        .{ .setup = removed_set, .operation = "x = [k for k in s]\n", .steps = 1001 },
        .{ .setup = removed_dict, .operation = "[x] = d\n", .steps = 1000 },
        .{ .setup = removed_dict, .operation = "x = zip(d)\n", .steps = 1002 },
        .{ .setup = removed_dict, .operation = "x = e.update(d)\n", .steps = 1002 },
        .{ .setup = removed_dict, .operation = "x = d == e\n", .steps = 1001 },
        .{ .setup = removed_dict, .operation = "x = d.keys()\n", .steps = 1002 },
        .{ .setup = removed_dict, .operation = "x = repr(d)\n", .steps = 1002 },
        .{ .setup = removed_dict, .operation = "read_dict(entries = d)\n", .steps = 1002 },
        .{ .setup = removed_names, .operation = "x = f(**d)\n", .steps = 1002 },
        .{ .setup = removed_set, .operation = "x = s == e\n", .steps = 1001 },
        .{ .setup = removed_set, .operation = "x = s.issubset(e)\n", .steps = 1002 },
        .{ .setup = removed_set, .operation = "x = s & e\n", .steps = 1001 },
        .{ .setup = removed_set, .operation = "x = s.union()\n", .steps = 1002 },
        .{ .setup = removed_set, .operation = "x = repr(s)\n", .steps = 1002 },
    });
}

test "a table without removed entries takes no other steps" {
    try expect_steps(&.{
        .{ .setup = dict, .operation = "x = [k for k in d]\n", .steps = 1000 },
        .{ .setup = dict, .operation = "x = d == dict(d)\n", .steps = 2001 },
        .{ .setup = set, .operation = "x = s == set(s)\n", .steps = 2002 },
        .{ .setup = dict, .operation = "x = repr(d)\n", .steps = 1001 },
    });
}

test "a call whose arguments take the last steps fails at the limit" {
    const setup = "d = {str(i): i for i in range(20)}\ndef f(**named): pass\n";
    const before = try run(setup, "", 1_000);
    for (0..21) |steps| {
        try std.testing.expectError(error.Failed, run(setup, "f(**d)\n", before + steps));
    }
    try std.testing.expectEqual(before + 21, try run(setup, "f(**d)\n", before + 21));
}
