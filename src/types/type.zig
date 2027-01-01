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
    handle: *const Handle,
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
            .handle => |handle| try writer.writeAll(handle.name),
            .one_of => |found| try write_list(writer, "", found.members, " | ", ""),
            .placeholder => try writer.writeAll("typing.Any"),
        }
    }
};

/// Writes `list` and not `list[typing.Any]`.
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
    /// Whether the value can have each of the types. This is true for a union that an annotation gives, and with
    /// `.required` also for one that the host gives.
    /// It is false for one that the checker makes with `.optional`, such as for a variable that two branches set to
    /// different types. Then one right member is enough.
    is_certain: bool = true,
};

/// A struct with known fields. Two records are the same type only when they are the same object, except for
/// those that the checker makes for calls of `struct`.
pub const Record = struct {
    name: []const u8,
    fields: []const Field,
    /// Whether the checker made it from a call of `struct`.
    is_inferred: bool = false,
    /// The record itself, for a struct of the host. See `Handle.self`.
    self: ?*const Record = null,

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
    /// The choice itself. See `Handle.self`.
    self: *const Choice,

    pub fn has(choice: *const Choice, text: []const u8) bool {
        for (choice.texts) |known| {
            if (std.mem.eql(u8, known, text)) return true;
        }
        return false;
    }

    /// The texts for a message, such as `"http" or "https"`.
    pub fn alternatives(choice: *const Choice) std.fmt.Alt(*const Choice, write_alternatives) {
        return .{ .data = choice };
    }

    fn write_alternatives(choice: *const Choice, writer: *std.Io.Writer) std.Io.Writer.Error!void {
        const shown = choice.texts[0..@min(choice.texts.len, limits.choice_texts_max)];
        const omitted = choice.texts.len - shown.len;
        for (shown, 0..) |text, index| {
            const is_last = index == choice.texts.len - 1;
            if (index > 0) try writer.writeAll(if (is_last) " or " else ", ");
            try writer.print("\"{s}\"", .{text});
        }
        if (omitted > 0) try writer.print(" and {d} more", .{omitted});
    }
};

/// The type of the handles that stand for one kind of thing of the host. Two are the same type only when they are the
/// same object.
pub const Handle = struct {
    name: []const u8,
    /// The object itself, which makes its bytes unique. A release build can put two constants with the same bytes at one
    /// address, and then two types of the host with the same name would be one.
    self: *const Handle,
    /// Whether `%` and `format` can write it. See `is_formattable` in `host/reflection.zig`.
    is_formattable: bool = true,
};

/// What a function takes and returns.
pub const Signature = struct {
    parameters: []const Parameter,
    result: Type,
    /// Whether the types hold a placeholder, so that a call must replace it.
    is_generic: bool = false,
    /// Whether the function makes a struct whose fields are its arguments.
    is_constructor: bool = false,
    /// Whether a file defines the function, and not Zig code.
    is_from_file: bool = false,
    /// The name of the file that defines the function, and the offset of its `def` there. Null for any other function.
    file: ?[]const u8 = null,
    position: u32 = 0,
    /// The full name of a function in a module of the host, such as `aws.data.vpc`. Null for any other function, which has the
    /// name at the call.
    full_name: ?[]const u8 = null,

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
    /// Always false for `rest` and `options`.
    is_required: bool = true,
    /// What the function uses for an argument that the call leaves out, when that can have a wrong type.
    absent: ?Type = null,
    /// The offset in its file, for a parameter of a `def`.
    position: u32 = 0,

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
    return measure(self, max).parts;
}

pub const Size = struct {
    parts: usize = 0,
    /// The bytes of the names of fields that a comparison with another record reads.
    name_bytes: u64 = 0,
};

/// The size of the type, up to `max` parts.
pub fn measure(self: Type, max: usize) Size {
    var size: Size = .{};
    add_size(self, max, &size);
    return size;
}

fn add_size(self: Type, max: usize, size: *Size) void {
    if (size.parts == max) return;
    size.parts += 1;
    switch (self) {
        .list, .set, .iterable, .sequence => |item| add_size(item.*, max, size),
        .tuple => |items| add_sizes(items, max, size),
        .one_of => |found| add_sizes(found.members, max, size),
        .dict => |entry| add_sizes(&.{ entry.key, entry.value }, max, size),
        .function => |signature| {
            add_size(signature.result, max, size);
            for (signature.parameters) |parameter| add_size(parameter.type, max, size);
        },
        .record => |record| for (if (record.is_inferred) record.fields else &.{}) |field| {
            size.name_bytes += field.name.len;
            add_size(field.type, max, size);
        },
        else => {},
    }
}

fn add_sizes(items: []const Type, max: usize, size: *Size) void {
    for (items) |item| add_size(item, max, size);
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
