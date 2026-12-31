//! Turns Starlark values into Zig values and back, by the types that `reflection.zig` gives them.
//!
//! The checker looks at the types that it knows. A value of `typing.Any` reaches the host unchecked, so this checks
//! every value again. It also checks what types do not say: that an integer fits its Zig type.
const std = @import("std");
const attributes = @import("../run/attributes.zig");
const evaluator_module = @import("../run/evaluator.zig");
const integer = @import("../value/integer.zig");
const keys = @import("../value/keys.zig");
const limits = @import("../limits.zig");
const list_module = @import("../value/list.zig");
const object = @import("../value/object.zig");
const reflection = @import("reflection.zig");
const structures = @import("../builtin/structures.zig");
const table_scan = @import("../value/table_scan.zig");
const value_type = @import("../check/value_type.zig");
const value_module = @import("../value/value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Value = value_module.Value;

/// Where a value lies in the argument of a function, for its failure: `site: for parameter checks[2].path`.
pub const Path = struct {
    outer: ?*const Path = null,
    step: Step,
    depth: usize = 0,

    pub const Step = union(enum) { function: []const u8, field: []const u8, index: usize, key };

    pub fn then(path: *const Path, step: Step) Path {
        return .{ .outer = path, .step = step, .depth = path.depth + 1 };
    }

    pub fn format(path: *const Path, writer: *std.Io.Writer) std.Io.Writer.Error!void {
        if (path.outer) |outer| try outer.format(writer);
        const is_first = path.outer != null and path.outer.?.step == .function;
        switch (path.step) {
            .function => |name| try writer.writeAll(name),
            .field => |name| try writer.print("{s}{s}", .{ if (is_first) ": for parameter " else ".", name }),
            .index => |index| try writer.print("[{d}]", .{index}),
            .key => try writer.writeAll(": a key"),
        }
    }
};

/// The Zig value for a Starlark one. Its texts and slices lie in the heap until `reset`, and the host must not
/// change them.
pub fn read(comptime Host: type, evaluator: *Evaluator, value: Value, path: *const Path) Error!Host {
    if (Host == Value) return value;
    // A Zig type can hold itself, and a list of its values can then nest without an end.
    if (path.depth == limits.value_depth_max) return refuse_depth(evaluator);
    if (comptime reflection.is_text(Host)) return (value.as(object.String) orelse return refuse(Host, evaluator, value, path)).text();
    switch (@typeInfo(Host)) {
        .bool => return if (value.is_bool()) value == .true else refuse(Host, evaluator, value, path),
        .int => return read_integer(Host, evaluator, value, path),
        .float => return read_float(Host, evaluator, value, path),
        .optional => |optional| return if (value == .none) null else try read(optional.child, evaluator, value, path),
        .pointer => |pointer| return read_list(pointer.child, evaluator, value, path),
        .@"enum" => return read_choice(Host, evaluator, value, path),
        .@"struct" => return read_struct(Host, evaluator, value, path),
        .@"union" => return read_union(Host, evaluator, value, path),
        else => comptime unreachable,
    }
}

fn refuse_depth(evaluator: *Evaluator) Error {
    return evaluator.fail("a value of the host nests more than {d} deep", .{limits.value_depth_max});
}

fn refuse(comptime Host: type, evaluator: *Evaluator, value: Value, path: *const Path) Error {
    return evaluator.fail("{f}: got {f}, want {f}", .{ path, try value_type.of(&evaluator.heap, value), comptime reflection.type_of(Host, .to_host) });
}

fn read_integer(comptime Host: type, evaluator: *Evaluator, value: Value, path: *const Path) Error!Host {
    if (value.kind() != .integer) return refuse(Host, evaluator, value, path);
    if (value.is_small()) {
        if (std.math.cast(Host, value.small())) |number| return number;
    } else if (value.cast(object.Integer).to_const().toInt(Host)) |number| return number else |_| {}
    return evaluator.fail("{f}: {s} is not between {d} and {d}", .{ path, try evaluator.representation_of(value), std.math.minInt(Host), std.math.maxInt(Host) });
}

fn read_float(comptime Host: type, evaluator: *Evaluator, value: Value, path: *const Path) Error!Host {
    const is_float = value.is_kind(.float);
    if (!is_float and value.kind() != .integer) return refuse(Host, evaluator, value, path);
    const number = if (is_float) value.cast(object.Float).number else integer.to_f64_nearest(value);
    const made: Host = @floatCast(number);
    // Only a float of the file can be infinite.
    if (!std.math.isInf(made) or is_float and std.math.isInf(number)) return made;
    if (!is_float) return evaluator.fail("{f}: the integer is too large", .{path});
    return evaluator.fail("{f}: {s} is too large", .{ path, try evaluator.representation_of(value) });
}

fn read_list(comptime Item: type, evaluator: *Evaluator, value: Value, path: *const Path) Error![]const Item {
    const list = value.as(object.List) orelse return refuse([]const Item, evaluator, value, path);
    try evaluator.spend(list.len);
    const items = try evaluator.heap.allocate_array(Item, list.len);
    for (items, list.slice(), 0..) |*item, element, index| {
        item.* = try read(Item, evaluator, element, &path.then(.{ .index = index }));
    }
    return items;
}

fn read_choice(comptime Host: type, evaluator: *Evaluator, value: Value, path: *const Path) Error!Host {
    const string = value.as(object.String) orelse return refuse(Host, evaluator, value, path);
    const text = string.text();
    if (std.meta.stringToEnum(Host, text)) |known| return known;
    if (evaluator_module.nearest(text, std.meta.fieldNames(Host))) |near| {
        return evaluator.fail("{f}: \"{s}\" is not a {s} (did you mean \"{s}\"?)", .{ path, text, reflection.name_of(Host), near });
    }
    return evaluator.fail("{f}: \"{s}\" is not a {s}", .{ path, text, reflection.name_of(Host) });
}

fn read_struct(comptime Host: type, evaluator: *Evaluator, value: Value, path: *const Path) Error!Host {
    if (comptime reflection.is_handle(Host)) return read_handle(Host, evaluator, value, path);
    if (comptime reflection.is_dict(Host)) return read_dict(Host, evaluator, value, path);
    return read_record(Host, evaluator, value, path);
}

fn read_handle(comptime Host: type, evaluator: *Evaluator, value: Value, path: *const Path) Error!Host {
    const handle = value.as(object.Handle) orelse return refuse(Host, evaluator, value, path);
    if (handle.type != &Host.handle_type) return refuse(Host, evaluator, value, path);
    return .{ .index = handle.index };
}

fn read_dict(comptime Host: type, evaluator: *Evaluator, value: Value, path: *const Path) Error!Host {
    const dict = value.as(object.Dict) orelse return refuse(Host, evaluator, value, path);
    try table_scan.spend_entries(evaluator, &dict.table);
    const entries = try evaluator.heap.allocate_array(Host.Entry, dict.table.count);
    var next: usize = 0;
    for (dict.table.all()) |entry| {
        if (entry.key == .unbound) continue;
        entries[next].key = try read(@FieldType(Host.Entry, "key"), evaluator, entry.key, &path.then(.key));
        const step: Path.Step = if (entry.key.text()) |text| .{ .field = text } else .{ .index = next };
        entries[next].value = try read(@FieldType(Host.Entry, "value"), evaluator, entry.value, &path.then(step));
        next += 1;
    }
    return .{ .entries = entries };
}

fn read_record(comptime Host: type, evaluator: *Evaluator, value: Value, path: *const Path) Error!Host {
    const structure = value.as(object.Structure) orelse return refuse(Host, evaluator, value, path);
    if (structure.record != &reflection.Record(Host).record) return refuse(Host, evaluator, value, path);
    var made: Host = undefined;
    inline for (@typeInfo(Host).@"struct".fields) |field| {
        // The constructor sets every field.
        const found = (try attributes.find(evaluator, value, try evaluator.intern_hashed(field.name, keys.hash_text(field.name)))).?;
        @field(made, field.name) = try read(field.type, evaluator, found, &path.then(.{ .field = field.name }));
    }
    return made;
}

/// The type of the value selects the variant, without the types of its elements. A wrong element then fails at its own
/// place, as in the checker.
fn read_union(comptime Host: type, evaluator: *Evaluator, value: Value, path: *const Path) Error!Host {
    const found = try value_type.of(&evaluator.heap, value);
    inline for (@typeInfo(Host).@"union".fields) |variant| {
        if (reflection.accepts(comptime reflection.type_of(variant.type, .to_host), found)) {
            return @unionInit(Host, variant.name, try read(variant.type, evaluator, value, path));
        }
    }
    return refuse(Host, evaluator, value, path);
}

/// The Starlark value for a Zig one.
pub fn write(evaluator: *Evaluator, host: anytype) Error!Value {
    return write_at(evaluator, host, 0);
}

fn write_at(evaluator: *Evaluator, host: anytype, depth: usize) Error!Value {
    const Host = @TypeOf(host);
    const heap = &evaluator.heap;
    if (Host == Value) return host;
    if (depth == limits.value_depth_max) return refuse_depth(evaluator);
    if (comptime reflection.is_text(Host)) return .from_object(try heap.new_string(host));
    switch (@typeInfo(Host)) {
        .void => return .none,
        .bool => return .from_bool(host),
        .int => return write_integer(evaluator, host),
        .float => return heap.new_float(host),
        .optional => return if (host) |known| write_at(evaluator, known, depth + 1) else .none,
        .@"enum" => return .from_object(try evaluator.intern_hashed(@tagName(host), keys.hash_text(@tagName(host)))),
        .pointer => {
            const list = try list_module.create_with_capacity(heap, host.len);
            for (host) |item| try list_module.append(heap, list, try write_at(evaluator, item, depth + 1));
            return .from_object(list);
        },
        .@"struct" => return write_struct(evaluator, host, depth),
        .@"union" => switch (host) {
            // Each union that holds itself has a struct between, which adds to the depth.
            inline else => |payload| return write_at(evaluator, payload, depth),
        },
        else => comptime unreachable,
    }
}

fn write_struct(evaluator: *Evaluator, host: anytype, depth: usize) Error!Value {
    const Host = @TypeOf(host);
    if (comptime reflection.is_handle(Host)) return .from_object(try evaluator.heap.create(object.Handle, 0, .{ .index = host.index, .type = &Host.handle_type }));
    if (comptime reflection.is_dict(Host)) return write_dict(evaluator, host, depth);
    return write_record(evaluator, host, depth);
}

fn write_integer(evaluator: *Evaluator, number: anytype) Error!Value {
    if (std.math.cast(i64, number)) |small| return integer.from_i64(&evaluator.heap, small);
    return integer.from_u64(&evaluator.heap, @intCast(number));
}

fn write_dict(evaluator: *Evaluator, host: anytype, depth: usize) Error!Value {
    const dict = try evaluator.heap.create(object.Dict, 0, .{});
    for (host.entries) |entry| try keys.put(evaluator, &dict.table, try write_at(evaluator, entry.key, depth + 1), try write_at(evaluator, entry.value, depth + 1));
    return .from_object(dict);
}

fn write_record(evaluator: *Evaluator, host: anytype, depth: usize) Error!Value {
    const Host = @TypeOf(host);
    var values: FieldValues(Host) = undefined;
    inline for (@typeInfo(Host).@"struct".fields) |field| {
        @field(values, field.name) = try write_at(evaluator, @field(host, field.name), depth + 1);
    }
    return create_record(Host, evaluator, values);
}

/// One value for each field of a Zig struct.
pub fn FieldValues(comptime Host: type) type {
    return std.enums.EnumFieldStruct(std.meta.FieldEnum(Host), Value, null);
}

/// The struct that stands for a `Host`, from values that already exist. Each one must have the type of its field.
pub fn create_record(comptime Host: type, evaluator: *Evaluator, fields: FieldValues(Host)) Error!Value {
    const members = @typeInfo(Host).@"struct".fields;
    var names: [members.len]Value = undefined;
    var values: [members.len]Value = undefined;
    inline for (members, 0..) |member, i| {
        names[i] = .from_object(try evaluator.intern_hashed(member.name, keys.hash_text(member.name)));
        values[i] = @field(fields, member.name);
    }
    const made = try structures.create(&evaluator.heap, &names, &values);
    made.cast(object.Structure).record = &reflection.Record(Host).record;
    return made;
}
