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

test "a run ends at the limits of the host" {
    try expect_failure(.{ .steps_max = 100 }, "x = [i for i in range(1000)]\n", "the limit of 100 steps was reached");
    try expect_failure(.{}, "x = \"abcdefgh\" * 1000000\n", "the heap of 1048576 bytes is full");
    try expect_failure(.{}, "def f(n):\n    return f(n - 1)\nf(3)\n", "function f called recursively");
}

test "deep nesting fails, and does not end the process" {
    try expect_failure(.{}, "x = " ++ "(" ** 5000 ++ ")" ** 5000 ++ "\n", "the code nests more than 256 deep");
    try expect_failure(.{}, "x = " ++ "-" ** 5000 ++ "1\n", "the code nests more than 256 deep");
}

test "types are an option of the dialect" {
    const source = "def f(x: int, y: list[str] = []) -> str:\n    return str(x)\nz = f(1)\n";
    try expect_failure(.{}, source, "this dialect has no type annotations");
    var fixture: Fixture = .{};
    const evaluator = try fixture.init(.{ .dialect = .{ .types = .optional } });
    defer fixture.deinit();
    const module = try evaluator.evaluate("test.star", source);
    try expect_string("\"1\"", try evaluator.representation_of(module.get("z").?));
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
