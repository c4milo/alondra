//! Tests of the Zig API: modules, limits, calls in both directions, and failures.
const std = @import("std");
const alondra = @import("alondra");

const Evaluator = alondra.Evaluator;
const Value = alondra.Value;
const expect = std.testing.expect;
const expect_string = std.testing.expectEqualStrings;

const Fixture = struct {
    evaluator: Evaluator = undefined,

    fn init(fixture: *Fixture, options: alondra.Options) !*Evaluator {
        var small = options;
        small.heap_bytes = 1 << 20;
        try fixture.evaluator.init(std.testing.allocator, small);
        return &fixture.evaluator;
    }

    fn deinit(fixture: *Fixture) void {
        fixture.evaluator.deinit(std.testing.allocator);
    }
};

/// Runs the source, which must fail with this message.
fn expect_failure(options: alondra.Options, source: []const u8, message: []const u8) !void {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(options);
    defer fixture.deinit();
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
    try expect_string(message, evaluator.failure.message());
}

test "a host reads the globals of a module and calls its functions" {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.{});
    defer fixture.deinit();
    const module = try evaluator.evaluate("test.star",
        \\def scale(x, by = 3):
        \\    return x * by
        \\answer = scale(14)
        \\_hidden = 1
    );
    try std.testing.expectEqual(@as(i64, 42), module.get("answer").?.small());
    try expect(module.get("missing") == null);
    const result = try evaluator.call(module.get("scale").?, &.{ .from_small(5), .from_small(2) });
    try std.testing.expectEqual(@as(i64, 10), result.small());
}

test "a sort keeps the order of equal elements, also in reverse" {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.{});
    defer fixture.deinit();
    const module = try evaluator.evaluate("test.star",
        \\numbers = [(i * 7919 % 101, i) for i in range(400)]
        \\def first(pair):
        \\    return pair[0]
        \\def name(pair):
        \\    return "key %d" % pair[0]
        \\def is_stable(pairs, key):
        \\    return all([key(a) != key(b) or a[1] < b[1] for a, b in zip(pairs, pairs[1:])])
        \\def is_descending(pairs):
        \\    return all([a[0] >= b[0] for a, b in zip(pairs, pairs[1:])])
        \\ok = [
        \\    is_stable(sorted(numbers, key = first), first),
        \\    is_stable(sorted(numbers, key = first, reverse = True), first),
        \\    is_descending(sorted(numbers, key = first, reverse = True)),
        \\    is_stable(sorted(numbers, key = name), name),
        \\    sorted(numbers) == sorted(sorted(numbers, reverse = True)),
        \\]
    );
    try expect_string("[True, True, True, True, True]", try evaluator.representation_of(module.get("ok").?));
}

fn find_module(_: ?*anyopaque, name: []const u8) ?[]const u8 {
    const modules: std.StaticStringMap([]const u8) = .initComptime(.{
        .{ "zones.star", "zones = [\"a\", \"b\"]\n_private = 1\n" },
        .{ "left.star", "load(\"right.star\", \"right\")\nleft = 1\n" },
        .{ "right.star", "load(\"left.star\", \"left\")\nright = 1\n" },
    });
    return modules.get(name);
}

const with_modules: alondra.Options = .{ .loader = .{ .find = find_module } };

test "a file loads the values of another one, which are frozen" {
    try expect_failure(with_modules, "load(\"zones.star\", all_zones = \"zones\")\nall_zones.append(\"c\")\n", "cannot append to frozen list");
    try expect_failure(with_modules, "load(\"nowhere.star\", \"x\")\n", "cannot load nowhere.star: no such module");
    try expect_failure(with_modules, "load(\"left.star\", \"left\")\n", "cannot load left.star: cycle in load graph");
    try expect_failure(with_modules, "load(\"zones.star\", \"zone\")\n", "load: name zone not found in module zones.star (did you mean zones?)");
    try expect_failure(.{}, "load(\"zones.star\", \"zones\")\n", "load not implemented by this application");
}

