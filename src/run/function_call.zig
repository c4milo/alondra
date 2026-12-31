//! Calls of functions: the frame of a call, and how arguments find their parameters.
const std = @import("std");
const arguments_module = @import("arguments.zig");
const code_module = @import("../compile/code.zig");
const dispatch = @import("dispatch.zig");
const dispatch_calls = @import("dispatch_calls.zig");
const evaluator_module = @import("evaluator.zig");
const failing = @import("failing.zig");
const instruction_module = @import("../compile/instruction.zig");
const iteration = @import("../value/iteration.zig");
const keys = @import("../value/keys.zig");
const limits = @import("../limits.zig");
const message = @import("message.zig");
const object = @import("../value/object.zig");
const table_scan = @import("../value/table_scan.zig");
const value_module = @import("../value/value.zig");

const Arguments = arguments_module.Arguments;
const Code = code_module.Code;
const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Value = value_module.Value;

/// The arguments of one call, in the order of the source.
pub const Given = struct {
    positional: []const Value,
    /// The names of the named arguments, each a string.
    names: []const Value = &.{},
    named: []const Value = &.{},
};

// Frames.

/// Whether there is room for the call, and the function does not run already.
pub inline fn can_enter(evaluator: *const Evaluator, code: *const Code, base: [*]Value) bool {
    const frames_end = evaluator.frames.ptr + limits.frames_max;
    return !code.is_active and evaluator.frame != frames_end and !evaluator.must_stop() and fits_stack(evaluator, code, base);
}

/// Whether the registers of the call, which start at `base`, end inside the stack.
inline fn fits_stack(evaluator: *const Evaluator, code: *const Code, base: [*]const Value) bool {
    const stack_end = @intFromPtr(evaluator.stack.ptr) + limits.stack_registers_max * @sizeOf(Value);
    return @intFromPtr(base) + @as(usize, code.registers_len) * @sizeOf(Value) <= stack_end;
}

pub fn refuse_entry(evaluator: *Evaluator, code: *const Code) Error {
    @branchHint(.cold);
    if (code.is_active) return evaluator.fail("function {f} called recursively", .{message.function(code.name.text())});
    if (evaluator.must_stop()) return evaluator.fail_steps();
    return evaluator.fail("stack overflow: the calls nest too deep", .{});
}

/// Starts the call, whose registers start at `base`. The caller has asked `can_enter`.
pub inline fn enter(evaluator: *Evaluator, code: *Code, base: [*]const Value, frame: evaluator_module.Frame) void {
    std.debug.assert(!code.is_active);
    std.debug.assert(evaluator.frame != evaluator.frames.ptr + limits.frames_max);
    std.debug.assert(fits_stack(evaluator, code, base));
    evaluator.steps_left -= 1;
    code.is_active = true;
    evaluator.frame += 1;
    evaluator.frame[0] = frame;
    evaluator.globals = code.module.globals;
}

/// Ends the innermost call, and returns its frame. The next call overwrites the frame.
pub inline fn leave(evaluator: *Evaluator) *const evaluator_module.Frame {
    std.debug.assert(evaluator.frame != evaluator.frames.ptr);
    const frame = &evaluator.frame[0];
    frame.code.is_active = false;
    evaluator.globals = frame.globals;
    evaluator.frame -= 1;
    return frame;
}

/// The object of a nested function. Its defaults lie at `values`, and then its shared variables.
pub fn create(evaluator: *Evaluator, code: *Code, values: [*]const Value) Error!Value {
    const defaults_len = std.mem.countScalar(bool, code.has_default, true);
    const len = defaults_len + code.captured_names.len;
    const function = try evaluator.heap.create(object.Function, len * @sizeOf(Value), .{ .defaults_len = @intCast(defaults_len), .code = code });
    for (function.defaults()[0..len], values) |*slot, value| slot.* = value;
    return .from_object(function);
}

/// Calls any function, from Zig, and waits for its result.
pub fn call_value(evaluator: *Evaluator, callee: Value, given: Given) Error!Value {
    if (callee.as(object.Function)) |function| return call_starlark(evaluator, function, given);
    if (callee.as(object.Builtin)) |builtin| {
        return builtin.call(evaluator, &.{ .function = builtin, .positional = given.positional, .names = given.names, .named = given.named });
    }
    if (callee.as(object.BoundMethod)) |bound| {
        return bound.method.call(evaluator, &.{ .function = bound.method, .receiver = bound.receiver, .positional = given.positional, .names = given.names, .named = given.named });
    }
    return evaluator.fail("invalid call of non-function ({f})", .{message.callee(callee.type_name())});
}

fn call_starlark(evaluator: *Evaluator, function: *object.Function, given: Given) Error!Value {
    if (evaluator.reentries == limits.reentries_max) return evaluator.fail("stack overflow: too many built-in functions call back", .{});
    evaluator.reentry_ips[evaluator.reentries] = evaluator.ip;
    evaluator.reentries += 1;
    // The built-in function that made the call can still ask for its own position.
    defer {
        evaluator.reentries -= 1;
        evaluator.ip = evaluator.reentry_ips[evaluator.reentries];
    }
    const stack_top = evaluator.stack_top;
    defer evaluator.stack_top = stack_top;
    const base = stack_top + 1;
    try prepare(evaluator, function, given, base);
    return run(evaluator, function.code, base);
}

