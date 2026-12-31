//! Reads the type annotations of a file. A name in an annotation is that of a type and not of a variable, so
//! this needs no resolver.
const std = @import("std");
const evaluator_module = @import("../run/evaluator.zig");
const limits = @import("../limits.zig");
const message = @import("../run/message.zig");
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
        found = try relations.join_written(&parser.evaluator.heap, found, try parse_member(parser));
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
    if (parser.is_at(.dot)) return parse_type_of_module(parser, position, name);
    const found = names.get(name) orelse parser.evaluator.find_type(name) orelse return refuse_name(parser, position, name, 0);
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

/// What follows the name of a module of the host.
fn parse_type_of_module(parser: *Parser, position: u32, module: []const u8) Error!Type {
    _ = try parser.expect(.dot);
    const heap = &parser.evaluator.heap;
    const short_name = (try parser.expect_identifier()).text();
    // After the identifier, because the parser keeps its symbols in the scratch memory too.
    const mark = heap.scratch_start;
    defer heap.release_scratch(mark);
    const buffer = try heap.allocate_scratch(u8, module.len + 1 + short_name.len);
    const name = std.fmt.bufPrint(buffer, "{s}.{s}", .{ module, short_name }) catch unreachable;
    const found = parser.evaluator.find_type(name) orelse return refuse_name(parser, position, name, module.len + 1);
    if (parser.is_at(.left_bracket)) return parser.fail(parser.token.start, "{s} has no type parameters", .{name});
    return found;
}

/// `prefix_len` counts the letters of the module and the dot. They make a wrong name longer, and not more similar.
fn refuse_name(parser: *Parser, position: u32, name: []const u8, prefix_len: usize) Error {
    var near: evaluator_module.Nearest = .init(name);
    near.distance = evaluator_module.Nearest.init(name[prefix_len..]).distance;
    for (names.keys()) |known| near.consider(known);
    for (parser.evaluator.types.all()) |entry| near.consider(entry.key.text().?);
    if (near.found) |found| return parser.fail(position, "unknown type: {s} (did you mean {f}?)", .{ name, message.suggestion(found) });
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
    const items = try parser.evaluator.heap.allocate_array(Type, parser.types.len - mark);
    @memcpy(items, parser.types.items[mark..parser.types.len]);
    parser.types.len = mark;
    return type_module.bounded(.{ .tuple = items });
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
    const heap = &parser.evaluator.heap;
    const types = try parser.types.take(heap, mark);
    const parameters = try heap.allocate_array(type_module.Parameter, types.len);
    for (parameters, types) |*parameter, wanted| parameter.* = .{ .type = wanted, .kind = .positional };
    const signature = try heap.create(type_module.Signature, 0, .{ .parameters = parameters, .result = result, .is_from_file = true });
    return type_module.bounded(.{ .function = signature });
}

/// Reads past the annotation at the token, and checks only its syntax. It accepts names that are no type, and any
/// number of type parameters.
pub fn skip(parser: *Parser) Error!void {
    try parser.enter();
    defer parser.leave();
    try skip_member(parser);
    while (try parser.accept(.bar)) try skip_member(parser);
}

fn skip_member(parser: *Parser) Error!void {
    _ = try parser.expect_identifier();
    if (try parser.accept(.dot)) _ = try parser.expect_identifier();
    if (parser.is_at(.left_bracket)) try skip_parameters(parser, .with_list);
}

/// `[a, b]`, where each item is a type, `...`, or with `.with_list` also a list of types, as in
/// `typing.Callable[[a], b]`.
fn skip_parameters(parser: *Parser, items: enum { with_list, types }) Error!void {
    _ = try parser.expect(.left_bracket);
    while (!parser.is_at(.right_bracket)) {
        if (items == .with_list and parser.is_at(.left_bracket)) {
            try skip_parameters(parser, .types);
        } else if (!try parser.accept(.ellipsis)) {
            try skip(parser);
        }
        if (!try parser.accept(.comma)) break;
    }
    _ = try parser.expect(.right_bracket);
}