fn find_large_module(_: ?*anyopaque, _: []const u8) ?[]const u8 {
    return "x = [" ++ "1, " ** 200_000 ++ "]\n";
}

test "a full heap names the file that filled it" {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.{ .loader = .{ .find = find_large_module } });
    defer fixture.deinit();
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", "load(\"large.star\", \"x\")\n"));
    try expect(evaluator.failure.kind == .heap_full);
    try expect_string("large.star", evaluator.failure.position.file);
}

test "a run ends at the limits of the host" {
    try expect_failure(.{ .steps_max = 100 }, "x = [i for i in range(1000)]\n", "the limit of 100 steps was reached");
    try expect_failure(.{ .steps_max = 100 }, "x = [abs(n) for n in range(60)]\n", "the limit of 100 steps was reached");
    // To read the range and to sort the short runs takes 200 steps. Each of the four merges takes 100 more.
    try expect_failure(.{ .steps_max = 500 }, "x = sorted(range(100))\n", "the limit of 500 steps was reached");
    try expect_failure(.{}, "x = \"abcdefgh\" * 1000000\n", "the heap of 1048576 bytes is full");
    try expect_failure(.{}, "def f(n):\n    return f(n - 1)\nf(3)\n", "function f called recursively");
}

test "the steps have a limit unless the host turns it off" {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.{});
    defer fixture.deinit();
    const loops = "def f():\n    for i in range(1 << 40):\n        pass\nf()\n";
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", loops));
    try expect(evaluator.failure.kind == .step_limit);
    // Without a limit, one operation can still need more steps than a counter holds.
    const huge = "r = range(1 << 61)\nx = zip(r, r, r, r, r, r, r, r, r)\n";
    try expect_failure(.{ .steps_max = null }, huge, "the limit of 18446744073709551615 steps was reached");
}

test "the steps bound the time that one operation takes" {
    const texts = "s = \"a\" * 100000 + \"b\"\nt = \"a\" * 100000 + \"c\"\n";
    const large = "a = 1 << 512\nb = a * a\nc = b * b\nd = c * c\ne = d * d\nn = e * e\n";
    const sources = [_][]const u8{
        texts ++ "x = t in [s] * 1000\n",
        texts ++ "x = [bytes(t)] * 1000 == [bytes(s)] * 1000 or [bytes(t)] in [[bytes(s)]] * 1000\n",
        texts ++ "x = sorted([s, t] * 500)\n",
        texts ++ "x = sorted([(s, 1), (t, 1)] * 500)\n",
        texts ++ "x = {(bytes(s),) * 1000: 1}\n",
        texts ++ "x = s.startswith((t,) * 1000)\n",
        large ++ "x = str([n] * 500)\n",
        large ++ "x = \"%d\" * 500 % ((n,) * 500)\n",
        large ++ "x = (\"{0}\" * 500).format(n)\n",
    };
    for (sources) |source| {
        try expect_failure(.{ .steps_max = 100_000 }, source, "the limit of 100000 steps was reached");
    }
    // These texts differ at once, so their comparisons are cheap.
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.{ .steps_max = 10_000 });
    defer fixture.deinit();
    _ = try evaluator.evaluate("test.star", "x = \"b\" + \"a\" * 100000 in [\"c\" + \"a\" * 100000] * 1000\n");
}

/// Cancels the run that calls it, as another thread could at this moment.
fn cancel_run(evaluator: *Evaluator, arguments: *const alondra.Arguments) alondra.Error!Value {
    _ = arguments;
    evaluator.cancel();
    return .none;
}

