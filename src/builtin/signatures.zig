//! What each built-in function and method takes and returns, for the checker. `methods.zig` and `universal.zig`
//! look up the signature by the name of the function, so a function without one does not compile.
const std = @import("std");
const relations = @import("../types/relations.zig");
const type_module = @import("../types/type.zig");

const Parameter = type_module.Parameter;
const Signature = type_module.Signature;
const Type = type_module.Type;

fn define(comptime parameters: []const Parameter, comptime result: Type) Signature {
    return .{ .parameters = parameters, .result = result };
}

/// A signature with placeholders in it.
fn define_generic(comptime parameters: []const Parameter, comptime result: Type) Signature {
    return .{ .parameters = parameters, .result = result, .is_generic = true };
}

fn one(comptime wanted: Type) Parameter {
    return .{ .type = wanted, .kind = .positional };
}

fn maybe(comptime wanted: Type) Parameter {
    return .{ .type = wanted, .kind = .positional, .is_required = false };
}

fn named(comptime name: []const u8, comptime wanted: Type) Parameter {
    return .{ .name = name, .type = wanted, .kind = .named, .is_required = false };
}

fn rest(comptime wanted: Type) Parameter {
    return .{ .type = wanted, .kind = .rest, .is_required = false };
}

const options: Parameter = .{ .kind = .options, .is_required = false };

fn either(comptime members: []const Type) Type {
    return .{ .one_of = &.{ .members = members } };
}

const item: Type = .{ .placeholder = .item };
const key: Type = .{ .placeholder = .key };
const value: Type = .{ .placeholder = .value };
const first_item: Type = .{ .placeholder = .first_item };

const iterable: Type = .{ .iterable = &relations.any };
const place: Type = .optional(.integer);
/// What a slice takes after the wanted element.
const bounds = [_]Parameter{ maybe(place), maybe(place) };

const is_true = define(&.{}, .boolean);
const same_text = define(&.{}, .string);
const nothing = define(&.{}, .none);
const find_text = define(&(.{one(.string)} ++ bounds), .integer);
const has_affix = define(&(.{one(either(&.{ .string, .{ .sequence = &string } }))} ++ bounds), .boolean);
const split = define(&.{ maybe(.optional(.string)), maybe(.integer) }, .{ .list = &string });
const trim = define(&.{maybe(.optional(.string))}, .string);
const cut = define(&.{one(.string)}, .string);
const partition = define(&.{one(.string)}, .{ .tuple = &.{ .string, .string, .string } });
const string: Type = .string;
const integer: Type = .integer;

/// The methods, by the kind of the receiver.
pub const methods = struct {
    pub const string = struct {
        pub const capitalize = same_text;
        pub const isalnum = is_true;
        pub const isalpha = is_true;
        pub const isdigit = is_true;
        pub const islower = is_true;
        pub const isspace = is_true;
        pub const istitle = is_true;
        pub const isupper = is_true;
        pub const lower = same_text;
        pub const title = same_text;
        pub const upper = same_text;
        pub const format = define(&.{ rest(.any), options }, .string);
        pub const partition = outer.partition;
        pub const rpartition = outer.partition;
        pub const rsplit = outer.split;
        pub const split = outer.split;
        pub const splitlines = define(&.{maybe(.boolean)}, .{ .list = &outer.string });
        pub const codepoint_ords = define(&.{}, .{ .iterable = &integer });
        pub const codepoints = define(&.{}, .{ .iterable = &outer.string });
        pub const elem_ords = define(&.{}, .{ .iterable = &integer });
        pub const elems = define(&.{}, .{ .iterable = &outer.string });
        pub const count = find_text;
        pub const endswith = has_affix;
        pub const startswith = has_affix;
        pub const find = find_text;
        pub const index = find_text;
        pub const rfind = find_text;
        pub const rindex = find_text;
        pub const join = define(&.{one(.{ .iterable = &outer.string })}, .string);
        pub const lstrip = trim;
        pub const rstrip = trim;
        pub const strip = trim;
        pub const removeprefix = cut;
        pub const removesuffix = cut;
        pub const replace = define(&.{ one(.string), one(.string), maybe(.integer) }, .string);
    };

    pub const bytes = struct {
        pub const elems = define(&.{}, .{ .iterable = &integer });
    };

    pub const list = struct {
        pub const append = define_generic(&.{one(item)}, .none);
        pub const clear = nothing;
        pub const extend = define_generic(&.{one(.{ .iterable = &item })}, .none);
        pub const index = define(&(.{one(.any)} ++ bounds), .integer);
        pub const insert = define_generic(&.{ one(.integer), one(item) }, .none);
        pub const pop = define_generic(&.{maybe(.integer)}, item);
        pub const remove = define(&.{one(.any)}, .none);
    };

    pub const dict = struct {
        pub const clear = nothing;
        pub const get = define_generic(&.{ one(key), maybe(.any) }, either(&.{ value, .{ .placeholder = .second_or_none } }));
        pub const items = define_generic(&.{}, .{ .list = &.{ .tuple = &.{ key, value } } });
        pub const keys = define_generic(&.{}, .{ .list = &key });
        pub const pop = define_generic(&.{ one(key), maybe(.any) }, either(&.{ value, .{ .placeholder = .second } }));
        pub const popitem = define_generic(&.{}, .{ .tuple = &.{ key, value } });
        pub const setdefault = define_generic(&.{ one(key), .{ .type = value, .kind = .positional, .is_required = false, .absent = .none } }, value);
        pub const update = define_generic(&.{ maybe(either(&.{ .{ .dict = &.{ .key = key, .value = value } }, .{ .iterable = &.{ .tuple = &.{ key, value } } }, .{ .iterable = &.{ .list = &either(&.{ key, value }) } } })), options }, .none);
        pub const values = define_generic(&.{}, .{ .list = &value });
    };

    pub const set = struct {
        const like_this = define_generic(&.{one(iterable)}, .{ .set = &item });
        const compare = define(&.{one(iterable)}, .boolean);

        pub const add = define_generic(&.{one(item)}, .none);
        pub const clear = nothing;
        pub const difference = like_this;
        pub const discard = define(&.{one(.any)}, .none);
        pub const intersection = like_this;
        pub const issubset = compare;
        pub const issuperset = compare;
        pub const pop = define_generic(&.{}, item);
        pub const remove = define(&.{one(.any)}, .none);
        pub const symmetric_difference = define_generic(&.{one(iterable)}, .{ .set = &either(&.{ item, first_item }) });
        pub const @"union" = define(&.{rest(iterable)}, .{ .set = &relations.any });
        pub const update = define_generic(&.{rest(.{ .iterable = &item })}, .none);
    };
};

