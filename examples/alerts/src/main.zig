//! Reads the alerts that `alerts.star` declares, compares them with some measurements, and prints a message for each
//! contact of an alert that fires. It shows types and functions of the host, `load`, the limits of a run, a call from
//! Zig to a function of the file, and the lines that declared an alert.
const std = @import("std");
const alondra = @import("alondra");

const Io = std.Io;
const Allocator = std.mem.Allocator;

const source_bytes_max = 1 << 20;
const alerts_max = 64;
const file_name = "alerts.star";

// The types of the files. Each field is a named argument, and a field with a default is optional.

const Severity = enum { info, warning, critical };
const Channel = enum { email, phone };

const Contact = struct {
    name: []const u8,
    address: []const u8,
    channel: Channel = .email,
};

const Alert = struct {
    name: []const u8,
    metric: []const u8,
    above: f64,
    severity: Severity = .warning,
    notify: []const Contact = &.{},
    labels: alondra.Dict([]const u8, []const u8) = .{ .entries = &.{} },
};

/// An alert, and the calls that declared it.
const Declaration = struct { alert: Alert, trace: alondra.StackTrace };

/// The alerts of the files. The evaluator owns their strings and slices until `reset` or `deinit`.
const Alerts = struct {
    storage: [alerts_max]Declaration = undefined,
    len: usize = 0,

    /// The function `alert` of the files. An error stops the run, and its message gets the position of the call.
    fn add(alerts: *Alerts, evaluator: *alondra.Evaluator, alert: Alert) alondra.Error!void {
        for (alerts.items()) |known| {
            if (std.mem.eql(u8, known.alert.name, alert.name)) return evaluator.fail("alert: {s} exists already", .{alert.name});
        }
        if (alerts.len == alerts_max) return evaluator.fail("alert: more than {d} alerts", .{alerts_max});
        alerts.storage[alerts.len] = .{ .alert = alert, .trace = try evaluator.capture_trace() };
        alerts.len += 1;
    }

    fn items(alerts: *const Alerts) []const Declaration {
        return alerts.storage[0..alerts.len];
    }
};

/// Finds the files that `load` names.
const Files = struct {
    io: Io,
    /// Keeps each source until the evaluator is done with it.
    arena: Allocator,

    fn read(files: *const Files, name: []const u8) ![]const u8 {
        return Io.Dir.cwd().readFileAlloc(files.io, name, files.arena, .limited(source_bytes_max));
    }

    /// A file can load only files of its own folder, so a name with a path separator or a drive finds no module.
    fn find(context: ?*anyopaque, name: []const u8) ?[]const u8 {
        const files: *const Files = @ptrCast(@alignCast(context.?));
        if (std.mem.findAny(u8, name, "/\\:") != null) return null;
        return files.read(name) catch null;
    }
};

const Measurement = struct { metric: []const u8, value: f64 };

const measurements = [_]Measurement{
    .{ .metric = "disk.data", .value = 0.97 },
    .{ .metric = "disk.logs", .value = 0.4 },
    .{ .metric = "web.seconds", .value = 2.5 },
};

/// Gives the evaluator what the files can use, besides the language itself.
fn define(evaluator: *alondra.Evaluator, alerts: *Alerts) alondra.Error!void {
    try evaluator.define_type(Severity);
    try evaluator.define_type(Channel);
    try evaluator.define_type(Contact);
    try evaluator.define_function("alert", alerts, Alerts.add);
}

fn is_measured(metric: []const u8) bool {
    for (measurements) |measurement| {
        if (std.mem.eql(u8, measurement.metric, metric)) return true;
    }
    return false;
}

/// Refuses an alert whose metric has no measurement. The files have run, so the evaluator has no position for this
/// error. The trace has the lines that declared the alert.
fn check_metrics(alerts: *const Alerts, output: *Io.Writer) !void {
    for (alerts.items()) |declaration| {
        const alert = &declaration.alert;
        if (is_measured(alert.metric)) continue;
        try output.print("alert {s}: there is no metric {s}\n  declared at\n", .{ alert.name, alert.metric });
        for (0..declaration.trace.len()) |index| {
            const call = declaration.trace.call(index);
            try output.print("    {s}:{d}:{d} in {s}\n", .{ call.position.file, call.position.line, call.position.column, call.function });
        }
        return error.UnknownMetric;
    }
}

/// Runs the source, and then writes the messages of the alerts that fire.
fn report(evaluator: *alondra.Evaluator, source: []const u8, alerts: *const Alerts, output: *Io.Writer) !void {
    const module = try evaluator.evaluate(file_name, source);
    try check_metrics(alerts, output);
    const message = module.get("message") orelse return error.MissingMessage;
    for (measurements) |measurement| {
        for (alerts.items()) |*declaration| {
            const alert = &declaration.alert;
            const is_firing = std.mem.eql(u8, alert.metric, measurement.metric) and measurement.value > alert.above;
            if (is_firing) try notify(evaluator, message, alert, measurement.value, output);
        }
    }
}