/// Runs the code from its start, with its parameters in place, until it returns.
pub fn run(evaluator: *Evaluator, code: *Code, base: [*]Value) Error!Value {
    var result: Value = .unbound;
    const outer = evaluator.frame;
    enter(evaluator, code, base, .{
        .code = code,
        .ip = &dispatch.halt_code,
        .registers = base,
        .constants = code.constants.ptr,
        .globals = evaluator.globals,
        .destination = &result,
    });
    if (dispatch.run(code.instructions.ptr, base, code.constants.ptr, evaluator) == .failed) {
        failing.end_failed_calls(evaluator, outer);
        return error.Failed;
    }
    std.debug.assert(evaluator.frame == outer and result != .unbound);
    return result;
}

// Arguments.

/// Puts one value on the stack above those of the running function.
fn push(evaluator: *Evaluator, value: Value) Error!void {
    if (@intFromPtr(evaluator.stack_top) >= @intFromPtr(evaluator.stack.ptr + evaluator.stack.len)) return evaluator.fail("stack overflow: too many arguments", .{});
    evaluator.stack_top[0] = value;
    evaluator.stack_top += 1;
}

/// The arguments that lie at `first`: `count` positional ones, then the named ones, `*rest` and `**options`.
/// The last two are spread out on the stack.
pub fn gather(evaluator: *Evaluator, first: [*]Value, count: usize, shape: instruction_module.CallShape, constants: [*]const Value) Error!Given {
    const named = first[count..][0..shape.named_len];
    const names: []const Value = if (shape.named_len == 0) &.{} else constants[shape.names].cast(object.Tuple).slice();
    std.debug.assert(names.len == named.len);
    var given: Given = .{ .positional = first[0..count], .names = names, .named = named };
    var next = first + count + shape.named_len;
    if (shape.has_rest) {
        given.positional = try spread_rest(evaluator, given.positional, next[0]);
        next += 1;
    }
    if (shape.has_options) try spread_options(evaluator, &given, next[0]);
    return given;
}

fn spread_rest(evaluator: *Evaluator, positional: []const Value, rest: Value) Error![]const Value {
    if (!iteration.is_iterable(rest)) return evaluator.fail("argument after * must be iterable, not {f}", .{message.rest(rest.type_name())});
    const start = evaluator.stack_top;
    for (positional) |argument| try push(evaluator, argument);
    var iterator: iteration.Iterator = try .init(evaluator, rest, "call");
    defer iterator.end();
    while (try iterator.next()) |argument| try push(evaluator, argument);
    return start[0 .. evaluator.stack_top - start];
}

fn spread_options(evaluator: *Evaluator, given: *Given, options: Value) Error!void {
    const dict = options.as(object.Dict) orelse return evaluator.fail("argument after ** must be a mapping, not {f}", .{message.options(options.type_name())});
    for (given.names) |name| {
        const text = name.cast(object.String).text();
        if (try keys.find_text(evaluator, &dict.table, keys.hash_string(name.cast(object.String)), text) != null) return evaluator.fail("multiple values for parameter \"{f}\"", .{message.argument_name(text)});
    }
    try table_scan.spend_entries(evaluator, &dict.table);
    const start = evaluator.stack_top;
    const count = given.names.len + dict.table.count;
    for (given.names) |name| try push(evaluator, name);
    for (dict.table.all()) |*entry| {
        if (entry.key == .unbound) continue;
        if (!entry.key.is_kind(.string)) return evaluator.fail("keywords must be strings, not {f}", .{message.options(entry.key.type_name())});
        try push(evaluator, entry.key);
    }
    for (given.named) |argument| try push(evaluator, argument);
    for (dict.table.all()) |*entry| {
        if (entry.key != .unbound) try push(evaluator, entry.value);
    }
    std.debug.assert(evaluator.stack_top == start + 2 * count);
    given.names = start[0..count];
    given.named = start[count..][0..count];
}

/// Puts the function and its arguments at `base`, as the code expects them.
pub fn prepare(evaluator: *Evaluator, function: *object.Function, given: Given, base: [*]Value) Error!void {
    const code = function.code;
    if (!can_enter(evaluator, code, base)) return refuse_entry(evaluator, code);
    (base - 1)[0] = .from_object(function);
    const parameters = base[0..code.parameters_len];
    const positional_len = @min(given.positional.len, code.positional_len);
    if (given.positional.len > code.positional_len and !code.has_rest) return refuse_count(evaluator, code, given);
    for (parameters[0..positional_len], given.positional[0..positional_len]) |*parameter, argument| parameter.* = argument;
    for (parameters[positional_len..]) |*parameter| parameter.* = .unbound;
    if (code.has_rest) base[code.rest_register()] = .from_object(try evaluator.heap.new_tuple(given.positional[positional_len..]));
    try bind_named(evaluator, code, given, base);
    fill_defaults(function, parameters);
    for (parameters) |parameter| {
        if (parameter == .unbound) return refuse_missing(evaluator, code, parameters);
    }
    dispatch_calls.clear_variables(code, base);
}