/// The functions that every file has.
pub const functions = struct {
    /// Whether `key` takes the elements shows only when the call has given their type.
    fn Key(comptime wanted: type_module.Placeholder) Type {
        return comptime .optional(.{ .function = &define_generic(&.{one(.{ .placeholder = wanted })}, .any) });
    }

    const extreme = define_generic(&.{ one(.any), rest(.any), named("key", Key(.chosen)) }, .{ .placeholder = .chosen });
    const text_or_bytes = either(&.{ .string, .bytes });
    const number = either(&.{ .string, .integer, .float, .boolean });

    pub const abs = define_generic(&.{one(either(&.{ .integer, .float }))}, .{ .placeholder = .chosen });
    pub const @"bool" = define(&.{maybe(.any)}, .boolean);
    pub const bytes = define(&.{one(either(&.{ .string, .bytes, .{ .iterable = &integer } }))}, .bytes);
    pub const chr = define(&.{one(.integer)}, .string);
    pub const fail = define(&.{ rest(.any), named("sep", .string) }, .never);
    pub const float = define(&.{maybe(number)}, .float);
    pub const getattr = define(&.{ one(.any), one(.string), maybe(.any) }, .any);
    pub const hasattr = define(&.{ one(.any), one(.string) }, .boolean);
    pub const hash = define(&.{one(text_or_bytes)}, .integer);
    pub const int = define(&.{ .{ .name = "x", .type = number }, .{ .name = "base", .type = .integer, .is_required = false } }, .integer);
    pub const ord = define(&.{one(text_or_bytes)}, .integer);
    pub const print = define(&.{ rest(.any), named("sep", .string) }, .none);
    pub const repr = define(&.{one(.any)}, .string);
    pub const str = define(&.{one(.any)}, .string);
    pub const @"type" = define(&.{one(.any)}, .string);

    pub const all = define(&.{one(iterable)}, .boolean);
    pub const any = define(&.{one(iterable)}, .boolean);
    pub const dict = define(&.{ maybe(iterable), options }, .{ .dict = &relations.any_entry });
    pub const dir = define(&.{one(.any)}, .{ .list = &string });
    pub const enumerate = define_generic(&.{ one(iterable), maybe(.integer) }, .{ .list = &.{ .tuple = &.{ .integer, first_item } } });
    pub const len = define(&.{one(either(&.{ .string, .bytes, iterable }))}, .integer);
    pub const list = define_generic(&.{maybe(iterable)}, .{ .list = &first_item });
    pub const max = extreme;
    pub const min = extreme;
    pub const range = define(&.{ one(.integer), maybe(.integer), maybe(.integer) }, .range);
    pub const reversed = define_generic(&.{one(iterable)}, .{ .list = &first_item });
    pub const set = define_generic(&.{maybe(iterable)}, .{ .set = &first_item });
    pub const sorted = define_generic(&.{
        .{ .name = "iterable", .type = iterable },
        .{ .name = "key", .type = Key(.first_item), .is_required = false },
        .{ .name = "reverse", .type = .boolean, .is_required = false },
    }, .{ .list = &first_item });
    pub const tuple = define_generic(&.{maybe(iterable)}, .{ .sequence = &first_item });
    pub const zip = define_generic(&.{rest(iterable)}, .{ .list = &.{ .placeholder = .row } });
};

/// `struct(a = 1)`, whose result has the fields that the call names.
pub const structure = define_generic(&.{options}, .{ .placeholder = .fields });

const outer = @This();

/// Whether a type has a placeholder anywhere in it.
fn has_placeholder(wanted: Type) bool {
    return switch (wanted) {
        .placeholder => true,
        .list, .set, .iterable, .sequence => |inner| has_placeholder(inner.*),
        .dict => |entry| has_placeholder(entry.key) or has_placeholder(entry.value),
        .tuple => |items| any_has_placeholder(items),
        .one_of => |found| any_has_placeholder(found.members),
        .function => |signature| signature.is_generic,
        else => false,
    };
}

fn any_has_placeholder(types: []const Type) bool {
    for (types) |inner| {
        if (has_placeholder(inner)) return true;
    }
    return false;
}

fn check_generic(signature: Signature) !void {
    var is_generic = has_placeholder(signature.result);
    for (signature.parameters) |parameter| is_generic = is_generic or has_placeholder(parameter.type);
    try std.testing.expectEqual(is_generic, signature.is_generic);
}

test "a signature says whether it has placeholders" {
    inline for (.{ methods.string, methods.list, methods.dict, methods.set, functions }) |group| {
        inline for (@typeInfo(group).@"struct".decls) |declaration| try check_generic(@field(group, declaration.name));
    }
}
