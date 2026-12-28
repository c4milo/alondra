//! Gives files functions and types that Zig code declares: `Evaluator.define_function` and `Evaluator.define_type`.
const std = @import("std");
const arguments_module = @import("../run/arguments.zig");
const conversion = @import("conversion.zig");
const evaluator_module = @import("../run/evaluator.zig");
const object = @import("../value/object.zig");
const reflection = @import("reflection.zig");
const relations = @import("../types/relations.zig");
const type_module = @import("../types/type.zig");

const Arguments = arguments_module.Arguments;
const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Signature = type_module.Signature;
const Type = type_module.Type;
const Value = @import("../value/value.zig").Value;

pub fn define_function(evaluator: *Evaluator, name: []const u8, context: anytype, comptime function: anytype) Error!void {
    const Adapted = Adapter(@TypeOf(context), function);
    try define_builtin(evaluator, name, Adapted.call, &Adapted.signature, @ptrCast(@constCast(context)));
}

pub fn define_type(evaluator: *Evaluator, comptime Host: type) Error!void {
    const name = comptime reflection.name_of(Host);
    const Holder = struct {
        const self = reflection.type_of(Host, .to_file);
    };
    if (evaluator.find_type(name)) |known| {
        if (!relations.is_equal(known, Holder.self)) return evaluator.fail("define_type: {s} is already the name of another type", .{name});
    }
    try evaluator.types.put_string(&evaluator.heap, try evaluator.intern(name), .from_object(&Holder.self));
    // Only the host makes a handle.
    if (@typeInfo(Host) == .@"struct" and comptime !reflection.is_handle(Host)) try define_builtin(evaluator, name, Constructor(Host).call, &Constructor(Host).signature, null);
}

fn define_builtin(evaluator: *Evaluator, name: []const u8, call: object.Builtin.Call, signature: *const Signature, context: ?*anyopaque) Error!void {
    const kept = (try evaluator.intern(name)).text();
    const builtin = try evaluator.heap.create(object.Builtin, 0, .init(kept, call));
    builtin.signature = signature;
    builtin.context = context;
    try evaluator.define(kept, .from_object(builtin));
}

/// A function that makes a value of the type from its fields.
fn Constructor(comptime Host: type) type {
    return struct {
        const signature: Signature = .{ .parameters = &reflection.Record(Host).parameters, .result = reflection.type_of(Host, .to_file) };

        fn call(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
            return conversion.write(evaluator, try read_fields(Host, evaluator, arguments));
        }
    };
}

/// The function of the host as one that reads the arguments of a call.
fn Adapter(comptime Context: type, comptime function: anytype) type {
    const information = @typeInfo(@TypeOf(function)).@"fn";
    if (information.params.len != 3) @compileError("a function for Starlark takes the context, the evaluator and a struct with its parameters");
    const Parameters = information.params[2].type.?;
    const Result = @typeInfo(information.return_type.?).error_union.payload;
    return struct {
        const signature: Signature = .{ .parameters = &reflection.Record(Parameters).parameters, .result = reflection.type_of(Result, .to_file) };

        fn call(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
            const parameters = try read_fields(Parameters, evaluator, arguments);
            const context: Context = @ptrCast(@alignCast(arguments.function.context.?));
            return conversion.write(evaluator, try function(context, evaluator, parameters));
        }
    };
}

/// The struct whose fields are the named arguments of the call.
fn read_fields(comptime Host: type, evaluator: *Evaluator, arguments: *const Arguments) Error!Host {
    const fields = @typeInfo(Host).@"struct".fields;
    if (arguments.positional.len > 0) return evaluator.fail("{s}: takes named arguments only", .{arguments.name()});
    const names = comptime blk: {
        var made: [fields.len][]const u8 = undefined;
        for (&made, fields) |*name, field| name.* = field.name ++ "?";
        const known = made;
        break :blk known;
    };
    const values = try arguments.bind(evaluator, &names);
    const start: conversion.Path = .{ .step = .{ .function = arguments.name() } };
    var made: Host = undefined;
    inline for (fields, 0..) |field, i| {
        if (values[i] != .unbound) {
            @field(made, field.name) = try conversion.read(field.type, evaluator, values[i], &.{ .outer = &start, .step = .{ .field = field.name } });
        } else if (comptime field.defaultValue()) |default| {
            @field(made, field.name) = default;
        } else return evaluator.fail("{s}: missing argument for {s}", .{ arguments.name(), field.name });
    }
    return made;
}
