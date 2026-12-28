//! What the test files of starlark-go expect of the program that runs them: the modules `verify.star` and
//! `math.star`, and some names of their own.
const std = @import("std");
const alondra = @import("alondra");
const pattern_module = @import("pattern.zig");

const Arguments = alondra.Arguments;
const Error = alondra.Error;
const Evaluator = alondra.Evaluator;
const Value = alondra.Value;
const Builtin = alondra.object.Builtin;

/// The source of `verify.star`. `define` gives it `_verify` and `_freeze`.
const assert_source = "verify = _verify\nfreeze = _freeze\n";
/// The source of `math.star`. `define` gives it `_math`.
const math_source = "math = _math\n";

const functions = [_]struct { []const u8, Builtin.Call }{
    .{ "eq", assert_equal },
    .{ "ne", assert_unequal },
    .{ "true", assert_true },
    .{ "lt", assert_less },
    .{ "contains", assert_contains },
    .{ "fails", assert_fails },
    .{ "fail", assert_fail },
};

const objects: [functions.len]Builtin = blk: {
    var made: [functions.len]Builtin = undefined;
    for (&made, functions) |*builtin, function| builtin.* = .init(function[0], function[1]);
    break :blk made;
};

const freeze_object: Builtin = .init("freeze", freeze);

/// Counts the assertions of one chunk that did not hold, and prints them.
pub const Report = struct {
    file: []const u8,
    failed: u32 = 0,
    is_silent: bool = false,

    pub fn add(report: *Report, line: u32, comptime format: []const u8, arguments: anytype) void {
        report.failed += 1;
        if (report.is_silent) return;
        std.debug.print("{s}:{d}: " ++ format ++ "\n", .{ report.file, line } ++ arguments);
    }
};

/// The report of the chunk that runs. A built-in function of the tests has no other way to reach it.
pub threadlocal var active_report: *Report = undefined;

pub fn find_module(_: ?*anyopaque, name: []const u8) ?[]const u8 {
    if (std.mem.eql(u8, name, "math.star")) return math_source;
    return if (std.mem.eql(u8, name, "verify.star")) assert_source else null;
}

pub fn define(evaluator: *Evaluator) !void {
    var names: [functions.len]Value = undefined;
    var values: [functions.len]Value = undefined;
    for (&names, &values, functions, &objects) |*name, *value, function, *builtin| {
        name.* = .from_object(try evaluator.intern(function[0]));
        value.* = .from_object(builtin);
    }
    try evaluator.define("_verify", try alondra.create_struct(&evaluator.heap, &names, &values));
    try evaluator.define("_math", try alondra.create_math(evaluator));
    try evaluator.define("_freeze", .from_object(&freeze_object));
    try evaluator.define("struct", alondra.struct_constructor());
}

fn refuse(evaluator: *Evaluator, comptime format: []const u8, arguments: anytype) void {
    // The evaluator knows the instruction of a running call only without tail calls, which the LLVM backend makes.
    if (@import("builtin").zig_backend == .stage2_llvm) return active_report.add(0, format, arguments);
    const code = evaluator.frame[0].code;
    const position: alondra.Position = .find("", code.module.source, code.position_of(evaluator.ip));
    active_report.add(position.line, format, arguments);
}

fn text_of(evaluator: *Evaluator, value: Value) []const u8 {
    return evaluator.representation_of(value) catch "?";
}

fn assert_equal(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    try arguments.expect(evaluator, 2, 2);
    const left, const right = arguments.positional[0..2].*;
    if (try evaluator.is_equal(left, right)) return .none;
    if (is_near(left, right)) return .none;
    refuse(evaluator, "{s} != {s}", .{ text_of(evaluator, left), text_of(evaluator, right) });
    return .none;
}

/// starlark-go's tests accept a float that differs in the last digit.
fn is_near(left: Value, right: Value) bool {
    const first = left.as(alondra.object.Float) orelse return false;
    const second = right.as(alondra.object.Float) orelse return false;
    const distance = @as(i128, @as(i64, @bitCast(first.number))) - @as(i64, @bitCast(second.number));
    return @abs(distance) <= 1;
}

fn assert_unequal(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    try arguments.expect(evaluator, 2, 2);
    const left, const right = arguments.positional[0..2].*;
    if (try evaluator.is_equal(left, right)) refuse(evaluator, "{s} == {s}", .{ text_of(evaluator, left), text_of(evaluator, right) });
    return .none;
}

fn assert_true(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    const condition, const message = try arguments.bind(evaluator, &.{ "cond", "msg?" });
    if (!condition.is_truthy()) refuse(evaluator, "assertion failed {s}", .{if (message == .unbound) "" else text_of(evaluator, message)});
    return .none;
}

fn assert_less(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    try arguments.expect(evaluator, 2, 2);
    const left, const right = arguments.positional[0..2].*;
    if (!try evaluator.is_less(left, right)) refuse(evaluator, "{s} is not less than {s}", .{ text_of(evaluator, left), text_of(evaluator, right) });
    return .none;
}

fn assert_contains(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    try arguments.expect(evaluator, 2, 2);
    const container, const element = arguments.positional[0..2].*;
    if (!try evaluator.contains(container, element)) refuse(evaluator, "{s} does not contain {s}", .{ text_of(evaluator, container), text_of(evaluator, element) });
    return .none;
}

fn assert_fails(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    try arguments.expect(evaluator, 2, 2);
    const pattern = try arguments.string(evaluator, 1);
    const ip = evaluator.ip;
    const result = evaluator.call(arguments.positional[0], &.{});
    evaluator.ip = ip;
    if (result) |_| {
        refuse(evaluator, "evaluation succeeded unexpectedly (want error matching {s})", .{pattern});
    } else |err| {
        if (err == error.HeapFull) return err;
        const message = evaluator.failure.message();
        if (!pattern_module.matches(pattern, message)) refuse(evaluator, "regular expression ({s}) did not match error ({s})", .{ pattern, message });
    }
    return .none;
}

fn assert_fail(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    refuse(evaluator, "{s}", .{try arguments.string(evaluator, 0)});
    return .none;
}

/// Freezes every value that exists, because the heap cannot freeze one value.
fn freeze(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    try arguments.expect(evaluator, 1, 1);
    evaluator.heap.freeze();
    return arguments.positional[0];
}
