//! Tests of the steps that the hash table of dicts and sets takes. A file can choose keys whose hashes are near, so that
//! each lookup passes all the others.
const std = @import("std");
const alondra = @import("alondra");

const Evaluator = alondra.Evaluator;
const expect = std.testing.expect;
const gpa = std.testing.allocator;

/// Writes 2,000 names, each between `before` and `after`. Their hashes have the last 11 bits of that of `near`, so all
/// of them start at one or two places of a table.
fn write_names(writer: *std.Io.Writer, near: []const u8, before: []const u8, after: []const u8) !void {
    const wanted: u11 = @truncate(std.hash.Wyhash.hash(0, near));
    var found: usize = 0;
    var number: u64 = 0;
    while (found < 2000) : (number += 1) {
        var storage: [16]u8 = undefined;
        const name = try std.fmt.bufPrint(&storage, "k{x}", .{number});
        if (@as(u11, @truncate(std.hash.Wyhash.hash(0, name))) != wanted) continue;
        try writer.print("{s}{s}{s}", .{ before, name[1..], after });
        found += 1;
    }
}

fn write_list(writer: *std.Io.Writer, near: []const u8) !void {
    try writer.writeAll("K = [");
    try write_names(writer, near, "\"k", "\",");
    try writer.writeAll("]\n");
}

/// The steps of a run that succeeds. With one step less, the same run must fail at the limit.
fn count_steps(source: []const u8) !u64 {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 32 << 20 });
    defer evaluator.deinit(gpa);
    try evaluator.define("regex", try alondra.create_regex(&evaluator));
    _ = try evaluator.evaluate("test.star", source);
    const steps = evaluator.options.steps_max.? - evaluator.steps_left;
    evaluator.options.steps_max = steps - 1;
    evaluator.reset();
    try evaluator.define("regex", try alondra.create_regex(&evaluator));
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
    try expect(evaluator.failure.kind == .step_limit);
    return steps;
}

/// An operation takes at least `steps` more than its setup alone. The number is more than the operation takes when one
/// of its lookups or insertions counts no places.
const Case = struct { setup: []const u8 = "", operation: []const u8, steps: u64 };

const fill = "d = {k: 1 for k in K}\n";
const cases = [_]Case{
    .{ .operation = fill, .steps = 200_000 },
    .{ .operation = "s = set(K)\n", .steps = 200_000 },
    .{ .operation = "d = {}\nt = [d.setdefault(k) for k in K]\n", .steps = 200_000 },
    .{ .setup = fill, .operation = "t = [d.get(K[-1]) for i in range(2000)]\n", .steps = 100_000 },
    .{ .setup = "s = set(K)\n", .operation = "t = [s.union() for i in range(10)]\n", .steps = 100_000 },
    .{ .setup = "s = set(K)\n", .operation = "t = [s & s for i in range(10)]\n", .steps = 2_000_000 },
    .{ .setup = fill ++ "def f(**named): pass\n", .operation = "t = [f(**d) for i in range(10)]\n", .steps = 2_000_000 },
    // The ten lookups of `k` in `d` take 1,090 of these steps.
    .{ .setup = fill ++ "def f(**named): pass\n", .operation = "t = [f(k = 1, **d) for i in range(10)]\n", .steps = 2_807_000 },
    .{ .setup = fill, .operation = "t = (\"%(\" + K[-1] + \")s\") * 2000 % d\n", .steps = 100_000 },
    .{ .setup = "t = [regex.search(k, \"\") for k in K]\n", .operation = "u = [regex.search(K[-1], \"\") for i in range(2000)]\n", .steps = 100_000 },
};

test "keys with near hashes take steps in each operation of a table" {
    var writer: std.Io.Writer.Allocating = .init(gpa);
    defer writer.deinit();
    try write_list(&writer.writer, "k");
    const list_len = writer.written().len;
    for (cases) |case| {
        writer.shrinkRetainingCapacity(list_len);
        try writer.writer.writeAll(case.setup);
        const before = try count_steps(writer.written());
        try writer.writer.writeAll(case.operation);
        const steps = try count_steps(writer.written()) - before;
        try expect(steps >= case.steps);
    }
}