test "a cancelled run ends at its next operation" {
    const sources = [_][]const u8{
        "stop()\n",
        "x = [stop() for i in range(3)]\n",
        "x = [n for n in range(1 << 40) if n == 9 and stop()]\n",
        "x = sorted([1, 2], key = lambda x: stop())\n",
    };
    const builtin: alondra.object.Builtin = .init("stop", cancel_run);
    for (sources) |source| {
        var fixture: Fixture = .{};
        const evaluator = try fixture.init(.{ .steps_max = null });
        defer fixture.deinit();
        try evaluator.define("stop", .from_object(&builtin));
        try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
        try expect(evaluator.failure.kind == .cancelled);
        try expect_string("the run was cancelled", evaluator.failure.message());
        try std.testing.expectEqual(@as(u32, 1), evaluator.failure.position.line);
    }
}

test "a cancel ends a built-in function that calls others" {
    const builtin: alondra.object.Builtin = .init("stop", cancel_run);
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.{});
    defer fixture.deinit();
    try evaluator.define("stop", .from_object(&builtin));
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", "x = sorted([0] * 10000, key = stop)\n"));
    try expect(evaluator.failure.kind == .cancelled);
    // To read the list takes 10,000 steps, and the calls of `stop` would take as many again.
    try expect(evaluator.options.steps_max.? - evaluator.steps_left < 15_000);
}

test "an evaluator stays cancelled until its reset" {
    for ([_]alondra.Dialect.Types{ .none, .optional }) |types| {
        var fixture: Fixture = .{};
        const evaluator = try fixture.init(.{ .dialect = .{ .types = types } });
        defer fixture.deinit();
        const module = try evaluator.evaluate("test.star", "def f():\n    return 1\n");
        evaluator.cancel();
        try std.testing.expectError(error.Failed, evaluator.call(module.get("f").?, &.{}));
        try std.testing.expectError(error.Failed, evaluator.evaluate("next.star", "x = 1\n"));
        try expect(evaluator.failure.kind == .cancelled);
        try expect_string("next.star", evaluator.failure.position.file);
        evaluator.reset();
        _ = try evaluator.evaluate("next.star", "x = 1\n");
    }
}

test "another thread can cancel a run without a limit" {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.{ .steps_max = null });
    defer fixture.deinit();
    const Canceller = struct {
        fn run(target: *Evaluator) void {
            std.testing.io.sleep(.fromMilliseconds(10), .awake) catch {};
            target.cancel();
        }
    };
    const thread = try std.Thread.spawn(.{}, Canceller.run, .{evaluator});
    defer thread.join();
    const loops = "def f():\n    for i in range(1 << 60):\n        pass\nf()\n";
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", loops));
    try expect(evaluator.failure.kind == .cancelled);
}

test "deep nesting fails, and does not end the process" {
    try expect_failure(.{}, "x = " ++ "(" ** 5000 ++ ")" ** 5000 ++ "\n", "the code nests more than 256 deep");
    try expect_failure(.{}, "x = " ++ "-" ** 5000 ++ "1\n", "the code nests more than 256 deep");
}

test "types are an option of the dialect" {
    const source = "def f(x: int, y: list[str] = []) -> str:\n    return str(x)\nz = f(1)\n";
    try expect_failure(.{ .dialect = .{ .types = .none } }, source, "this dialect has no type annotations");
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.{});
    defer fixture.deinit();
    const module = try evaluator.evaluate("test.star", source);
    try expect_string("\"1\"", try evaluator.representation_of(module.get("z").?));
}

test "by default, a type error stops a file before it runs" {
    // Nothing calls the function, and `fail` would be the first failure of a run.
    const source = "fail(\"the file ran\")\ndef f():\n    return 1 + \"a\"\n";
    const message = "unknown binary op: int + str";
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.{});
    defer fixture.deinit();
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
    try std.testing.expectEqual(.type, evaluator.failure.kind);
    try expect_string(message, evaluator.failure.message());
    try expect_failure(.{ .dialect = .{ .types = .none } }, source, "fail: the file ran");
}

