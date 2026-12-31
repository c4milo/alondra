//! Sets the failure of an evaluator, and finds the code that it is about.
const std = @import("std");
const call_finder = @import("call_finder.zig");
const evaluator_module = @import("evaluator.zig");
const failure_module = @import("failure.zig");
const heap_module = @import("../value/heap.zig");
const limits = @import("../limits.zig");
const message = @import("message.zig");
const representation = @import("../value/representation.zig");
const text_builder = @import("../value/text_builder.zig");
const tokenizer = @import("../syntax/tokenizer.zig");
const value_module = @import("../value/value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Failure = failure_module.Failure;
const Frame = evaluator_module.Frame;
const Heap = heap_module.Heap;
const Place = failure_module.Place;
const Position = failure_module.Position;
const Value = value_module.Value;

/// Replaces the last failure, and forgets which part of a call was wrong in it.
fn start(evaluator: *Evaluator, failure: Failure) void {
    evaluator.failure = failure;
    evaluator.wrong_part = .unknown;
}

pub fn fail(evaluator: *Evaluator, comptime template: []const u8, arguments: anytype) Error {
    @branchHint(.cold);
    start(evaluator, .{});
    evaluator.failure.write_message(template, arguments);
    // Without room for the path, the range is that of the whole call.
    evaluator.wrong_part = message.find_wrong(&evaluator.heap, arguments) catch .unknown;
    return error.Failed;
}

pub fn fail_argument(evaluator: *Evaluator, function: []const u8, path: []const message.PathStep, comptime template: []const u8, arguments: anytype) Error {
    @branchHint(.cold);
    const err = if (path.len == 0)
        fail(evaluator, "{f}: ", .{message.function(function)})
    else
        fail(evaluator, "{f}: for parameter {f}: ", .{ message.function(function), message.parameter(path) });
    append(&evaluator.failure, template, arguments);
    return err;
}

/// Adds a text of the host. The formats in it can be any that `print` takes.
fn append(failure: *Failure, comptime template: []const u8, arguments: anytype) void {
    var writer: std.Io.Writer = .fixed(failure.message_storage[failure.message_len..]);
    writer.print(template, arguments) catch {};
    failure.message_len += writer.end;
    failure.spans.starts_with_word = comptime message.is_word_first(template);
}

pub fn fail_value(evaluator: *Evaluator, before: []const u8, value: Value, after: []const u8) Error {
    @branchHint(.cold);
    var builder: text_builder.TextBuilder = .init(&evaluator.heap);
    try representation.write(evaluator, &builder, value);
    return fail(evaluator, "{f}{s}{s}", .{ message.word(before), builder.written(), after });
}

pub fn fail_syntax(evaluator: *Evaluator, place: Place, comptime template: []const u8, arguments: anytype) Error {
    @branchHint(.cold);
    const source = evaluator.source();
    start(evaluator, .{
        .kind = .syntax,
        .position = .find(evaluator.file_name(), source, place.offset),
        .range = place.find_range(source),
    });
    evaluator.failure.write_message(template, arguments);
    return error.Failed;
}

/// Adds a type error at a place of the file that is compiled now.
pub fn add_type_error(evaluator: *Evaluator, place: Place, comptime template: []const u8, arguments: anytype) Heap.Error!void {
    @branchHint(.cold);
    const errors = &evaluator.type_errors;
    if (errors.is_full()) {
        errors.omitted += 1;
        return;
    }
    // `failure` holds the message, cut to its limit, until the heap has a copy.
    start(evaluator, .{});
    evaluator.failure.write_message(template, arguments);
    const text = try evaluator.heap.new_string(evaluator.failure.message());
    const source = evaluator.source();
    errors.append(.{
        .position = .find(evaluator.file_name(), source, place.offset),
        .message = text.text(),
        .range = place.find_range(source),
        .call = place.call,
        .spans = evaluator.failure.spans,
    });
}

/// The failure for the type errors of the files or of the arguments, of which there is at least one.
pub fn fail_types(evaluator: *Evaluator, kind: failure_module.Kind) Error {
    const errors = evaluator.type_errors.all();
    const first = errors[0];
    start(evaluator, .{
        .kind = kind,
        .position = first.position,
        .range = first.range,
        .call = first.call,
        .type_errors = errors,
        .type_errors_omitted = evaluator.type_errors.omitted,
    });
    evaluator.failure.write_message("{s}", .{first.message});
    evaluator.failure.spans = first.spans;
    return error.Failed;
}

/// The failure for a run that the host has cancelled, or that has used all its steps.
pub fn fail_steps(evaluator: *Evaluator) Error {
    @branchHint(.cold);
    if (evaluator.is_cancelled.load(.monotonic)) {
        start(evaluator, .{ .kind = .cancelled });
        evaluator.failure.write_message("the run was cancelled", .{});
        return error.Failed;
    }
    start(evaluator, .{ .kind = .step_limit });
    // Without a limit, only an operation on huge ranges, such as `zip` of nine ranges of 2^61 numbers, needs so many.
    evaluator.failure.write_message("the limit of {d} steps was reached", .{evaluator.options.steps_max orelse std.math.maxInt(u64)});
    return error.Failed;
}

/// Says that the heap is full, when that is why the run stopped.
pub fn explain(evaluator: *Evaluator, err: Error) error{Failed} {
    @branchHint(.cold);
    if (err == error.HeapFull) {
        start(evaluator, .{ .kind = .heap_full });
        evaluator.failure.write_message("the heap of {d} bytes is full", .{evaluator.heap.memory.len});
    }
    return error.Failed;
}

/// Ends a call that Zig code made. When no function of a file has failed in it, no call in a file is wrong.
pub fn leave_call(evaluator: *Evaluator, err: Error) error{Failed} {
    if (evaluator.failure.calls_len == 0) evaluator.wrong_part = .outside;
    return explain(evaluator, err);
}

/// Adds to the failure the calls above `base`, and ends them.
pub fn end_failed_calls(evaluator: *Evaluator, base: [*]Frame) void {
    const failure = &evaluator.failure;
    var ip = evaluator.ip;
    var registers = evaluator.registers;
    var frame = evaluator.frame;
    while (frame != base) : (frame -= 1) {
        const code = frame[0].code;
        code.end_loops(ip, registers);
        if (failure.calls_len < limits.backtrace_max) {
            const offset = code.position_of(ip);
            const position: Position = .find(code.module.name, code.module.source, offset);
            if (failure.calls_len == 0) {
                failure.position = position;
                failure.range = tokenizer.find_range(code.module.source, offset);
                call_finder.find_ranges(evaluator, code, offset);
            }
            failure.calls_storage[failure.calls_len] = .{ .function = code.name.text(), .position = position };
            failure.calls_len += 1;
        }
        // The `ip` of the caller is the instruction after its call.
        ip = frame[0].ip - 1;
        registers = frame[0].registers;
    }
    evaluator.unwind(base);
}
