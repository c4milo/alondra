//! The type of the values that a Zig type stands for. A struct becomes a record, an enum a choice of texts, an
//! optional a union with `None`, and a tagged union a union of the types of its variants.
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
///
/// With `pub const is_formattable = false` in `Target`, `%` and `format` fail for the handle, also inside a list or another
/// collection. Without it, or without its `pub`, they write only the name, such as `<Secret>`.
pub fn Handle(comptime Target: type) type {
    return struct {
        index: u32,

        pub const is_handle = true;
        pub const target_module = module_of(Target);
        pub const handle_type: type_module.Handle = .{ .name = name_of(Target), .self = &handle_type, .is_formattable = is_formattable(Target) };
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
            .{ .dict = &EntryHolder(Host, direction).entry }
        else
            .{ .record = &Record(Host).record },
        .@"union" => union_of(Host, direction),
        else => refuse(Host),
    };
}

/// The work of Zig at compile time for one union. `find_mistake` compares each two variants, and the default of 1000
/// is enough for ten of them.
const union_branches_max = 1_000_000;

fn union_of(comptime Host: type, comptime direction: Direction) Type {
    @setEvalBranchQuota(union_branches_max);
    if (find_mistake(Host)) |mistake| @compileError(@typeName(Host) ++ ": " ++ mistake);
    var members: []const Type = &.{};
    for (@typeInfo(Host).@"union".fields) |variant| members = members ++ type_of(variant.type, direction).members();
    if (members.len == 1) return members[0];
    const all = members;
    return .{ .one_of = &.{ .members = all } };
}

/// Why no Starlark type stands for the union, or null when one does. The type of a value must select its variant, so
/// the types of two variants cannot overlap.
fn find_mistake(comptime Host: type) ?[]const u8 {
    const information = @typeInfo(Host).@"union";
    if (information.tag_type == null) return "a union for Starlark needs a tag, as in union(enum)";
    if (information.fields.len == 0) return "a union for Starlark needs a variant";
    for (information.fields, 0..) |variant, i| {
        if (variant.type == void) return "the variant " ++ variant.name ++ " has no type: for None, make the union optional";
        if (variant.type == Value) return "the variant " ++ variant.name ++ " takes any value: use alondra.Value in place of the union";
        if (@typeInfo(variant.type) == .optional) return "the variant " ++ variant.name ++ " is optional: for None, make the union optional";
        for (information.fields[0..i]) |other| {
            if (overlap(type_of(other.type, .to_host), type_of(variant.type, .to_host))) {
                return "the variants " ++ other.name ++ " and " ++ variant.name ++ " can take the same value";
            }
        }
    }
    return null;
}

fn overlap(left: Type, right: Type) bool {
    for (left.members()) |member| {
        if (accepts(right, member)) return true;
    }
    return false;
}

/// Whether a type of the host accepts a value of the type `found`. This ignores the types of elements, because an empty
/// collection has none.
pub fn accepts(wanted: Type, found: Type) bool {
    for (wanted.members()) |member| {
        const is_taken = switch (member) {
            .string, .choice => found == .string or found == .choice,
            .record => |record| found == .record and found.record == record,
            .handle => |handle| found == .handle and found.handle == handle,
            else => std.meta.activeTag(found) == member,
        };
        if (is_taken) return true;
    }
    return false;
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

/// Zig finds `entry` only when it needs it, so a type that holds itself in a dict gets the same error as one in a list.
fn EntryHolder(comptime Host: type, comptime direction: Direction) type {
    return struct {
        const entry = entry_of(Host, direction);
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

/// The name that annotations and messages use, such as `Check`, or `monitor.Check` for a type of the module `monitor`. A
/// handle has the name of its target.
pub fn name_of(comptime Host: type) []const u8 {
    if (comptime is_handle(Host)) return Host.handle_type.name;
    return comptime if (module_of(Host)) |module| module ++ "." ++ find_name(Host) else find_name(Host);
}

/// The module that the type declares as its own, or null. A handle has the module of its target.
pub fn module_of(comptime Host: type) ?[]const u8 {
    if (is_handle(Host)) return Host.target_module;
    return switch (@typeInfo(Host)) {
        .@"struct", .@"enum", .@"union", .@"opaque" => if (@hasDecl(Host, "starlark_module")) Host.starlark_module else null,
        else => null,
    };
}

fn is_formattable(comptime Target: type) bool {
    return switch (@typeInfo(Target)) {
        .@"struct", .@"union", .@"enum", .@"opaque" => !@hasDecl(Target, "is_formattable") or Target.is_formattable,
        else => true,
    };
}

/// The name without the module.
pub fn short_name_of(comptime Host: type) []const u8 {
    return comptime if (module_of(Host)) |module| name_of(Host)[module.len + 1 ..] else name_of(Host);
}

/// The last part of the name of the type, such as `Check` for `main.Check`.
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

test "a union has the types of its variants" {
    const Scheme = enum { http, https };
    const Mixed = union(enum) { switched: bool, count: u8, scheme: Scheme, names: []const []const u8 };
    const Outer = union(enum) { mixed: Mixed, weight: Dict([]const u8, f64) };
    var buffer: [96]u8 = undefined;
    try std.testing.expectEqualStrings("bool | int | Scheme | list[str]", try std.fmt.bufPrint(&buffer, "{f}", .{type_of(Mixed, .to_host)}));
    try std.testing.expectEqualStrings("bool | int | Scheme | list[str] | None", try std.fmt.bufPrint(&buffer, "{f}", .{type_of(?Mixed, .to_host)}));
    try std.testing.expectEqualStrings("bool | int | Scheme | list[str] | dict[str, float | int]", try std.fmt.bufPrint(&buffer, "{f}", .{type_of(Outer, .to_host)}));
    try std.testing.expectEqual(Type.string, type_of(union(enum) { text: []const u8 }, .to_host));
}

test "a union whose variants take the same value has no type" {
    const Scheme = enum { http, https };
    const Mode = enum { fast, safe };
    const Check = struct { path: []const u8 };
    const Other = struct { path: []const u8 };
    const ambiguous = .{
        union(enum) { a: u8, b: f64 },
        union(enum) { a: f64, b: u8 },
        union(enum) { a: u8, b: i64 },
        union(enum) { a: Scheme, b: Mode },
        union(enum) { a: Scheme, b: []const u8 },
        union(enum) { a: []const u8, b: Scheme },
        union(enum) { a: []const u8, b: []const []const u8, c: []const u8 },
        union(enum) { a: []const u16, b: []const []const u8 },
        union(enum) { a: Dict([]const u8, u8), b: Dict([]const u8, bool) },
        union(enum) { a: Check, b: Check },
        union(enum) { a: Handle(Check), b: Handle(Check) },
        union(enum) { a: u8, b: union(enum) { c: bool, d: u16 } },
    };
    inline for (ambiguous) |Host| try std.testing.expect(comptime find_mistake(Host) != null);
    try std.testing.expectEqualStrings("the variants a and c can take the same value", comptime find_mistake(ambiguous[6]).?);
    inline for (.{ union { a: u8 }, union(enum) {}, union(enum) { a, b: u8 }, union(enum) { a: ?u8, b: bool }, union(enum) { a: Value } }) |Host| try std.testing.expect(comptime find_mistake(Host) != null);
    const clear = .{
        union(enum) { a: bool, b: u8 },
        union(enum) { a: bool, b: f64 },
        union(enum) { a: Check, b: Other, c: Handle(Check), d: Handle(Other) },
    };
    inline for (clear) |Host| try std.testing.expectEqual(null, comptime find_mistake(Host));
}
