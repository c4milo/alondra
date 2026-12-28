//! The methods of the built-in types. Each name has a number, so a call finds its method with one load.
const std = @import("std");
const methods_bytes = @import("methods_bytes.zig");
const methods_dict = @import("methods_dict.zig");
const methods_list = @import("methods_list.zig");
const methods_set = @import("methods_set.zig");
const methods_string = @import("methods_string.zig");
const instruction_module = @import("../compile/instruction.zig");
const object = @import("../value/object.zig");
const signatures = @import("signatures.zig");

const Builtin = object.Builtin;
const Kind = object.Kind;

const Group = struct { kind: Kind, methods: type };

const groups = [_]Group{
    .{ .kind = .string, .methods = methods_string.methods },
    .{ .kind = .bytes, .methods = methods_bytes.methods },
    .{ .kind = .list, .methods = methods_list.methods },
    .{ .kind = .dict, .methods = methods_dict.methods },
    .{ .kind = .set, .methods = methods_set.methods },
};

/// Every name once, in the order of the groups.
const all_names: []const []const u8 = blk: {
    @setEvalBranchQuota(100_000);
    var names: []const []const u8 = &.{};
    for (groups) |group| {
        for (names_in(group)) |name| {
            const is_known = for (names) |known| {
                if (std.mem.eql(u8, known, name)) break true;
            } else false;
            if (!is_known) names = names ++ .{name};
        }
    }
    if (names.len >= instruction_module.unknown_method) @compileError("the number of a method has eight bits");
    break :blk names;
};

const numbers: std.StaticStringMap(u8) = blk: {
    @setEvalBranchQuota(100_000);
    var pairs: [all_names.len]struct { []const u8, u8 } = undefined;
    for (&pairs, all_names, 0..) |*pair, name, i| pair.* = .{ name, i };
    break :blk .initComptime(pairs);
};

inline fn names_in(comptime group: Group) []const []const u8 {
    return comptime blk: {
        const declarations = @typeInfo(group.methods).@"struct".decls;
        var names: [declarations.len][]const u8 = undefined;
        for (&names, declarations) |*name, declaration| name.* = declaration.name;
        const known = names;
        break :blk &known;
    };
}

fn builtins_of(comptime group: Group) type {
    return struct {
        const objects: [names_in(group).len]Builtin = blk: {
            var made: [names_in(group).len]Builtin = undefined;
            for (&made, names_in(group)) |*builtin, name| {
                builtin.* = .init(name, @field(group.methods, name));
                builtin.signature = &@field(@field(signatures.methods, @tagName(group.kind)), name);
            }
            break :blk made;
        };
    };
}

/// The method of a type by the number of its name. It is null where the type has no such method.
const table: [Kind.count][256]?*const Builtin = blk: {
    @setEvalBranchQuota(100_000);
    var made: [Kind.count][256]?*const Builtin = @splat(@splat(null));
    for (groups) |group| {
        for (&builtins_of(group).objects, names_in(group)) |*builtin, name| {
            made[@intFromEnum(group.kind)][numbers.get(name).?] = builtin;
        }
    }
    break :blk made;
};

/// The number of the name, or null when no built-in type has such a method.
pub fn number_of(name: []const u8) ?u8 {
    return numbers.get(name);
}

pub inline fn find(kind: Kind, number: u8) ?*const Builtin {
    return table[@intFromEnum(kind)][number];
}

pub fn names_of(kind: Kind) []const []const u8 {
    inline for (groups) |group| {
        if (group.kind == kind) return names_in(group);
    }
    return &.{};
}

test "each type has its own methods" {
    const pop = number_of("pop").?;
    try std.testing.expect(find(.list, pop) != null and find(.dict, pop) != null);
    try std.testing.expect(find(.list, pop) != find(.dict, pop));
    try std.testing.expect(find(.string, pop) == null);
    try std.testing.expect(number_of("push") == null);
    try std.testing.expectEqualStrings("pop", find(.list, pop).?.name());
}
