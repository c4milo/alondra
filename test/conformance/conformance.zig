//! Runs the test files of starlark-go against alondra. `starlark_go/` holds them, with their license.
const std = @import("std");
const alondra = @import("alondra");
const chunk_module = @import("chunk.zig");
const host = @import("host.zig");
const pattern_module = @import("pattern.zig");

const Chunk = chunk_module.Chunk;
const Expected = chunk_module.Expected;

const heap_bytes = 64 << 20;
const steps_max = 50_000_000;
/// The options of starlark-go that alondra does not have. A chunk that sets one is skipped.
const options_refused = [_][]const u8{ "while", "recursion", "loadbindsglobally" };
/// No chunk of `check_static` expects more errors than this.
const errors_max = 64;

/// The checker may refuse a line that contains one of these texts. Such a line fails when it runs: it has a `###`
/// comment, it calls `fails`, or it is in a function that the chunk gives to `verify.fails`.
const failing_code = [_][]const u8{ "fails(", "###", "some_dict |= []", "x += 1", "\"abc\"[1] = \"B\"", "b\"abc\"[1] = b\"B\"", "for x in \"abc\":", "mm = 100)," };
/// No chunk has more lines that must fail than this.
const failing_lines_max = 512;

const Group = enum { run, types, resolve, syntax };
/// How some messages of the resolver start. The syntax tests use undefined names, so `check_static` ignores
/// these errors there.
const names_failures = [_][]const u8{ "undefined: ", "cannot reassign ", "for loop not within " };

fn dialect_of(chunk: *const Chunk) alondra.Dialect {
    return .{
        // starlark-go has no type checker.
        .types = .none,
        .global_reassignment = chunk.has_option("globalreassign"),
        .top_level_control = chunk.has_option("toplevelcontrol"),
    };
}

fn is_refused(chunk: *const Chunk) bool {
    for (options_refused) |option| {
        if (chunk.has_option(option)) return true;
    }
    return false;
}

fn check_file(file: []const u8, source: []const u8, group: Group) !void {
    var evaluator: alondra.Evaluator = undefined;
    try evaluator.init(std.testing.allocator, .{
        .heap_bytes = heap_bytes,
        .steps_max = steps_max,
        .loader = .{ .find = host.find_module },
    });
    defer evaluator.deinit(std.testing.allocator);
    var report: host.Report = .{ .file = file };
    host.active_report = &report;
    var chunks: chunk_module.Chunks = .init(source);
    while (chunks.next()) |chunk| {
        if (is_refused(&chunk)) continue;
        evaluator.options.dialect = dialect_of(&chunk);
        switch (group) {
            .run => try check_run(&evaluator, &chunk, &report),
            .types => try check_types(&evaluator, &chunk, &report),
            .resolve, .syntax => try check_static(&evaluator, &chunk, &report, group),
        }
    }
    try std.testing.expectEqual(@as(u32, 0), report.failed);
}

/// The chunk with empty lines before it, so that its lines have the same numbers as in the file.
fn pad(chunk: *const Chunk) ![]u8 {
    const text = try std.testing.allocator.alloc(u8, chunk.line - 1 + chunk.text.len);
    @memset(text[0 .. chunk.line - 1], '\n');
    @memcpy(text[chunk.line - 1 ..], chunk.text);
    return text;
}

/// Runs the chunk. It ends at its first error, which must be the one that the chunk expects.
fn check_run(evaluator: *alondra.Evaluator, chunk: *const Chunk, report: *host.Report) !void {
    const text = try pad(chunk);
    defer std.testing.allocator.free(text);
    evaluator.reset();
    try host.define(evaluator);
    var expected = chunk.expected();
    const wanted = expected.next();
    if (evaluator.evaluate("test.star", text)) |_| {
        if (wanted) |known| report.add(known.line, "expected the error {s}", .{known.literal});
    } else |_| {
        compare(evaluator, wanted, report);
    }
}

/// Runs the chunk with the checker, which must refuse only the lines whose failure the chunk expects. This makes
/// each such line empty and runs the chunk again. `check_run` looks at the values and at the other failures.
fn check_types(evaluator: *alondra.Evaluator, chunk: *const Chunk, report: *host.Report) !void {
    const text = try pad(chunk);
    defer std.testing.allocator.free(text);
    evaluator.options.dialect.types = .optional;
    var ignored: host.Report = .{ .file = "", .is_silent = true };
    host.active_report = &ignored;
    defer host.active_report = report;
    for (0..failing_lines_max) |_| {
        evaluator.reset();
        try host.define(evaluator);
        if (evaluator.evaluate("test.star", text)) |_| return else |_| {}
        if (evaluator.failure.kind != .type) return;
        var emptied: u32 = 0;
        for (evaluator.failure.type_errors) |found| {
            if (found.position.line == emptied) continue;
            const line = line_of(text, found.position.line);
            if (!may_refuse(line)) return report.add(found.position.line, "the checker refused: {s}", .{found.message});
            empty_line(line);
            emptied = found.position.line;
        }
    }
    report.add(chunk.line, "more than {d} lines fail", .{failing_lines_max});
}

