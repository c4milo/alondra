//! What each built-in function and method takes and returns, for the checker. `methods.zig`, `universal.zig`,
//! `math_module.zig` and `regex_module.zig` look up the signature by the name of the function, so a function without one
//! does not compile.
const reflection = @import("../host/reflection.zig");
const regex_module = @import("regex_module.zig");
const relations = @import("../types/relations.zig");
const type_module = @import("../types/type.zig");

const Parameter = type_module.Parameter;
const Signature = type_module.Signature;
const Type = type_module.Type;

fn define(comptime parameters: []const Parameter, comptime result: Type) Signature {
    comptime var is_generic = has_placeholder(result);
    inline for (parameters) |parameter| is_generic = is_generic or comptime has_placeholder(parameter.type);
    return .{ .parameters = parameters, .result = result, .is_generic = is_generic };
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
const optional_integer: Type = .optional(.integer);
/// The start and the end of a search, as in `find(x, start, end)`.
const bounds = [_]Parameter{ maybe(optional_integer), maybe(optional_integer) };

const returns_bool = define(&.{}, .boolean);
const returns_string = define(&.{}, .string);
const returns_none = define(&.{}, .none);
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
        pub const capitalize = returns_string;
        pub const isalnum = returns_bool;
        pub const isalpha = returns_bool;
        pub const isdigit = returns_bool;
        pub const islower = returns_bool;
        pub const isspace = returns_bool;
        pub const istitle = returns_bool;
        pub const isupper = returns_bool;
        pub const lower = returns_string;
        pub const title = returns_string;
        pub const upper = returns_string;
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
        pub const append = define(&.{one(item)}, .none);
        pub const clear = returns_none;
        pub const extend = define(&.{one(.{ .iterable = &item })}, .none);
        pub const index = define(&(.{one(.any)} ++ bounds), .integer);
        pub const insert = define(&.{ one(.integer), one(item) }, .none);
        pub const pop = define(&.{maybe(.integer)}, item);
        pub const remove = define(&.{one(.any)}, .none);
    };

    pub const dict = struct {
        pub const clear = returns_none;
        pub const get = define(&.{ one(key), maybe(.any) }, either(&.{ value, .{ .placeholder = .second_or_none } }));
        pub const items = define(&.{}, .{ .list = &.{ .tuple = &.{ key, value } } });
        pub const keys = define(&.{}, .{ .list = &key });
        pub const pop = define(&.{ one(key), maybe(.any) }, either(&.{ value, .{ .placeholder = .second } }));
        pub const popitem = define(&.{}, .{ .tuple = &.{ key, value } });
        pub const setdefault = define(&.{ one(key), .{ .type = value, .kind = .positional, .is_required = false, .absent = .none } }, value);
        pub const update = define(&.{ maybe(either(&.{ .{ .dict = &.{ .key = key, .value = value } }, .{ .iterable = &.{ .tuple = &.{ key, value } } }, .{ .iterable = &.{ .list = &either(&.{ key, value }) } } })), options }, .none);
        pub const values = define(&.{}, .{ .list = &value });
    };

    pub const set = struct {
        const like_this = define(&.{one(iterable)}, .{ .set = &item });
        const compare = define(&.{one(iterable)}, .boolean);

        pub const add = define(&.{one(item)}, .none);
        pub const clear = returns_none;
        pub const difference = like_this;
        pub const discard = define(&.{one(.any)}, .none);
        pub const intersection = like_this;
        pub const issubset = compare;
        pub const issuperset = compare;
        pub const pop = define(&.{}, item);
        pub const remove = define(&.{one(.any)}, .none);
        pub const symmetric_difference = define(&.{one(iterable)}, .{ .set = &either(&.{ item, first_item }) });
        pub const @"union" = define(&.{rest(iterable)}, .{ .set = &relations.any });
        pub const update = define(&.{rest(.{ .iterable = &item })}, .none);
    };
};