fn refuse_count(evaluator: *Evaluator, code: *const Code, given: Given) Error {
    const name = code.name.text();
    if (code.parameters_len == 0 and !code.has_options) {
        return evaluator.fail("function {f} accepts no arguments ({d} given)", .{ message.function(name), given.positional.len + given.names.len });
    }
    const bound: []const u8 = if (code.required_len < code.positional_len) "at most " else "";
    const plural: []const u8 = if (code.positional_len == 1) "" else "s";
    return evaluator.fail("function {f} accepts {s}{d} positional argument{s} ({d} given)", .{ message.function(name), bound, code.positional_len, plural, given.positional.len });
}

fn bind_named(evaluator: *Evaluator, code: *const Code, given: Given, base: [*]Value) Error!void {
    const options = if (code.has_options) try evaluator.heap.create(object.Dict, 0, .{}) else null;
    if (options) |dict| base[code.options_register()] = .from_object(dict);
    var search: ParameterSearch = .{ .evaluator = evaluator, .names = code.local_names[0..code.parameters_len] };
    for (given.names, given.named) |name_value, argument| {
        const name = name_value.cast(object.String);
        if (try search.find(name)) |index| {
            if (base[index] != .unbound) return evaluator.fail("function {f} got multiple values for parameter \"{f}\"", .{ message.function(code.name.text()), message.argument_name(name.text()) });
            base[index] = argument;
            continue;
        }
        const dict = options orelse return refuse_name(evaluator, code, given, name);
        const hash = keys.hash_string(name);
        if (try keys.find_text(evaluator, &dict.table, hash, name.text()) != null) return evaluator.fail("function {f} got multiple values for parameter \"{f}\"", .{ message.function(code.name.text()), message.argument_name(name.text()) });
        try keys.append(evaluator, &dict.table, hash, name_value, argument);
    }
    // The names can take the steps that `can_enter` saw, and `enter` needs one.
    if (evaluator.must_stop()) return evaluator.fail_steps();
}

fn refuse_name(evaluator: *Evaluator, code: *const Code, given: Given, name: *const object.String) Error {
    if (code.parameters_len == 0 and !code.has_rest) return refuse_count(evaluator, code, given);
    return evaluator.fail("function {f} got an unexpected keyword argument {f}", .{ message.function(code.name.text()), message.argument_name(name.text()) });
}

/// Finds the parameters that the named arguments of one call give.
const ParameterSearch = struct {
    evaluator: *Evaluator,
    names: []const *object.String,
    /// The comparisons of texts in this call, without those that a step has counted.
    comparisons: usize = 0,

    /// The first comparisons of a call are free, so that most calls take one step.
    const comparisons_free = 256;
    /// The comparisons that count as one step.
    const step_comparisons = 8;

    fn find(search: *ParameterSearch, name: *const object.String) Error!?usize {
        // Equal names of the sources are one object, so in most calls it is enough to compare addresses.
        for (search.names, 0..) |known, index| {
            if (known == name) return index;
        }
        const found = try search.find_text(name.text());
        try search.spend_comparisons(if (found) |index| index + 1 else search.names.len);
        return found;
    }

    fn find_text(search: *const ParameterSearch, text: []const u8) Error!?usize {
        for (search.names, 0..) |known, index| {
            if (known.text().len != text.len) continue;
            try search.evaluator.spend_bytes(text.len);
            if (std.mem.eql(u8, known.text(), text)) return index;
        }
        return null;
    }

    fn spend_comparisons(search: *ParameterSearch, count: usize) Error!void {
        search.comparisons += count;
        const uncounted = search.comparisons -| comparisons_free;
        if (uncounted < step_comparisons) return;
        try search.evaluator.spend(uncounted / step_comparisons);
        search.comparisons = comparisons_free + uncounted % step_comparisons;
    }
};

fn fill_defaults(function: *const object.Function, parameters: []Value) void {
    if (function.defaults_len == 0) return;
    var next: usize = 0;
    for (parameters, function.code.has_default) |*parameter, has_default| {
        if (!has_default) continue;
        if (parameter.* == .unbound) parameter.* = function.defaults()[next];
        next += 1;
    }
    std.debug.assert(next == function.defaults_len);
}

fn refuse_missing(evaluator: *Evaluator, code: *const Code, parameters: []const Value) Error {
    var names: [limits.message_bytes_max / 2]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&names);
    var count: usize = 0;
    for (parameters, code.local_names[0..parameters.len]) |parameter, name| {
        if (parameter != .unbound) continue;
        // A list of names that is too long is cut.
        writer.print("{s}{s}", .{ if (count == 0) "" else ", ", name.text() }) catch {};
        count += 1;
    }
    const plural: []const u8 = if (count > 1) "s" else "";
    return evaluator.fail("function {f} missing {d} argument{s} ({s})", .{ message.function(code.name.text()), count, plural, writer.buffered() });
}