/// Removes the code of the line, but keeps the blocks around it.
fn empty_line(line: []u8) void {
    const code = line[std.mem.findNone(u8, line, " ").?..];
    const kept: []const u8 = if (code[code.len - 1] == ':') "if 1:" else "pass";
    @memset(code, ' ');
    @memcpy(code[0..kept.len], kept);
}

fn may_refuse(line: []const u8) bool {
    for (failing_code) |known| {
        if (std.mem.find(u8, line, known) != null) return true;
    }
    return false;
}

fn line_of(text: []u8, number: u32) []u8 {
    var start: usize = 0;
    for (1..number) |_| start = std.mem.findScalarPos(u8, text, start, '\n').? + 1;
    return text[start .. std.mem.findScalarPos(u8, text, start, '\n') orelse text.len];
}

fn compare(evaluator: *const alondra.Evaluator, wanted: ?Expected, report: *host.Report) void {
    const failure = &evaluator.failure;
    const known = wanted orelse return report.add(failure.position.line, "unexpected error: {s}", .{failure.message()});
    var buffer: [chunk_module.pattern_bytes_max]u8 = undefined;
    const is_same = known.line == failure.position.line and pattern_module.matches(known.pattern(&buffer), failure.message());
    if (!is_same) report.add(failure.position.line, "error {s} is not {s} of line {d}", .{ failure.message(), known.literal, known.line });
}

/// Checks every error that the chunk expects. alondra reports only the first error of a file, so this
/// replaces the line of that error with `pass` and evaluates the chunk again.
fn check_static(evaluator: *alondra.Evaluator, chunk: *const Chunk, report: *host.Report, group: Group) !void {
    const text = try pad(chunk);
    defer std.testing.allocator.free(text);
    var is_found: [errors_max]bool = @splat(false);
    for (0..errors_max) |_| {
        evaluator.reset();
        try evaluator.define("M", .none);
        try evaluator.define("U", .none);
        if (evaluator.evaluate("resolve.star", text)) |_| break else |_| {}
        if (evaluator.failure.kind != .syntax or group == .syntax and is_about_names(evaluator.failure.message())) break;
        const line = evaluator.failure.position.line;
        const place, const wanted = find_expected(chunk, line);
        compare(evaluator, wanted, report);
        if (wanted == null or is_found[place]) break;
        is_found[place] = true;
        erase_line(text, line);
    }
    var expected = chunk.expected();
    var place: usize = 0;
    while (expected.next()) |wanted| : (place += 1) {
        if (!is_found[place]) report.add(wanted.line, "expected the error {s}", .{wanted.literal});
    }
}

fn is_about_names(message: []const u8) bool {
    for (names_failures) |start| {
        if (std.mem.startsWith(u8, message, start)) return true;
    }
    return false;
}

fn find_expected(chunk: *const Chunk, line: u32) struct { usize, ?Expected } {
    var expected = chunk.expected();
    var place: usize = 0;
    while (expected.next()) |wanted| : (place += 1) {
        if (wanted.line == line) return .{ place, wanted };
    }
    return .{ 0, null };
}

fn erase_line(text: []u8, line: u32) void {
    const whole = line_of(text, line);
    const code = std.mem.trimStart(u8, whole, " \t");
    const place = whole[whole.len - code.len ..];
    const own = std.mem.trimEnd(u8, code[0..std.mem.findScalar(u8, code, '#').?], " ");
    // `pass` cannot stand inside a statement of several lines, so a line that ends in a comma becomes empty.
    const is_operand = own.len == 0 or own[own.len - 1] == ',';
    const is_header = own.len > 0 and own[own.len - 1] == ':';
    @memset(place, ' ');
    if (is_operand) return;
    if (is_header) {
        _ = std.fmt.bufPrint(place, "def erased_{d}():", .{line}) catch unreachable;
    } else @memcpy(place[0..4], "pass");
}

fn check_core(group: Group) !void {
    const names = .{ "assign", "bool", "builtins", "bytes", "control", "dict", "float", "function", "int", "list", "math", "misc", "set", "string", "tuple", "recursion", "while" };
    var is_passed = true;
    inline for (names) |name| {
        check_file(name ++ ".star", @embedFile("starlark_go/starlark/" ++ name ++ ".star"), group) catch |err| switch (err) {
            error.TestExpectedEqual => is_passed = false,
            else => return err,
        };
    }
    try std.testing.expect(is_passed);
}

test "starlark" {
    try check_core(.run);
}

test "the checker accepts what runs" {
    try check_core(.types);
}

test "resolve" {
    try check_file("resolve.star", @embedFile("starlark_go/resolve/resolve.star"), .resolve);
}

test "syntax" {
    try check_file("errors.star", @embedFile("starlark_go/syntax/errors.star"), .syntax);
}
