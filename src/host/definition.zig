//! Gives files functions and types that Zig code declares: `Evaluator.define_function`, `Evaluator.define_type` and
//! `Evaluator.define_module`.
const std = @import("std");
const arguments_module = @import("../run/arguments.zig");
const conversion = @import("conversion.zig");
const evaluator_module = @import("../run/evaluator.zig");
const keys = @import("../value/keys.zig");
const message = @import("../run/message.zig");
const object = @import("../value/object.zig");
const reflection = @import("reflection.zig");
const relations = @import("../types/relations.zig");
const structures = @import("../builtin/structures.zig");
const type_module = @import("../types/type.zig");

const Arguments = arguments_module.Arguments;
const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Signature = type_module.Signature;
const Type = type_module.Type;
const Value = @import("../value/value.zig").Value;

pub fn define_function(evaluator: *Evaluator, name: []const u8, context: anytype, comptime function: anytype) Error!void {
    try evaluator.define(name, try create_function(evaluator, name, context, function));
}

pub fn create_function(evaluator: *Evaluator, name: []const u8, context: anytype, comptime function: anytype) Error!Value {
    return create_adapted(evaluator, name, context, Adapter(@TypeOf(context), function, null));
}

/// A function of a module. Every failure for a wrong argument starts with `full_name`, such as `aws.data.vpc`.
pub fn create_member(evaluator: *Evaluator, comptime full_name: []const u8, context: anytype, comptime function: anytype) Error!Value {
    return create_adapted(evaluator, full_name, context, Adapter(@TypeOf(context), function, full_name));
}

fn create_adapted(evaluator: *Evaluator, name: []const u8, context: anytype, comptime Adapted: type) Error!Value {
    return create_builtin(evaluator, name, Adapted.call, &Adapted.signature, @ptrCast(@constCast(context)));
}

/// The type of a function from `create_member`, for the same name, `Context` and `function`.
pub fn signature_of(comptime full_name: []const u8, comptime Context: type, comptime function: anytype) *const Signature {
    return &Adapter(Context, function, full_name).signature;
}

pub fn define_type(evaluator: *Evaluator, comptime Host: type) Error!void {
    if (comptime reflection.module_of(Host)) |module| @compileError(@typeName(Host) ++ " belongs to the module " ++ module ++ ": use define_module");
    try add_type(evaluator, "define_type", Host);
    if (comptime has_constructor(Host)) try evaluator.define(reflection.name_of(Host), try create_constructor(evaluator, Host));
}

/// The work of Zig at compile time for one module. The default of 1000 is not enough for 26 types.
pub const module_branches_max = 1_000_000;

/// A struct whose fields are the functions that make the values of `types`.
pub fn define_module(evaluator: *Evaluator, comptime name: []const u8, comptime types: anytype) Error!void {
    @setEvalBranchQuota(module_branches_max);
    comptime assert_module(name, types);
    // The types of the first one would keep their names in annotations, and lose their functions.
    if (evaluator.defined.find_text(keys.hash_text(name), name) != null) return evaluator.fail("define_module: {s} is already the name of another value", .{name});
    var names: [types.len]Value = undefined;
    var constructors: [types.len]Value = undefined;
    var count: usize = 0;
    inline for (types) |Host| {
        try add_type(evaluator, "define_module", Host);
        if (comptime !has_constructor(Host)) continue;
        names[count] = .from_object(try evaluator.intern(reflection.short_name_of(Host)));
        constructors[count] = try create_constructor(evaluator, Host);
        count += 1;
    }
    try evaluator.define(name, try create_module_struct(evaluator, names[0..count], constructors[0..count], &Module(types).record));
}

/// A struct with a record of its own. Without one, the checker infers the type of the struct, and stops at
/// `limits.type_parts_max` parts. A module can have more.
pub fn create_module_struct(evaluator: *Evaluator, names: []const Value, values: []const Value, record: *const type_module.Record) Error!Value {
    const module = try structures.create(&evaluator.heap, names, values);
    module.cast(object.Structure).record = record;
    return module;
}

