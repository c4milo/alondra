//! Reads the type annotations of a file. A name in an annotation is that of a type and not of a variable, so
//! this needs no resolver.
const std = @import("std");
const evaluator_module = @import("../run/evaluator.zig");
const limits = @import("../limits.zig");
const parser_module = @import("../syntax/parser.zig");
const relations = @import("relations.zig");
const type_module = @import("type.zig");

const Error = evaluator_module.Error;
const Parser = parser_module.Parser;
const Type = type_module.Type;

/// The names of the types that every file has. A name with an element type can stand alone, and then it says
/// nothing about its elements.
const names: std.StaticStringMap(Type) = .initComptime(.{
    .{ "bool", .boolean },
    .{ "int", .integer },
    .{ "float", .float },
    .{ "str", .string },
    .{ "bytes", .bytes },
    .{ "range", .range },
    .{ "struct", .structure },
    .{ "list", Type{ .list = &relations.any } },
    .{ "set", Type{ .set = &relations.any } },
    .{ "tuple", Type{ .sequence = &relations.any } },
    .{ "dict", Type{ .dict = &relations.any_entry } },
    .{ "None", .none },
});

/// The names after `typing.`.
const typing_names: std.StaticStringMap(Type) = .initComptime(.{
    .{ "Any", .any },
    .{ "Never", .never },
    .{ "Callable", .callable },
    .{ "Iterable", Type{ .iterable = &relations.any } },
});

/// The type that an annotation starts at the token.
pub fn read(parser: *Parser) Error!Type {
    parser.type_names = 0;
    return parse(parser);
}

/// The type at the token: one or more types with `|` between them.
fn parse(parser: *Parser) Error!Type {
    try parser.enter();
    defer parser.leave();
    var found = try parse_member(parser);
    while (try parser.accept(.bar)) {
        found = try relations.join(&parser.evaluator.heap, found, try parse_member(parser), true);
    }
    return found;
}

fn parse_member(parser: *Parser) Error!Type {
    const position = parser.token.start;
    // A type has a part for each name, and at most one more that holds it.
    parser.type_names += 1;
    if (parser.type_names > limits.type_parts_max / 2) return parser.fail(position, "the type has more than {d} names", .{limits.type_parts_max / 2});
    const name = (try parser.expect_identifier()).text();
    if (std.mem.eql(u8, name, "typing")) return parse_typing(parser);
    const found = names.get(name) orelse parser.evaluator.find_type(name) orelse return refuse_name(parser, position, name);
    if (!parser.is_at(.left_bracket)) return found;
    const heap = &parser.evaluator.heap;
    switch (found) {
        .list => return relations.collection(heap, .list, try parse_item(parser)),
        .set => return relations.collection(heap, .set, try parse_item(parser)),
        .dict => return parse_dict(parser),
        .sequence => return parse_tuple(parser),
        else => return parser.fail(parser.token.start, "{s} has no type parameters", .{name}),
    }
}

fn refuse_name(parser: *Parser, position: u32, name: []const u8) Error {
    var near: evaluator_module.Nearest = .init(name);
    for (names.keys()) |known| near.consider(known);
    parser.evaluator.consider_types(&near);
    if (near.found) |found| return parser.fail(position, "unknown type: {s} (did you mean {s}?)", .{ name, found });
    return parser.fail(position, "unknown type: {s}", .{name});
}

/// What follows the name `typing`.
fn parse_typing(parser: *Parser) Error!Type {
    _ = try parser.expect(.dot);
    const position = parser.token.start;
    const name = (try parser.expect_identifier()).text();
    const found = typing_names.get(name) orelse return parser.fail(position, "unknown type: typing.{s}", .{name});
    if (!parser.is_at(.left_bracket)) return found;
    return switch (found) {
        .iterable => relations.collection(&parser.evaluator.heap, .iterable, try parse_item(parser)),
        .callable => parse_callable(parser),
        else => parser.fail(parser.token.start, "typing.{s} has no type parameters", .{name}),
    };
}

/// `[item]`
fn parse_item(parser: *Parser) Error!Type {
    _ = try parser.expect(.left_bracket);
    const item = try parse(parser);
    _ = try parser.expect(.right_bracket);
    return item;
}

/// `[key, value]`
fn parse_dict(parser: *Parser) Error!Type {
    _ = try parser.expect(.left_bracket);
    const key = try parse(parser);
    _ = try parser.expect(.comma);
    const value = try parse(parser);
    _ = try parser.expect(.right_bracket);
    return relations.dict(&parser.evaluator.heap, key, value);
}

/// `[a, b]`, or `[a, ...]` for any number of them.
fn parse_tuple(parser: *Parser) Error!Type {
    _ = try parser.expect(.left_bracket);
    const mark = parser.types.len;
    try parser.types.push(&parser.evaluator.heap, try parse(parser));
    while (try parser.accept(.comma)) {
        if (parser.types.len == mark + 1 and try parser.accept(.ellipsis)) {
            _ = try parser.expect(.right_bracket);
            const item = parser.types.items[mark];
            parser.types.len = mark;
            return relations.collection(&parser.evaluator.heap, .sequence, item);
        }
        if (parser.is_at(.right_bracket)) break;
        try parser.types.push(&parser.evaluator.heap, try parse(parser));
    }
    _ = try parser.expect(.right_bracket);
    return type_module.bounded(.{ .tuple = try keep_types(parser, mark) });
}

/// `[[a, b], result]`
fn parse_callable(parser: *Parser) Error!Type {
    _ = try parser.expect(.left_bracket);
    _ = try parser.expect(.left_bracket);
    const mark = parser.types.len;
    while (!parser.is_at(.right_bracket)) {
        try parser.types.push(&parser.evaluator.heap, try parse(parser));
        if (!try parser.accept(.comma)) break;
    }
    _ = try parser.expect(.right_bracket);
    _ = try parser.expect(.comma);
    const result = try parse(parser);
    _ = try parser.expect(.right_bracket);
    const types = try keep_types(parser, mark);
    const heap = &parser.evaluator.heap;
    const parameters = try heap.allocate_array(type_module.Parameter, types.len);
    for (parameters, types) |*parameter, wanted| parameter.* = .{ .type = wanted, .kind = .positional };
    const signature = try relations.create(heap, type_module.Signature, .{ .parameters = parameters, .result = result, .is_from_file = true });
    return type_module.bounded(.{ .function = signature });
}

/// Takes the types above `mark`, in memory that outlives the compilation.
fn keep_types(parser: *Parser, mark: usize) Error![]const Type {
    const taken = parser.types.items[mark..parser.types.len];
    const kept = try parser.evaluator.heap.allocate_array(Type, taken.len);
    @memcpy(kept, taken);
    parser.types.len = mark;
    return kept;
}
