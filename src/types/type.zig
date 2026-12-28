//! The types that annotations write, that the checker works with, and that a host gives to its functions.
//!
//! A type is a small value that points to its parts. The parts lie in the heap, or in the binary for the types
//! that Zig code writes. `any` stands for a value of which the checker knows nothing, and allows every use.
const std = @import("std");
const limits = @import("../limits.zig");

pub const Type = union(enum) {
    any,
    /// The type of a call that does not return, such as one of `fail`.
    never,
    none,
    boolean,
    integer,
    float,
    string,
    bytes,
    range,
    /// Any function.
    callable,
    /// Any struct.
    structure,
    list: *const Type,
    set: *const Type,
    /// Whatever a loop can go through.
    iterable: *const Type,
    /// A tuple of any length whose elements all have this type.
    sequence: *const Type,
    /// A tuple with one type for each element.
    tuple: []const Type,
    dict: *const Entry,
    function: *const Signature,
    record: *const Record,
    choice: *const Choice,
    one_of: *const Union,
    placeholder: Placeholder,

    pub const Tag = std.meta.Tag(Type);

    pub fn optional(comptime inner: Type) Type {
        return .{ .one_of = &.{ .members = &.{ inner, .none } } };
    }

    /// The type itself, or the types of a union.
    pub fn members(self: *const Type) []const Type {
        return switch (self.*) {
            .one_of => |found| found.members,
            else => self[0..1],
        };
    }

    /// Whether each member of the union can occur. Every other type is certain.
    pub fn is_certain(self: Type) bool {
        return self != .one_of or self.one_of.is_certain;
    }

    /// Writes the type as an annotation does.
    pub fn format(self: Type, writer: *std.Io.Writer) std.Io.Writer.Error!void {
        switch (self) {
            .any => try writer.writeAll("typing.Any"),
            .never => try writer.writeAll("typing.Never"),
            .none => try writer.writeAll("None"),
            .boolean => try writer.writeAll("bool"),
            .integer => try writer.writeAll("int"),
            .float => try writer.writeAll("float"),
            .string => try writer.writeAll("str"),
            .bytes => try writer.writeAll("bytes"),
            .range => try writer.writeAll("range"),
            .callable => try writer.writeAll("typing.Callable"),
            .structure => try writer.writeAll("struct"),
            .list => |item| try write_collection(writer, "list", item.*, "]"),
            .set => |item| try write_collection(writer, "set", item.*, "]"),
            .iterable => |item| try write_collection(writer, "typing.Iterable", item.*, "]"),
            .sequence => |item| try write_collection(writer, "tuple", item.*, ", ...]"),
            .tuple => |items| try write_list(writer, "tuple[", items, ", ", "]"),
            .dict => |entry| {
                if (entry.key == .any and entry.value == .any) return writer.writeAll("dict");
                try writer.print("dict[{f}, {f}]", .{ entry.key, entry.value });
            },
            .function => |signature| try signature.format(writer),
            .record => |record| try writer.writeAll(record.name),
            .choice => |choice| try writer.writeAll(choice.name),
            .one_of => |found| try write_list(writer, "", found.members, " | ", ""),
            .placeholder => try writer.writeAll("typing.Any"),
        }
    }
};

/// Elements of any type go without saying.
fn write_collection(writer: *std.Io.Writer, name: []const u8, item: Type, end: []const u8) std.Io.Writer.Error!void {
    if (item == .any) return writer.writeAll(name);
    try writer.print("{s}[{f}{s}", .{ name, item, end });
}

fn write_list(writer: *std.Io.Writer, start: []const u8, items: []const Type, between: []const u8, end: []const u8) std.Io.Writer.Error!void {
    try writer.writeAll(start);
    for (items, 0..) |item, i| {
        if (i > 0) try writer.writeAll(between);
        try item.format(writer);
    }
    try writer.writeAll(end);
}

pub const Entry = struct { key: Type, value: Type };

pub const Union = struct {
    /// Two or more types, none of them a union, `any` or `never`.
    members: []const Type,
    /// Whether the source or the host wrote the union. The checker also makes unions, for a variable that two
    /// branches set to different types. Then the code may know which one it has, and the checker does not.
    is_certain: bool = true,
};

/// A struct with known fields. Two records are the same type only when they are the same object, except for
/// those that the checker makes for calls of `struct`.
pub const Record = struct {
    name: []const u8,
    fields: []const Field,
    /// Whether the checker made it from a call of `struct`.
    is_inferred: bool = false,

    pub const Field = struct { name: []const u8, type: Type, is_required: bool = true };

    pub fn find(record: *const Record, name: []const u8) ?*const Field {
        for (record.fields) |*field| {
            if (std.mem.eql(u8, field.name, name)) return field;
        }
        return null;
    }
};