/// Calls `message(contact, alert_name, value)` of the file for each contact of the alert.
fn notify(evaluator: *alondra.Evaluator, message: alondra.Value, alert: *const Alert, value: f64, output: *Io.Writer) !void {
    for (alert.notify) |contact| {
        const result = try evaluator.call(message, &.{
            .from_object(try evaluator.heap.new_string(contact.name)),
            .from_object(try evaluator.heap.new_string(alert.name)),
            try evaluator.heap.new_float(value),
        });
        // The checker does not see this call, so the host looks at the type of the result.
        const text = result.text() orelse return error.InvalidMessage;
        try output.print("[{t}] {t} to {s}: {s}\n", .{ alert.severity, contact.channel, contact.address, text });
        for (alert.labels.entries) |label| try output.print("    {s} = {s}\n", .{ label.key, label.value });
    }
}

const Result = enum { passed, failed };

/// Runs the source as `alerts.star` and writes the messages. When the run fails, it writes the failure.
fn run(gpa: Allocator, files: *Files, source: []const u8, output: *Io.Writer) !Result {
    var evaluator: alondra.Evaluator = undefined;
    try evaluator.init(gpa, .{
        // A run that needs more memory or more steps than this fails.
        .heap_bytes = 4 << 20,
        .steps_max = 100_000,
        .dialect = .{ .types = .required },
        .loader = .{ .context = files, .find = Files.find },
    });
    defer evaluator.deinit(gpa);
    var alerts: Alerts = .{};
    try define(&evaluator, &alerts);
    report(&evaluator, source, &alerts, output) catch |err| {
        switch (err) {
            // `explain` writes the message of a full heap, which `notify` can find when it makes a string.
            error.Failed, error.HeapFull => |known| evaluator.explain(known) catch {},
            // `check_metrics` has written what is wrong.
            error.UnknownMetric => return .failed,
            else => return err,
        }
        try output.print("{f}", .{evaluator.failure});
        return .failed;
    };
    return .passed;
}

pub fn main(init: std.process.Init) !void {
    var files: Files = .{ .io = init.io, .arena = init.arena.allocator() };
    var buffer: [4096]u8 = undefined;
    var stdout = Io.File.stdout().writer(init.io, &buffer);
    const result = try run(init.gpa, &files, try files.read(file_name), &stdout.interface);
    try stdout.interface.flush();
    if (result == .failed) std.process.exit(1);
}

/// Runs `source`, or the file of the example when it is null.
fn expect_output(source: ?[]const u8, expected: []const u8) !void {
    var arena: std.heap.ArenaAllocator = .init(std.testing.allocator);
    defer arena.deinit();
    var files: Files = .{ .io = std.testing.io, .arena = arena.allocator() };
    var output: Io.Writer.Allocating = .init(arena.allocator());
    _ = try run(std.testing.allocator, &files, source orelse try files.read(file_name), &output.writer);
    try std.testing.expectEqualStrings(expected, output.written());
}

test "each contact of an alert that fires gets a message" {
    try expect_output(null,
        \\[warning] email to ana@example.com: Hello Ana: data disk is filling up (0.97)
        \\[critical] email to ana@example.com: Hello Ana: data disk is full (0.97)
        \\[warning] email to ben@example.com: Hello Ben: slow website (2.5)
        \\    team = store
        \\[warning] phone to +1 555 0100: Hello Carla: slow website (2.5)
        \\    team = store
        \\
    );
}

test "the checker knows the types of the host" {
    try expect_output("alert(name = \"slow\", metric = \"web.seconds\", above = 2, severity = \"critcal\")\n",
        \\alerts.star:1:68: "critcal" is not a Severity (did you mean "critical"?)
        \\
    );
}

test "a function of the host can refuse a call" {
    try expect_output("[alert(name = \"slow\", metric = m, above = 2) for m in [\"web.seconds\", \"api.seconds\"]]\n",
        \\alerts.star:1:7: alert: slow exists already
        \\  alerts.star:1:7: in <toplevel>
        \\
    );
}

test "an error after the run shows where the alert was declared" {
    try expect_output(
        \\def slow(service: str) -> None:
        \\    alert(name = "slow " + service, metric = service + ".seconds", above = 2)
        \\
        \\[slow(service) for service in ["web", "api"]]
    ,
        \\alert slow api: there is no metric api.seconds
        \\  declared at
        \\    alerts.star:2:10 in slow
        \\    alerts.star:4:6 in <toplevel>
        \\
    );
}

test "a run ends at the limit of its steps" {
    try expect_output("numbers = [n for n in range(1000000)]\n",
        \\alerts.star:1:14: the limit of 100000 steps was reached
        \\  alerts.star:1:14: in <toplevel>
        \\
    );
}

test "a file cannot load a file of another folder" {
    try expect_output("load(\"../sites/sites.star\", \"sites\")\n",
        \\alerts.star:1:29: cannot load ../sites/sites.star: no such module
        \\
    );
}
