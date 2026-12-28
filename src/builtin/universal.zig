//! The names that every file has: `None`, the functions and the types. The functions about numbers and
//! texts are in `universal_scalars.zig`, and those about collections in `universal_collections.zig`.
const std = @import("std");
const object = @import("../value/object.zig");
const signatures = @import("signatures.zig");
const universal_collections = @import("universal_collections.zig");
const universal_scalars = @import("universal_scalars.zig");
const value_module = @import("../value/value.zig");

const Builtin = object.Builtin;
const Value = value_module.Value;

const groups = .{ universal_scalars.functions, universal_collections.functions };

const functions_len = blk: {
    var len = 0;
    for (groups) |group| len += @typeInfo(group).@"struct".decls.len;
    break :blk len;
};

const objects: [functions_len]Builtin = blk: {
    var made: [functions_len]Builtin = undefined;
    var next = 0;
    for (groups) |group| {
        for (@typeInfo(group).@"struct".decls) |declaration| {
            made[next] = .init(declaration.name, @field(group, declaration.name));
            made[next].signature = &@field(signatures.functions, declaration.name);
            next += 1;
        }
    }
    break :blk made;
};

const constants = [_]struct { []const u8, Value }{ .{ "None", .none }, .{ "False", .false }, .{ "True", .true } };

pub const names: [functions_len + constants.len][]const u8 = blk: {
    var made: [functions_len + constants.len][]const u8 = undefined;
    for (made[0..functions_len], objects) |*name, builtin| name.* = builtin.name();
    for (made[functions_len..], constants) |*name, constant| name.* = constant[0];
    break :blk made;
};

const places: std.StaticStringMap(u8) = blk: {
    @setEvalBranchQuota(10_000);
    var pairs: [names.len]struct { []const u8, u8 } = undefined;
    for (&pairs, names, 0..) |*pair, name, i| pair.* = .{ name, i };
    break :blk .initComptime(pairs);
};

pub fn find(name: []const u8) ?Value {
    const place = places.get(name) orelse return null;
    return if (place < functions_len) .from_object(&objects[place]) else constants[place - functions_len][1];
}

test "every file has these names" {
    try std.testing.expectEqual(Value.none, find("None").?);
    try std.testing.expectEqualStrings("len", find("len").?.cast(Builtin).name());
    try std.testing.expect(find("open") == null);
}