test "a failure names the calls that had not returned" {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.{});
    defer fixture.deinit();
    const source = "def inner(x):\n    return 1 // x\ndef outer():\n    return inner(0)\nouter()\n";
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
    var buffer: [512]u8 = undefined;
    try expect_string(
        \\test.star:2:14: floored division by zero
        \\  test.star:2:14: in inner
        \\  test.star:4:17: in outer
        \\  test.star:5:6: in <toplevel>
        \\
    , try std.fmt.bufPrint(&buffer, "{f}", .{evaluator.failure}));
    // The evaluator stays usable.
    const module = try evaluator.evaluate("next.star", "x = 2\n");
    try std.testing.expectEqual(@as(i64, 2), module.get("x").?.small());
}

fn double(evaluator: *Evaluator, arguments: *const alondra.Arguments) alondra.Error!Value {
    const number = try arguments.bind(evaluator, &.{"number"});
    if (!number[0].is_small()) return evaluator.fail("double: got {s}, want int", .{number[0].type_name()});
    return .from_small(number[0].small() * 2);
}

const double_builtin: alondra.object.Builtin = .init("double", double);

test "a host gives functions and structs to its files" {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.{});
    defer fixture.deinit();
    try evaluator.define("double", .from_object(&double_builtin));
    try evaluator.define("struct", alondra.struct_constructor());
    const module = try evaluator.evaluate("test.star", "x = struct(b = double(number = 4), a = 1)\ny = x.b + x.a\n");
    try std.testing.expectEqual(@as(i64, 9), module.get("y").?.small());
    try expect_string("struct(a = 1, b = 8)", try evaluator.representation_of(module.get("x").?));
}

test "a run gives the same text each time" {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.{});
    defer fixture.deinit();
    const text = "names = {\"n%d\" % (i * 37 % 101): i for i in range(101)}\nd = list(names)\n";
    var first: [4096]u8 = undefined;
    const module = try evaluator.evaluate("test.star", text);
    const len = (try evaluator.representation_of(module.get("d").?)).len;
    @memcpy(first[0..len], try evaluator.representation_of(module.get("d").?));
    evaluator.reset();
    const again = try evaluator.evaluate("test.star", text);
    try expect_string(first[0..len], try evaluator.representation_of(again.get("d").?));
}

test "an evaluator runs any number of files" {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.{});
    defer fixture.deinit();
    for (0..20_000) |_| {
        evaluator.reset();
        _ = try evaluator.evaluate("test.star", "x = str(1)\ny = [str(2), str(3)]\n");
    }
}

test "a failure in a loop leaves its collection free to change" {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.{});
    defer fixture.deinit();
    const module = try evaluator.evaluate("test.star",
        \\def stop(items):
        \\    for x in items:
        \\        for y in items:
        \\            [fail("stop") for z in items if z]
        \\def add(items):
        \\    items.append(1)
        \\    return len(items)
        \\def make():
        \\    return [1]
    );
    const items = try evaluator.call(module.get("make").?, &.{});
    try std.testing.expectError(error.Failed, evaluator.call(module.get("stop").?, &.{items}));
    try std.testing.expectEqual(@as(i64, 2), (try evaluator.call(module.get("add").?, &.{items})).small());
}

fn evaluate_another(evaluator: *Evaluator, arguments: *const alondra.Arguments) alondra.Error!Value {
    _ = arguments;
    return (try evaluator.evaluate("other.star", "v = 1\n")).get("v").?;
}

test "a function of the host cannot evaluate a file while another one runs" {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.{});
    defer fixture.deinit();
    const include: alondra.object.Builtin = .init("include", evaluate_another);
    try evaluator.define("include", .from_object(&include));
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", "x = include()\n"));
    try expect_string("cannot evaluate other.star while a file runs: use load", evaluator.failure.message());
}

