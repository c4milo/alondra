//! `Evaluator.evaluate_and_call`: runs a file, and calls one of its functions with named arguments of the host.
//!
//! The types of the function are known when the file is compiled, so this checks the arguments before any code runs. Each
//! wrong one is a type error at its parameter.
const std = @import("std");
const checker_call = @import("../check/checker_call.zig");
const code_module = @import("../compile/code.zig");
const conversion = @import("conversion.zig");
const evaluator_module = @import("../run/evaluator.zig");
const function_call = @import("../run/function_call.zig");
const keys = @import("../value/keys.zig");
const list_module = @import("../value/list.zig");
const loading = @import("../run/loading.zig");
const failing = @import("../run/failing.zig");
const message = @import("../run/message.zig");
const object = @import("../value/object.zig");
const reflection = @import("reflection.zig");
const type_module = @import("../types/type.zig");
const value_check = @import("value_check.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Given = function_call.Given;
const Module = code_module.Module;
const Nearest = evaluator_module.Nearest;
const Signature = type_module.Signature;
const Table = @import("../value/table.zig").Table;
const Value = @import("../value/value.zig").Value;

pub fn run(evaluator: *Evaluator, name: []const u8, source: []const u8, function: []const u8, arguments: anytype) Error!Value {
    const module = try loading.compile_all(evaluator, name, source);
    const index = find_function(module, function) orelse return refuse_function(evaluator, module, function);
    const given = write_arguments(evaluator, arguments) catch |err| return refuse_values(evaluator, name, err);
    // Without types, only the call checks the names.
    if (index < module.global_types.len) check(evaluator, module, function, module.global_types[index], given) catch |err| return loading.fail_in(evaluator, name, err);
    try loading.run_module(evaluator, module);
    const value = module.get(function) orelse return refuse_function(evaluator, module, function);
    return function_call.call_value(evaluator, value, given) catch |err| loading.fail_in(evaluator, name, err);
}

/// The index of a global that another file could load too.
fn find_function(module: *const Module, function: []const u8) ?usize {
    const index = module.find(function) orelse return null;
    return if (module.is_exported[index]) index else null;
}

fn refuse_function(evaluator: *Evaluator, module: *const Module, function: []const u8) Error {
    var near: Nearest = .init(function);
    for (module.global_names, module.is_exported) |name, is_exported| {
        // The file can give the name to something else, or not reach its `def`.
        if (is_exported and !std.mem.eql(u8, name.text(), function)) near.consider(name.text());
    }
    const err = if (near.found) |found|
        evaluator.fail("the file defines no function {s} (did you mean {f}?)", .{ function, message.suggestion(found) })
    else
        evaluator.fail("the file defines no function {s}", .{function});
    evaluator.failure.position.file = module.name;
    return err;
}

/// A value of the host that cannot be one of Starlark, such as a dict with a list as a key.
fn refuse_values(evaluator: *Evaluator, name: []const u8, err: Error) Error {
    const failed = loading.fail_in(evaluator, name, err);
    // A full heap keeps its own kind.
    if (evaluator.failure.kind == .evaluation) evaluator.failure.kind = .arguments;
    return failed;
}

// The check.

fn check(evaluator: *Evaluator, module: *const Module, function: []const u8, found: type_module.Type, given: Given) Error!void {
    for (found.members()) |member| {
        if (!is_defined_in(module, member)) return refuse_function(evaluator, module, function);
    }
    const outer = evaluator.compiled;
    evaluator.compiled = .{ .name = module.name, .source = module.source };
    defer evaluator.compiled = outer;
    check_arguments(evaluator, function, found, given) catch |err| {
        // As for the types of a file, a check that ends at a limit does not hide the errors before it.
        if (evaluator.type_errors.count() == 0 or evaluator.failure.kind == .cancelled) return err;
    };
    if (evaluator.type_errors.count() == 0) return;
    evaluator.type_errors.sort_from(0);
    return failing.fail_types(evaluator, .arguments);
}

/// The parameters of a function of another file have their positions in that file.
fn is_defined_in(module: *const Module, member: type_module.Type) bool {
    if (member != .function) return false;
    return std.mem.eql(u8, member.function.file orelse return false, module.name);
}

/// Checks the arguments against each `def` that can have the name, such as one in each branch of an `if`.
fn check_arguments(evaluator: *Evaluator, function: []const u8, found: type_module.Type, given: Given) Error!void {
    var arguments: Table = .{};
    try evaluator.spend(given.names.len);
    for (given.names, given.named) |name_value, value| {
        const name = name_value.cast(object.String);
        const hash = keys.hash_string(name);
        // Only a dict of the host can have a name twice.
        if (try keys.find_text(evaluator, &arguments, hash, name.text()) != null) {
            try failing.add_type_error(evaluator, .at(found.members()[0].function.position), "{f}: got multiple values for parameter {f}", .{ message.function(function), message.argument_name(name.text()) });
        } else try keys.append(evaluator, &arguments, hash, name_value, value);
    }
    for (found.members()) |member| try check_signature(evaluator, function, member.function, &arguments);
}

fn check_signature(evaluator: *Evaluator, function: []const u8, signature: *const Signature, arguments: *const Table) Error!void {
    for (signature.parameters) |parameter| {
        if (!parameter.is_required or try keys.find_text(evaluator, arguments, keys.hash_text(parameter.name), parameter.name) != null) continue;
        try failing.add_type_error(evaluator, .at(parameter.position), "{f}: missing argument for {f}", .{ message.function(function), message.parameter(parameter.name) });
    }
    for (arguments.all()) |argument| {
        const name = argument.key.cast(object.String).text();
        if (checker_call.find_named(signature, name)) |parameter| {
            try value_check.check(evaluator, argument.value, parameter, function, name);
        } else try refuse_name(evaluator, function, signature, name);
    }
}

fn refuse_name(evaluator: *Evaluator, function: []const u8, signature: *const Signature, name: []const u8) Error!void {
    var near: Nearest = .init(name);
    for (signature.parameters) |parameter| {
        if (parameter.kind != .rest) near.consider(parameter.name);
    }
    if (near.found) |found| {
        return failing.add_type_error(evaluator, .at(signature.position), "{f}: unexpected keyword argument {f} (did you mean {f}?)", .{ message.function(function), message.argument_name(name), message.suggestion(found) });
    }
    try failing.add_type_error(evaluator, .at(signature.position), "{f}: unexpected keyword argument {f}", .{ message.function(function), message.argument_name(name) });
}

// The values.

fn write_arguments(evaluator: *Evaluator, arguments: anytype) Error!Given {
    const Host = @TypeOf(arguments);
    if (comptime reflection.is_dict(Host)) return write_entries(evaluator, arguments);
    const fields = @typeInfo(Host).@"struct".fields;
    if (@typeInfo(Host).@"struct".is_tuple and fields.len > 0) @compileError("each argument needs a name, as in .{ .region = \"us-east-1\" }");
    const names = try evaluator.heap.allocate_array(Value, fields.len);
    const values = try evaluator.heap.allocate_array(Value, fields.len);
    inline for (fields, 0..) |field, i| {
        names[i] = .from_object(try evaluator.intern(field.name));
        values[i] = try write(evaluator, @field(arguments, field.name));
    }
    return .{ .positional = &.{}, .names = names, .named = values };
}

fn write_entries(evaluator: *Evaluator, arguments: anytype) Error!Given {
    const names = try evaluator.heap.allocate_array(Value, arguments.entries.len);
    const values = try evaluator.heap.allocate_array(Value, arguments.entries.len);
    for (arguments.entries, names, values) |entry, *name, *value| {
        name.* = .from_object(try evaluator.intern(entry.key));
        value.* = try conversion.write(evaluator, entry.value);
    }
    return .{ .positional = &.{}, .names = names, .named = values };
}

/// The Starlark value for a Zig one, also for a literal, which has a type of its own, such as `comptime_int`.
fn write(evaluator: *Evaluator, argument: anytype) Error!Value {
    const Host = @TypeOf(argument);
    switch (@typeInfo(Host)) {
        .null => return .none,
        .comptime_int => return conversion.write(evaluator, if (argument < 0) @as(i64, argument) else @as(u64, argument)),
        .comptime_float => return conversion.write(evaluator, @as(f64, argument)),
        .enum_literal => return conversion.write(evaluator, @as([]const u8, @tagName(argument))),
        .pointer => |pointer| if (pointer.size == .one) return write_pointer(evaluator, argument),
        else => {},
    }
    // A type that stands for no Starlark type does not compile.
    comptime _ = reflection.type_of(Host, .to_file);
    return conversion.write(evaluator, argument);
}

/// A string literal, or a list as `&.{ "a", "b" }`.
fn write_pointer(evaluator: *Evaluator, argument: anytype) Error!Value {
    const Target = std.meta.Child(@TypeOf(argument));
    const information = @typeInfo(Target);
    if (information == .array) return write(evaluator, @as([]const information.array.child, argument));
    if (information != .@"struct" or !information.@"struct".is_tuple) @compileError("no Starlark type stands for " ++ @typeName(@TypeOf(argument)));
    const list = try list_module.create_with_capacity(&evaluator.heap, information.@"struct".fields.len);
    inline for (argument.*) |item| try list_module.append(&evaluator.heap, list, try write(evaluator, item));
    return .from_object(list);
}
