//! A module with functions of the host, such as `aws.data` with the function `aws.data.vpc`.
const std = @import("std");
const definition = @import("definition.zig");
const evaluator_module = @import("../run/evaluator.zig");
const type_module = @import("../types/type.zig");

const module_branches_max = definition.module_branches_max;

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Record = type_module.Record;
const Type = type_module.Type;
const Value = @import("../value/value.zig").Value;

/// Makes a module for `Evaluator.define`. Each field of `members` is a function as `Evaluator.define_function` takes it, or a
/// struct with the members of a module inside this one. `context` is the first argument of every function. A failure
/// for a wrong argument starts with the full name of the function, such as `aws.data.vpc`, so give `name` the name that the
/// file uses.
pub fn create_module(evaluator: *Evaluator, comptime name: []const u8, context: anytype, comptime members: anytype) Error!Value {
    @setEvalBranchQuota(module_branches_max);
    // The Debug backend of Zig 0.16 for x86-64 crashes on a variable with the fields themselves.
    const field_names = comptime std.meta.fieldNames(@TypeOf(members));
    var names: [field_names.len]Value = undefined;
    var values: [field_names.len]Value = undefined;
    inline for (field_names, &names, &values) |field_name, *kept_name, *value| {
        const member = @field(members, field_name);
        const full_name = name ++ "." ++ field_name;
        kept_name.* = .from_object(try evaluator.intern(field_name));
        value.* = if (comptime is_function(full_name, member))
            try definition.create_member(evaluator, full_name, context, member)
        else
            try create_module(evaluator, full_name, context, member);
    }
    return definition.create_module_struct(evaluator, &names, &values, &Module(name, @TypeOf(context), members).record);
}

/// Whether the member is a function, and not a module.
fn is_function(comptime name: []const u8, comptime member: anytype) bool {
    return switch (@typeInfo(@TypeOf(member))) {
        .@"fn" => true,
        .@"struct" => false,
        else => @compileError(name ++ " is no function and no struct of functions"),
    };
}

/// The type of a module.
fn Module(comptime name: []const u8, comptime Context: type, comptime members: anytype) type {
    return struct {
        const record: Record = .{ .name = "module", .fields = &fields, .self = &record };

        const fields = blk: {
            @setEvalBranchQuota(module_branches_max);
            const member_fields = @typeInfo(@TypeOf(members)).@"struct".fields;
            var made: [member_fields.len]Record.Field = undefined;
            for (&made, member_fields) |*field, member| field.* = .{ .name = member.name, .type = type_of(name ++ "." ++ member.name, Context, @field(members, member.name)) };
            const known = made;
            break :blk known;
        };
    };
}

fn type_of(comptime name: []const u8, comptime Context: type, comptime member: anytype) Type {
    if (is_function(name, member)) return .{ .function = definition.signature_of(name, Context, member) };
    return .{ .record = &Module(name, Context, member).record };
}