/// Counts the steps of a source that has the names between two texts.
fn count_source_steps(start: []const u8, before: []const u8, after: []const u8, end: []const u8) !u64 {
    var writer: std.Io.Writer.Allocating = .init(gpa);
    defer writer.deinit();
    try writer.writer.writeAll(start);
    try write_names(&writer.writer, "k", before, after);
    try writer.writer.writeAll(end);
    return count_steps(writer.written());
}

test "names with near hashes take steps in the source of a file" {
    const list = try count_source_steps("x = [", "\"k", "\",", "]\n");
    const escaped = try count_source_steps("x = [", "\"\\x6b", "\",", "]\n");
    const variables = try count_source_steps("", "k", " = 1\n", "");
    const dict = try count_source_steps("x = {", "\"k", "\": 1,", "}\n") - list;
    try expect(list > 200_000 and escaped > 200_000);
    // A variable takes a place in the names of the file and in the strings of the evaluator.
    try expect(variables > 450_000);
    try expect(dict > 150_000);
}

test "keys with near or equal hashes keep their values" {
    var writer: std.Io.Writer.Allocating = .init(gpa);
    defer writer.deinit();
    try write_list(&writer.writer, "k");
    // The large integers become the same float, so they have the same hash.
    try writer.writer.writeAll(
        \\d = {k: i for i, k in enumerate(K)}
        \\removed = [d.pop(k) for k in K[::3]]
        \\d.update([(k, i) for i, k in enumerate(K)])
        \\large = {(1 << 100) + i: i for i in range(200)}
        \\large.update([((1 << 100) + i, i) for i in range(200)])
        \\x = [len(d), [d[k] for k in K] == list(range(2000)), K[-1] + "z" in d, removed == list(range(0, 2000, 3))]
        \\y = [len(large), [large[(1 << 100) + i] for i in range(200)] == list(range(200)), (1 << 100) + 200 in large]
        \\
    );
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 32 << 20 });
    defer evaluator.deinit(gpa);
    const module = try evaluator.evaluate("test.star", writer.written());
    try std.testing.expectEqualStrings("[2000, True, False, True]", try evaluator.representation_of(module.get("x").?));
    try std.testing.expectEqualStrings("[200, True, False]", try evaluator.representation_of(module.get("y").?));
}

const Color = enum { red };

fn list_colors(context: *const [2000]Color, evaluator: *Evaluator, parameters: struct {}) alondra.Error![]const Color {
    _ = .{ evaluator, parameters };
    return context;
}

test "a result of the host takes steps while alondra converts it" {
    var writer: std.Io.Writer.Allocating = .init(gpa);
    defer writer.deinit();
    try write_list(&writer.writer, "red");
    const list_steps = try count_steps(writer.written());
    // The call is the last operation, so a conversion that does not fail itself lets the run succeed.
    try writer.writer.writeAll("x = colors()\n");
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 32 << 20, .steps_max = list_steps + 10_000 });
    defer evaluator.deinit(gpa);
    const colors: [2000]Color = @splat(.red);
    try evaluator.define_function("colors", &colors, list_colors);
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", writer.written()));
    try expect(evaluator.failure.kind == .step_limit);
}

test "ordinary keys take no steps for their places" {
    const sources = [_][]const u8{
        "d = {i: i for i in range(5000)}\nx = [d[i] for i in range(5000)]\n",
        "d = {str(i): i for i in range(5000)}\nx = [d[str(i)] for i in range(5000)]\n",
        "d = {i * 1000: i for i in range(5000)}\nx = [d[i * 1000] for i in range(5000)]\n",
        "d = {i * 1.1: i for i in range(5000)}\nx = [d[i * 1.1] for i in range(5000)]\n",
        // One key that is removed and added many times.
        "d = {i: i for i in range(1000)}\nx = [d.setdefault(5, d.pop(5)) for i in range(9000)]\n",
    };
    for (sources) |source| {
        var evaluator: Evaluator = undefined;
        try evaluator.init(gpa, .{ .heap_bytes = 4 << 20, .steps_max = 30_000 });
        defer evaluator.deinit(gpa);
        _ = try evaluator.evaluate("test.star", source);
    }
}

test "a long run of integers leaves no long run of full places" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 128 << 20, .steps_max = 524_400 });
    defer evaluator.deinit(gpa);
    _ = try evaluator.evaluate("test.star", "d = {i: None for i in range(524288)}\n");
}