test "a dict that found the heap full keeps its entries" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 64 << 10 });
    defer evaluator.deinit(std.testing.allocator);
    const module = try evaluator.evaluate("test.star",
        \\def make():
        \\    return {}
        \\def fill(d):
        \\    for i in range(100000):
        \\        d[i] = i
        \\def first(d):
        \\    return d.keys()[0]
    );
    const dict = try evaluator.call(module.get("make").?, &.{});
    try std.testing.expectError(error.Failed, evaluator.call(module.get("fill").?, &.{dict}));
    try expect(evaluator.failure.kind == .heap_full);
    try expect(try evaluator.contains(dict, .from_small(0)));
}

test "a file can have the line ends of Windows" {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.{});
    defer fixture.deinit();
    const module = try evaluator.evaluate("test.star", "x = 'abc\\\r\ndef'\r\nif_true = 1 + \\\r\n    1\r\n");
    try expect_string("abcdef", module.get("x").?.text().?);
}

/// An attribute whose value a function of the file computes.
fn call_back(evaluator: *Evaluator, context: *anyopaque, name: []const u8) alondra.Error!?Value {
    if (!std.mem.eql(u8, name, "total")) return null;
    const function: *const Value = @ptrCast(@alignCast(context));
    return try evaluator.call(function.*, &.{ .from_small(20), .from_small(22) });
}

test "an attribute of the host can call a function of the file" {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.{});
    defer fixture.deinit();
    const module = try evaluator.evaluate("test.star",
        \\def add(a, b):
        \\    c = a + b
        \\    return c
        \\def use(ledger):
        \\    x, y, z = 1, 2, 3
        \\    first = ledger.total
        \\    return [x, y, z, first, ledger.total]
    );
    var function = module.get("add").?;
    const interface: alondra.object.Native.Interface = .{ .type_name = "ledger", .attribute = call_back };
    const ledger = try evaluator.heap.create(alondra.object.Native, 0, .{ .interface = &interface, .pointer = &function });
    const result = try evaluator.call(module.get("use").?, &.{.from_object(ledger)});
    try expect_string("[1, 2, 3, 42, 42]", try evaluator.representation_of(result));
}

test "a string of any length ends at its quote" {
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.{});
    defer fixture.deinit();
    var buffer: [256]u8 = undefined;
    // The scanner reads 16 bytes at a time, so the lengths put each byte at each place of a block.
    for (0..40) |len| {
        const plain = ("-" ** 40)[0..len];
        const forms = .{
            .{ .source = "x = \"{0s}\\n'{0s}\"\n", .value = "{0s}\n'{0s}" },
            .{ .source = "x = '{0s}\\'\"{0s}'\n", .value = "{0s}'\"{0s}" },
            .{ .source = "x = r'{0s}\\'{0s}'\n", .value = "{0s}\\'{0s}" },
            .{ .source = "x = \"\"\"{0s}\n\"\"a{0s}\"\"\"\n", .value = "{0s}\n\"\"a{0s}" },
            .{ .source = "x = \"\"\"{0s}\r\n{0s}\"\"\"\n", .value = "{0s}\n{0s}" },
        };
        inline for (forms) |form| {
            evaluator.reset();
            const source = try std.fmt.bufPrint(&buffer, form.source, .{plain});
            const module = try evaluator.evaluate("test.star", source);
            const text = module.get("x").?.text().?;
            try expect_string(try std.fmt.bufPrint(&buffer, form.value, .{plain}), text);
        }
    }
}

test "a string without an end fails" {
    const cases = [_]struct { []const u8, []const u8 }{
        .{ "x = \"a", "unexpected end of file in string" },
        .{ "x = \"a\\", "unexpected end of file in string" },
        .{ "x = \"a\\\r", "unexpected end of file in string" },
        .{ "x = \"\"\"a\n\"\"", "unexpected end of file in string" },
        .{ "x = \"a\nb\"", "unexpected newline in string" },
    };
    for (cases) |case| try expect_failure(.{}, case[0], case[1]);
}
