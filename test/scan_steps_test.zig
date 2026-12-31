//! Tests of the steps that an operation takes for the entries of a dict or a set, the arguments of a call, the fields
//! of a struct, the conversions and fields of a format, and the limbs of large integers. The keys are ordinary, so the
//! hash table takes no steps of its own.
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
    try evaluator.define("struct", alondra.struct_constructor());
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
        .{ .setup = "t = \"{0}{{\" * 1000\n", .operation = "x = t.format(\"\")\n", .steps = 1001 },
        .{ .setup = "t = \"{}\" * 1000\na = [\"\"] * 1000\n", .operation = "x = t.format(*a)\n", .steps = 2002 },
        .{ .setup = "t = \"{a}\" * 1000\n", .operation = "x = t.format(a = \"\")\n", .steps = 2001 },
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

const eight = "a0 = 0, a1 = 0, a2 = 0, a3 = 0, a4 = 0, a5 = 0, a6 = 0, a7 = 0";
const options = "def f(" ++ eight ++ ", **named): pass\n";
const forty = names: {
    @setEvalBranchQuota(20_000);
    var text: []const u8 = "";
    for (0..40) |index| text = text ++ std.fmt.comptimePrint("p{d}, ", .{index});
    break :names text;
};
/// Each value is a dict with this number of names that are not parameters of `f`.
const other_names = "d32, d33, d100 = [{\"b%d\" % i: i for i in range(n)} for n in (32, 33, 100)]\n";
/// Each name has 128 bytes, as the parameter has, and differs from it in the last byte.
const long = "a" ** 127;
const long_names = "d = {\"a\" * 127 + c: 0 for c in \"zyx\".elems()}\n";

test "a call takes a step for eight comparisons of a name with a parameter, after the first 256" {
    try expect_steps(&.{
        // These calls need fewer than 256 comparisons.
        .{ .setup = options, .operation = "f(" ++ eight ++ ")\n", .steps = 1 },
        .{ .setup = options, .operation = "f(b = 0, c = 0, d = 0)\n", .steps = 1 },
        .{ .setup = options ++ other_names, .operation = "f(**d32)\n", .steps = 1 + 32 },
        .{ .setup = options ++ other_names, .operation = "f(**d33)\n", .steps = 1 + 33 + 1 },
        .{ .setup = options ++ other_names, .operation = "f(**d100)\n", .steps = 1 + 100 + (800 - 256) / 8 },
        // The comparisons that are too few for a step count with those of the next name.
        .{ .setup = "def f(a = 0, b = 0, c = 0, **named): pass\nd = {str(i): i for i in range(200)}\n", .operation = "f(**d)\n", .steps = 1 + 200 + (600 - 256) / 8 },
        // The file makes the name of each parameter, and the search ends there: 1 + 2 + ... + 40 comparisons.
        .{ .setup = "def f(" ++ forty ++ "): pass\nd = {\"p%d\" % i: i for i in range(40)}\n", .operation = "f(**d)\n", .steps = 1 + 40 + (820 - 256) / 8 },
        // Three texts of 128 bytes are compared with one parameter that has their length.
        .{ .setup = "def f(" ++ long ++ "w = 0, b = 0, **named): pass\n" ++ long_names, .operation = "f(**d)\n", .steps = 1 + 3 + 3 * 2 },
    });
}

test "a long field of a format takes a step for 64 bytes" {
    try expect_steps(&.{
        .{ .setup = "t = \"{\" + \"0\" * 128 + \"}\"\n", .operation = "x = t.format(\"\")\n", .steps = 1 + 1 + 2 },
        // The search for the name reads the field, two names and the 128 bytes of each.
        .{
            .setup = "t = \"{\" + \"a\" * 128 + \"}\"\nd = {\"a\" * 127 + \"b\": \"\", \"a\" * 128: \"\"}\n",
            .operation = "x = t.format(**d)\n",
            .steps = 1 + 2 + 1 + 2 + 2 + 2 * 2,
        },
    });
}