fn assert_module(comptime name: []const u8, comptime types: anytype) void {
    if (std.mem.eql(u8, name, "typing")) @compileError("annotations use the name typing already");
    if (!std.zig.isValidId(name)) @compileError("a file cannot write the name of the module: " ++ name);
    for (types, 0..) |Host, i| {
        for (0..i) |other| if (types[other] == Host) @compileError("the module has a type twice: " ++ @typeName(Host));
        const module = reflection.module_of(Host) orelse "";
        if (!std.mem.eql(u8, module, name)) @compileError(@typeName(Host) ++ " needs the declaration: pub const starlark_module = \"" ++ name ++ "\"");
    }
}

/// The type of a module.
fn Module(comptime types: anytype) type {
    return struct {
        const record: type_module.Record = .{ .name = "module", .fields = fields, .self = &record };

        const fields = blk: {
            @setEvalBranchQuota(module_branches_max);
            var made: []const type_module.Record.Field = &.{};
            for (types) |Host| {
                if (has_constructor(Host)) made = made ++ .{type_module.Record.Field{ .name = reflection.short_name_of(Host), .type = .{ .function = &Constructor(Host).signature } }};
            }
            break :blk made;
        };
    };
}

/// Lets annotations use the name of the type. `function` is the caller, for the failure.
fn add_type(evaluator: *Evaluator, comptime function: []const u8, comptime Host: type) Error!void {
    const name = comptime reflection.name_of(Host);
    const Holder = struct {
        const self = reflection.type_of(Host, .to_file);
    };
    if (evaluator.find_type(name)) |known| {
        if (!relations.is_equal(known, Holder.self)) return evaluator.fail(function ++ ": {s} is already the name of another type", .{name});
    }
    try evaluator.types.put_string(&evaluator.heap, try evaluator.intern(name), .from_object(&Holder.self));
}

/// Only the host makes a handle.
fn has_constructor(comptime Host: type) bool {
    return @typeInfo(Host) == .@"struct" and !reflection.is_handle(Host);
}

fn create_constructor(evaluator: *Evaluator, comptime Host: type) Error!Value {
    return create_builtin(evaluator, reflection.short_name_of(Host), Constructor(Host).call, &Constructor(Host).signature, null);
}

fn create_builtin(evaluator: *Evaluator, name: []const u8, call: object.Builtin.Call, signature: *const Signature, context: ?*anyopaque) Error!Value {
    const kept = (try evaluator.intern(name)).text();
    const builtin = try evaluator.heap.create(object.Builtin, 0, .init(kept, call));
    builtin.signature = signature;
    builtin.context = context;
    return .from_object(builtin);
}

/// A function that makes a value of the type from its fields.
fn Constructor(comptime Host: type) type {
    return struct {
        const signature: Signature = .{ .parameters = &reflection.Record(Host).parameters, .result = reflection.type_of(Host, .to_file), .is_constructor = true };

        fn call(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
            return conversion.write(evaluator, try read_fields(Host, evaluator, arguments));
        }
    };
}

/// The function of the host as one that reads the arguments of a call.
fn Adapter(comptime Context: type, comptime function: anytype, comptime full_name: ?[]const u8) type {
    const information = @typeInfo(@TypeOf(function)).@"fn";
    if (information.params.len != 3) @compileError("a function for Starlark takes the context, the evaluator and a struct with its parameters");
    const Parameters = information.params[2].type.?;
    const Result = @typeInfo(information.return_type.?).error_union.payload;
    return struct {
        const signature: Signature = .{ .parameters = &reflection.Record(Parameters).parameters, .result = reflection.type_of(Result, .to_file), .full_name = full_name };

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
    if (arguments.positional.len > 0) return evaluator.fail("{f}: takes named arguments only", .{message.function(arguments.name())});
    const names = comptime blk: {
        var made: [fields.len][]const u8 = undefined;
        for (&made, fields) |*name, field| name.* = field.name ++ "?";
        const known = made;
        break :blk known;
    };
    const values = try arguments.bind(evaluator, &names);
    var made: Host = undefined;
    inline for (fields, 0..) |field, i| {
        if (values[i] != .unbound) {
            @field(made, field.name) = try conversion.read(field.type, evaluator, values[i], &.{ .function = arguments.name(), .step = .{ .name = field.name } });
        } else if (comptime field.defaultValue()) |default| {
            @field(made, field.name) = default;
        } else return evaluator.fail("{f}: missing argument for {f}", .{ message.function(arguments.name()), message.parameter(field.name) });
    }
    return made;
}