/// The functions that every file has.
pub const functions = struct {
    /// The type of the parameter `key`. The checker compares the function with the type of the elements after it knows
    /// the other arguments.
    fn Key(comptime wanted: type_module.Placeholder) Type {
        return comptime .optional(.{ .function = &define(&.{one(.{ .placeholder = wanted })}, .any) });
    }

    const extreme = define(&.{ one(.any), rest(.any), named("key", Key(.chosen)) }, .{ .placeholder = .chosen });
    const text_or_bytes = either(&.{ .string, .bytes });
    const convertible_to_number = either(&.{ .string, .integer, .float, .boolean });

    pub const abs = define(&.{one(either(&.{ .integer, .float }))}, .{ .placeholder = .chosen });
    pub const @"bool" = define(&.{maybe(.any)}, .boolean);
    pub const bytes = define(&.{one(either(&.{ .string, .bytes, .{ .iterable = &integer } }))}, .bytes);
    pub const chr = define(&.{one(.integer)}, .string);
    pub const fail = define(&.{ rest(.any), named("sep", .string) }, .never);
    pub const float = define(&.{maybe(convertible_to_number)}, .float);
    pub const getattr = define(&.{ one(.any), one(.string), maybe(.any) }, .any);
    pub const hasattr = define(&.{ one(.any), one(.string) }, .boolean);
    pub const hash = define(&.{one(text_or_bytes)}, .integer);
    pub const int = define(&.{ .{ .name = "x", .type = convertible_to_number }, .{ .name = "base", .type = .integer, .is_required = false } }, .integer);
    pub const ord = define(&.{one(text_or_bytes)}, .integer);
    pub const print = define(&.{ rest(.any), named("sep", .string) }, .none);
    pub const repr = define(&.{one(.any)}, .string);
    pub const str = define(&.{one(.any)}, .string);
    pub const @"type" = define(&.{one(.any)}, .string);

    pub const all = define(&.{one(iterable)}, .boolean);
    pub const any = define(&.{one(iterable)}, .boolean);
    pub const dict = define(&.{ maybe(iterable), options }, .{ .dict = &relations.any_entry });
    pub const dir = define(&.{one(.any)}, .{ .list = &string });
    pub const enumerate = define(&.{ one(iterable), maybe(.integer) }, .{ .list = &.{ .tuple = &.{ .integer, first_item } } });
    pub const len = define(&.{one(either(&.{ .string, .bytes, iterable }))}, .integer);
    pub const list = define(&.{maybe(iterable)}, .{ .list = &first_item });
    pub const max = extreme;
    pub const min = extreme;
    pub const range = define(&.{ one(.integer), maybe(.integer), maybe(.integer) }, .range);
    pub const reversed = define(&.{one(iterable)}, .{ .list = &first_item });
    pub const set = define(&.{maybe(iterable)}, .{ .set = &first_item });
    pub const sorted = define(&.{
        .{ .name = "iterable", .type = iterable },
        .{ .name = "key", .type = Key(.first_item), .is_required = false },
        .{ .name = "reverse", .type = .boolean, .is_required = false },
    }, .{ .list = &first_item });
    pub const tuple = define(&.{maybe(iterable)}, .{ .sequence = &first_item });
    pub const zip = define(&.{rest(iterable)}, .{ .list = &.{ .placeholder = .row } });
};

/// The functions of the module `math`.
pub const math = struct {
    const number = either(&.{ .float, .integer });
    const unary = define(&.{one(number)}, .float);
    const binary = define(&.{ one(number), one(number) }, .float);

    pub const ceil = define(&.{one(number)}, .integer);
    pub const floor = define(&.{one(number)}, .integer);
    pub const log = define(&.{ one(number), maybe(number) }, .float);

    pub const acos = unary;
    pub const acosh = unary;
    pub const asin = unary;
    pub const asinh = unary;
    pub const atan = unary;
    pub const atanh = unary;
    pub const cos = unary;
    pub const cosh = unary;
    pub const degrees = unary;
    pub const exp = unary;
    pub const fabs = unary;
    pub const gamma = unary;
    pub const radians = unary;
    pub const round = unary;
    pub const sin = unary;
    pub const sinh = unary;
    pub const sqrt = unary;
    pub const tan = unary;
    pub const tanh = unary;

    pub const atan2 = binary;
    pub const copysign = binary;
    pub const hypot = binary;
    pub const mod = binary;
    pub const pow = binary;
    pub const remainder = binary;
};

/// The functions of the module `regex`.
pub const regex = struct {
    const match = reflection.type_of(regex_module.Match, .to_file);

    pub const search_all = define(&.{ one(.string), one(.string) }, .{ .list = &match });
    pub const search = define(&.{ one(.string), one(.string) }, .optional(match));
    pub const split = define(&.{ one(.string), one(.string) }, .{ .list = &string });
    pub const sub = define(&.{ one(.string), one(.string), one(.string) }, .string);
};

/// `struct(a = 1)`, whose result has the fields that the call names.
pub const structure = blk: {
    var made = define(&.{options}, .{ .placeholder = .fields });
    made.is_constructor = true;
    break :blk made;
};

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