/// The names have 1,025 bytes and differ in the last one. Two texts share two blocks of 512 bytes, of 8 steps each.
const long_fields = "d = {\"a\" * 1024 + c: 0 for c in \"xyz\".elems()}\nz = \"a\" * 1024 + \"z\"\n";

test "a struct takes steps for the fields that it sorts and for the long names that it compares" {
    try expect_steps(&.{
        .{ .operation = "s = struct()\n", .setup = "", .steps = 1 },
        .{ .operation = "s = struct(c = 0, a = 0, b = 0)\n", .setup = "", .steps = 1 + 3 },
        // The sort reads the 1,000 fields once, and again in each of its 7 merges.
        .{ .setup = names, .operation = "s = struct(**d)\n", .steps = 1 + 1000 + 8 * 1000 },
        // The names are in order, so the sort compares each with the one before it.
        .{ .setup = long_fields, .operation = "s = struct(**d)\n", .steps = 1 + 3 + 3 + 2 * 16 },
        // The search compares the name with that of the second field and then with that of the third.
        .{ .setup = long_fields ++ "s = struct(**d)\n", .operation = "x = getattr(s, z)\n", .steps = 1 + 2 * 16 },
        .{ .setup = "s = struct(a = 0, b = 0)\n", .operation = "x = s.b\n", .steps = 0 },
    });
}

test "a file reads each field of a struct with few fields and of one with many" {
    const source =
        \\def check(n):
        \\    s = struct(**{"f%d" % i: i for i in range(n)})
        \\    wrong = [i for i in range(n) if getattr(s, "f%d" % i) != i]
        \\    return wrong == [] and not hasattr(s, "f") and not hasattr(s, "f%d" % n) and s.f0 == 0 and s.f9 == 9
        \\x = [None for n in (10, 64, 65, 1000) if not check(n)]
        \\x == [] or fail(x)
        \\
    ;
    _ = try run("", source, 1_000_000);
}

/// `a` has 100 limbs of 64 bits, `b` has 50, and `c` has 7.
const integers = "t = \"f\" * 1600\na = int(t, 16)\nb = int(t[:800], 16)\nc = int(t[:112], 16)\n";

test "an operation on large integers takes a step for 64 limbs or pairs of limbs" {
    try expect_steps(&.{
        // The room for the result has a limb more than the longest operand.
        .{ .setup = integers, .operation = "x = a + b\n", .steps = 1 },
        .{ .setup = integers, .operation = "x = a - a\n", .steps = 1 },
        .{ .setup = integers, .operation = "x = a & b\n", .steps = 1 },
        .{ .setup = integers, .operation = "x = a << 1\n", .steps = 1 },
        .{ .setup = integers, .operation = "x = a >> 1\n", .steps = 1 },
        .{ .setup = integers, .operation = "x = -a\n", .steps = 1 },
        .{ .setup = integers, .operation = "x = a * b\n", .steps = 100 * 50 / 64 + 151 / 64 },
        .{ .setup = integers, .operation = "x = a // b\n", .steps = 51 * 50 / 64 + 102 / 64 },
        .{ .setup = integers, .operation = "x = a % b\n", .steps = 51 * 50 / 64 + 102 / 64 },
        .{ .setup = integers, .operation = "x = b % a\n", .steps = 100 / 64 },
        .{ .setup = integers, .operation = "x = int(t, 16)\n", .steps = 1 + 1600 / 64 + 100 * 100 / 64 },
        // Zeros make a small integer, so only the text counts.
        .{ .setup = "z = \"0\" * 6400\n", .operation = "x = int(z)\n", .steps = 1 + 6400 / 64 },
        .{ .setup = integers, .operation = "x = str(a)\n", .steps = 1 + 100 * 100 / 64 },
        .{ .setup = integers, .operation = "x = c * c // c + c - c % 1000\n", .steps = 0 },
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
