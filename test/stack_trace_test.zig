//! Tests of `Evaluator.capture_trace`: a function of the host asks for the calls that led to it.
const std = @import("std");
const alondra = @import("alondra");

const Evaluator = alondra.Evaluator;
const Value = alondra.Value;

const traces_max = 8;

/// Keeps a trace each time that a file calls one of its functions.
const Recorder = struct {
    traces: [traces_max]alondra.StackTrace = undefined,
    /// The steps that each trace took.
    steps: [traces_max]u64 = undefined,
    len: usize = 0,

    const Mark = struct { value: Value = .none };
    const Around = struct { function: Value };

    /// The function `mark`, which returns its argument.
    fn mark(recorder: *Recorder, evaluator: *Evaluator, given: Mark) alondra.Error!Value {
        const steps_before = evaluator.steps_left;
        recorder.traces[recorder.len] = try evaluator.capture_trace();
        recorder.steps[recorder.len] = steps_before - evaluator.steps_left;
        recorder.len += 1;
        return given.value;
    }

    /// The function `around`, which marks after it has called a function of the file.
    fn around(recorder: *Recorder, evaluator: *Evaluator, given: Around) alondra.Error!void {
        // The run goes on when the function fails.
        _ = evaluator.call(given.function, &.{}) catch .none;
        _ = try recorder.mark(evaluator, .{});
    }

    /// An attribute that marks when a file reads it.
    fn attribute(evaluator: *Evaluator, pointer: *anyopaque, name: []const u8) alondra.Error!?Value {
        if (!std.mem.eql(u8, name, "mark")) return null;
        const recorder: *Recorder = @ptrCast(@alignCast(pointer));
        return try recorder.mark(evaluator, .{});
    }

    const interface: alondra.object.Native.Interface = .{ .type_name = "recorder", .attribute = attribute };

    fn define(recorder: *Recorder, evaluator: *Evaluator) !void {
        try evaluator.define_function("mark", recorder, mark);
        try evaluator.define_function("around", recorder, around);
        const native = try evaluator.heap.create(alondra.object.Native, 0, .{ .interface = &interface, .pointer = recorder });
        try evaluator.define("recorder", .from_object(native));
    }

    fn expect(recorder: *const Recorder, expected: []const u8) !void {
        var buffer: [1 << 12]u8 = undefined;
        var writer: std.Io.Writer = .fixed(&buffer);
        for (recorder.traces[0..recorder.len]) |trace| {
            for (0..trace.len()) |index| {
                const call = trace.call(index);
                try writer.print("{s}{s}:{d}:{d} {s}", .{ if (index == 0) "" else ", ", call.position.file, call.position.line, call.position.column, call.function });
            }
            try writer.writeByte('\n');
        }
        try std.testing.expectEqualStrings(expected, writer.buffered());
    }
};

const shared_file =
    \\def twice(name):
    \\    mark(value = name)
    \\    mark(value = name)
;

fn find_module(_: ?*anyopaque, name: []const u8) ?[]const u8 {
    return if (std.mem.eql(u8, name, "shared.star")) shared_file else null;
}

const options: alondra.Options = .{ .heap_bytes = 1 << 20, .loader = .{ .find = find_module } };

/// Runs the file, and compares the traces: one line for each, with the innermost call first.
fn expect_traces(source: []const u8, expected: []const u8) !void {
    var evaluator: Evaluator = undefined;
    try evaluator.init(std.testing.allocator, options);
    defer evaluator.deinit(std.testing.allocator);
    var recorder: Recorder = .{};
    try recorder.define(&evaluator);
    _ = evaluator.evaluate("test.star", source) catch {
        std.debug.print("{f}", .{evaluator.failure});
        return error.Failed;
    };
    try recorder.expect(expected);
}

test "a trace has each call, through helpers and loaded files" {
    try expect_traces(
        \\load("shared.star", "twice")
        \\def both(names):
        \\    for name in names:
        \\        twice(name)
        \\both(["a"])
        \\[mark(value = n) for n in [1]]
    ,
        \\shared.star:2:9 twice, test.star:4:14 both, test.star:5:5 <toplevel>
        \\shared.star:3:9 twice, test.star:4:14 both, test.star:5:5 <toplevel>
        \\test.star:6:6 <toplevel>
        \\
    );
}

test "each form of a call has its position" {
    try expect_traces(
        \\def f(*rest, **named): mark()
        \\f()
        \\f(1, a = 2)
        \\f(*[1], **{"a": 2})
        \\mark()
        \\mark(**{"value": 1})
        \\getattr(recorder, "mark")
        \\x = 1 if recorder.mark else 2
    ,
        \\test.star:1:28 f, test.star:2:2 <toplevel>
        \\test.star:1:28 f, test.star:3:2 <toplevel>
        \\test.star:1:28 f, test.star:4:2 <toplevel>
        \\test.star:5:5 <toplevel>
        \\test.star:6:5 <toplevel>
        \\test.star:7:8 <toplevel>
        \\test.star:8:18 <toplevel>
        \\
    );
}

test "a trace goes on through a built-in function that calls back" {
    try expect_traces(
        \\def key(x):
        \\    return mark(value = x)
        \\def order(items):
        \\    return sorted(items, key = lambda x: sorted([x], key = key)[0])
        \\order([1])
    ,
        \\test.star:2:16 key, test.star:4:48 lambda, test.star:4:18 order, test.star:5:6 <toplevel>
        \\
    );
}

test "a function of the host keeps its position after it calls back" {
    try expect_traces(
        \\def fine():
        \\    return len([1])
        \\def broken():
        \\    fail("no")
        \\around(function = fine)
        \\around(function = broken)
        \\around(function = lambda: around(function = fine))
    ,
        \\test.star:5:7 <toplevel>
        \\test.star:6:7 <toplevel>
        \\test.star:7:33 lambda, test.star:7:7 <toplevel>
        \\test.star:7:7 <toplevel>
        \\
    );
}

test "a call of the host starts its trace at the function" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(std.testing.allocator, options);
    defer evaluator.deinit(std.testing.allocator);
    var recorder: Recorder = .{};
    try recorder.define(&evaluator);
    try std.testing.expectEqual(@as(usize, 0), (try evaluator.capture_trace()).len());
    const module = try evaluator.evaluate("test.star", "def f(): mark()\ndef g(): f()\n");
    _ = try evaluator.call(module.get("g").?, &.{});
    // A later file leaves the trace as it was.
    _ = try evaluator.evaluate("next.star", "x = 1\n");
    try recorder.expect("test.star:1:14 f, test.star:2:11 g\n");
}

test "a trace takes one step for each call" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(std.testing.allocator, options);
    defer evaluator.deinit(std.testing.allocator);
    var recorder: Recorder = .{};
    try recorder.define(&evaluator);
    _ = try evaluator.evaluate("test.star", "def f(): mark()\nf()\nmark()\n");
    try std.testing.expectEqualSlices(u64, &.{ 2, 1 }, recorder.steps[0..recorder.len]);
}