/// A string that is one of a few texts: an enum of the host.
pub const Choice = struct {
    name: []const u8,
    texts: []const []const u8,

    pub fn has(choice: *const Choice, text: []const u8) bool {
        for (choice.texts) |known| {
            if (std.mem.eql(u8, known, text)) return true;
        }
        return false;
    }
};

/// What a function takes and returns.
pub const Signature = struct {
    parameters: []const Parameter,
    result: Type,
    /// Whether the types hold a placeholder, so that a call must replace it.
    is_generic: bool = false,
    /// Whether a file defines the function, and not Zig code.
    is_from_file: bool = false,

    /// Writes the function as an annotation does, which has no names.
    pub fn format(signature: *const Signature, writer: *std.Io.Writer) std.Io.Writer.Error!void {
        try writer.writeAll("typing.Callable[[");
        for (signature.parameters, 0..) |parameter, i| {
            if (i > 0) try writer.writeAll(", ");
            try parameter.type.format(writer);
        }
        try writer.print("], {f}]", .{signature.result});
    }

    pub fn find_kind(signature: *const Signature, kind: Parameter.Kind) ?*const Parameter {
        for (signature.parameters) |*parameter| {
            if (parameter.kind == kind) return parameter;
        }
        return null;
    }
};

pub const Parameter = struct {
    /// Empty when no call can name it.
    name: []const u8 = "",
    type: Type = .any,
    kind: Kind = .plain,
    is_required: bool = true,
    /// What the function uses for an argument that the call leaves out, when that can have a wrong type.
    absent: ?Type = null,

    pub const Kind = enum {
        /// A call can give it by its place only.
        positional,
        /// A call can give it by its place or by its name.
        plain,
        /// A call can give it by its name only.
        named,
        /// `*rest`. The type is that of one argument.
        rest,
        /// `**options`. The type is that of one value.
        options,
    };
};

/// A part of a built-in signature that depends on the receiver or on the arguments of the call.
pub const Placeholder = enum {
    /// The elements of the receiver, or the keys and the values of a dict.
    item,
    key,
    value,
    /// The elements of the first argument.
    first_item,
    /// The second argument, or `None` without one.
    second_or_none,
    /// The second argument, or nothing without one.
    second,
    /// Any one of the arguments, or an element of the only one. `max` and `min` return it.
    chosen,
    /// A tuple of one element of each argument, for `zip`.
    row,
    /// A struct with the named arguments as its fields.
    fields,
};

/// The parts of the type, counted up to `max`. A record of the host counts as one part, because its name stands for it.
pub fn count_parts(self: Type, max: usize) usize {
    if (max == 0) return 0;
    return 1 + switch (self) {
        .list, .set, .iterable, .sequence => |item| count_parts(item.*, max - 1),
        .tuple => |items| count_all(items, max - 1),
        .one_of => |found| count_all(found.members, max - 1),
        .dict => |entry| count_all(&.{ entry.key, entry.value }, max - 1),
        .function => |signature| count_signature(signature, max - 1),
        .record => |record| if (record.is_inferred) count_fields(record, max - 1) else 0,
        else => 0,
    };
}

fn count_all(items: []const Type, max: usize) usize {
    var count: usize = 0;
    for (items) |item| {
        if (count >= max) break;
        count += count_parts(item, max - count);
    }
    return count;
}

fn count_signature(signature: *const Signature, max: usize) usize {
    var count = count_parts(signature.result, max);
    for (signature.parameters) |parameter| {
        if (count >= max) break;
        count += count_parts(parameter.type, max - count);
    }
    return count;
}

fn count_fields(record: *const Record, max: usize) usize {
    var count: usize = 0;
    for (record.fields) |field| {
        if (count >= max) break;
        count += count_parts(field.type, max - count);
    }
    return count;
}

/// The type, or a wider one when it has more parts than the checker follows.
pub fn bounded(self: Type) Type {
    if (count_parts(self, limits.type_parts_max + 1) <= limits.type_parts_max) return self;
    return if (self == .record) .structure else .any;
}

test "a type reads as its annotation" {
    var buffer: [128]u8 = undefined;
    const pair: Type = .{ .tuple = &.{ .string, .integer } };
    const mixed: Type = .{ .one_of = &.{ .members = &.{ .{ .list = &pair }, .none } } };
    try std.testing.expectEqualStrings("list[tuple[str, int]] | None", try std.fmt.bufPrint(&buffer, "{f}", .{mixed}));
    try std.testing.expectEqual(@as(usize, 6), count_parts(mixed, 100));
    try std.testing.expectEqual(@as(usize, 3), count_parts(mixed, 3));
}
