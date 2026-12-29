//! The type of the values that a Zig type stands for. A struct becomes a record, an enum a choice of texts, and an
//! optional a union with `None`.
const std = @import("std");
const limits = @import("../limits.zig");
const type_module = @import("../types/type.zig");
const value_module = @import("../value/value.zig");

const Parameter = type_module.Parameter;
const Type = type_module.Type;
const Value = value_module.Value;

/// A dict as a Zig value: its entries in their order.
pub fn Dict(comptime Key: type, comptime Item: type) type {
    return struct {
        entries: []const Entry,

        pub const Entry = struct { key: Key, value: Item };
        pub const is_dict = true;
    };
}

/// Stands for something of the host, such as a resource that does not exist yet, or a secret. A file can pass it on and
/// compare it. Only the host can read `index`, which says what the handle stands for.
///
/// Annotations and messages use the name of `Target`. Handles of different targets have different types.
pub fn Handle(comptime Target: type) type {
    return struct {
        index: u32,

        pub const is_handle = true;
        pub const handle_type: type_module.Handle = .{ .name = name_of(Target), .self = &handle_type };
    };
}

pub fn is_handle(comptime Host: type) bool {
    return @typeInfo(Host) == .@"struct" and @hasDecl(Host, "is_handle");
}

pub fn is_dict(comptime Host: type) bool {
    return @typeInfo(Host) == .@"struct" and @hasDecl(Host, "is_dict");
}

/// A slice of constant bytes is a string, and any other slice is a list.
pub fn is_text(comptime Host: type) bool {
    if (@typeInfo(Host) != .pointer) return false;
    const pointer = @typeInfo(Host).pointer;
    return pointer.size == .slice and pointer.is_const and pointer.child == u8;
}

/// Which way a value goes. The two differ for a float, because a file can write 1 for 1.0.
pub const Direction = enum { to_host, to_file };

pub fn type_of(comptime Host: type, comptime direction: Direction) Type {
    return comptime find_type(Host, direction);
}

fn find_type(comptime Host: type, comptime direction: Direction) Type {
    if (Host == Value) return .any;
    if (is_text(Host)) return .string;
    return switch (@typeInfo(Host)) {
        .void => .none,
        .bool => .boolean,
        .int => |int| if (int.bits <= @bitSizeOf(u64)) .integer else refuse(Host),
        .float => if (direction == .to_file) .float else .{ .one_of = &.{ .members = &.{ .float, .integer } } },
        .optional => |optional| optional_of(optional.child, direction),
        .pointer => list_of(Host, direction),
        .@"enum" => .{ .choice = &Choice(Host).choice },
        .@"struct" => if (is_handle(Host))
            .{ .handle = &Host.handle_type }
        else if (is_dict(Host))
            .{ .dict = &entry_of(Host, direction) }
        else
            .{ .record = &Record(Host).record },
        else => refuse(Host),
    };
}

fn list_of(comptime Host: type, comptime direction: Direction) Type {
    const pointer = @typeInfo(Host).pointer;
    if (pointer.size != .slice or !pointer.is_const) refuse(Host);
    return .{ .list = &Holder(pointer.child, direction).self };
}

fn refuse(comptime Host: type) noreturn {
    @compileError("no Starlark type stands for " ++ @typeName(Host));
}

fn Holder(comptime Host: type, comptime direction: Direction) type {
    return struct {
        const self = type_of(Host, direction);
    };
}

fn optional_of(comptime Child: type, comptime direction: Direction) Type {
    const inner = type_of(Child, direction);
    if (inner == .any) return .any;
    const members = inner.members() ++ [_]Type{.none};
    return .{ .one_of = &.{ .members = members } };
}

fn entry_of(comptime Host: type, comptime direction: Direction) type_module.Entry {
    const fields = @typeInfo(Host.Entry).@"struct".fields;
    return .{ .key = type_of(fields[0].type, direction), .value = type_of(fields[1].type, direction) };
}

/// The last part of the name of the type, such as `Check` for `main.Check`. A handle has the name of its target.
pub fn name_of(comptime Host: type) []const u8 {
    return comptime if (is_handle(Host)) Host.handle_type.name else find_name(Host);
}

fn find_name(comptime Host: type) []const u8 {
    const full = @typeName(Host);
    const start = if (std.mem.findScalarLast(u8, full, '.')) |dot| dot + 1 else 0;
    const name = full[start..];
    for (name) |byte| {
        if (!std.ascii.isAlphanumeric(byte) and byte != '_') @compileError("a type for Starlark needs a name of its own: " ++ full);
    }
    return name;
}

fn Choice(comptime Host: type) type {
    return struct {
        const choice: type_module.Choice = .{ .name = name_of(Host), .texts = std.meta.fieldNames(Host), .self = &choice };
    };
}

/// The record of a Zig struct, and the parameters of a function that takes its fields as named arguments. A field
/// with a default is optional.
pub fn Record(comptime Host: type) type {
    const members = @typeInfo(Host).@"struct".fields;
    if (members.len > limits.parameters_max) @compileError(@typeName(Host) ++ " has too many fields");
    return struct {
        pub const record: type_module.Record = .{ .name = name_of(Host), .fields = &fields, .self = &record };

        const fields: [members.len]type_module.Record.Field = blk: {
            var made: [members.len]type_module.Record.Field = undefined;
            for (&made, members) |*field, member| {
                field.* = .{ .name = member.name, .type = type_of(member.type, .to_file), .is_required = member.default_value_ptr == null };
            }
            break :blk made;
        };

        pub const parameters: [members.len]Parameter = blk: {
            var made: [members.len]Parameter = undefined;
            for (&made, fields, members) |*parameter, field, member| {
                parameter.* = .{ .name = field.name, .type = type_of(member.type, .to_host), .kind = .named, .is_required = field.is_required };
            }
            break :blk made;
        };
    };
}

test "a Zig type has a Starlark type" {
    const Scheme = enum { http, https };
    const Check = struct { path: []const u8, every: ?u32 = null, schemes: []const Scheme = &.{}, tags: Dict([]const u8, f64) };
    var buffer: [64]u8 = undefined;
    const record = type_of(Check, .to_file).record;
    try std.testing.expectEqualStrings("Check", record.name);
    try std.testing.expect(record.find("path").?.is_required and !record.find("every").?.is_required);
    try std.testing.expectEqualStrings("int | None", try std.fmt.bufPrint(&buffer, "{f}", .{record.find("every").?.type}));
    try std.testing.expectEqualStrings("list[Scheme]", try std.fmt.bufPrint(&buffer, "{f}", .{record.find("schemes").?.type}));
    try std.testing.expectEqualStrings("dict[str, float]", try std.fmt.bufPrint(&buffer, "{f}", .{record.find("tags").?.type}));
    try std.testing.expectEqualStrings("dict[str, float | int]", try std.fmt.bufPrint(&buffer, "{f}", .{Record(Check).parameters[3].type}));
}
