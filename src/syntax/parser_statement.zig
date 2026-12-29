//! The parser's half for statements.
const std = @import("std");
const annotation_module = @import("../types/annotation.zig");
const ast = @import("ast.zig");
const evaluator_module = @import("../run/evaluator.zig");
const limits = @import("../limits.zig");
const literal = @import("literal.zig");
const object = @import("../value/object.zig");
const parser_expression = @import("parser_expression.zig");
const parser_module = @import("parser.zig");
const token_module = @import("token.zig");
const type_module = @import("../types/type.zig");

const Error = evaluator_module.Error;
const Parser = parser_module.Parser;

pub fn parse_file(parser: *Parser) Error!ast.File {
    const heap = &parser.evaluator.heap;
    while (!parser.is_at(.end_of_file)) {
        if (try parser.accept(.newline)) continue;
        try parse_statement(parser);
    }
    const function = try heap.create_scratch(ast.Function, .{
        .position = 0,
        .symbol = null,
        .parameters = &.{},
        .body = .{ .statements = try parser.statements.take(heap, 0) },
    });
    return .{ .function = function, .loads = try parser.loads.take(heap, 0) };
}

/// Pushes the statements of one line, or one compound statement, on the stack.
fn parse_statement(parser: *Parser) Error!void {
    try parser.enter();
    defer parser.leave();
    const statement = switch (parser.token.kind) {
        .keyword_def => try parse_def(parser),
        .keyword_if => try parse_if(parser),
        .keyword_for => try parse_for(parser),
        .indent => return parser.fail(parser.token.start, "unexpected indentation", .{}),
        else => return parse_simple_line(parser),
    };
    try parser.statements.push(&parser.evaluator.heap, statement);
}

fn parse_simple_line(parser: *Parser) Error!void {
    try parser.statements.push(&parser.evaluator.heap, try parse_simple(parser));
    while (try parser.accept(.semicolon)) {
        if (parser.is_at(.newline) or parser.is_at(.end_of_file)) break;
        try parser.statements.push(&parser.evaluator.heap, try parse_simple(parser));
    }
    // The file can end with no newline.
    if (!parser.is_at(.end_of_file)) _ = try parser.expect(.newline);
}

fn parse_simple(parser: *Parser) Error!*ast.Statement {
    const position = parser.token.start;
    switch (parser.token.kind) {
        .keyword_return => {
            try parser.advance();
            const is_bare = parser.is_at(.newline) or parser.is_at(.semicolon) or parser.is_at(.end_of_file);
            return parser.new_statement(position, .{ .@"return" = if (is_bare) null else try parser_expression.parse_list(parser) });
        },
        .keyword_break => return parse_word(parser, .@"break"),
        .keyword_continue => return parse_word(parser, .@"continue"),
        .keyword_pass => return parse_word(parser, .pass),
        .keyword_load => return parse_load(parser),
        else => {},
    }
    const target = try parser_expression.parse_list(parser);
    if (parser.is_at(.colon)) return parse_annotated(parser, position, target);
    if (parser.is_at(.equal)) {
        const sign = parser.token.start;
        try parser.advance();
        const value = try parser_expression.parse_list(parser);
        return parser.new_assignment(position, sign, .{ .assign = .{ .target = target, .value = value } });
    }
    if (augmented_operator(parser.token.kind)) |operator| {
        const sign = parser.token.start;
        try parser.advance();
        const value = try parser_expression.parse_list(parser);
        return parser.new_assignment(position, sign, .{ .augment = .{ .operator = operator, .target = target, .value = value } });
    }
    return parser.new_statement(position, .{ .expression = target });
}

fn parse_word(parser: *Parser, data: ast.Statement.Data) Error!*ast.Statement {
    const position = parser.token.start;
    try parser.advance();
    return parser.new_statement(position, data);
}

/// `name: type = value`
fn parse_annotated(parser: *Parser, start: u32, target: *ast.Expression) Error!*ast.Statement {
    const annotation = try parse_annotation(parser);
    if (target.data == .tuple) return parser.fail(target.position, "a type cannot follow several targets", .{});
    const sign = try parser.expect(.equal);
    const value = try parser_expression.parse_list(parser);
    return parser.new_assignment(start, sign.start, .{ .assign = .{ .target = target, .value = value, .annotation = annotation } });
}

/// The type after the colon or the arrow at the token.
fn parse_annotation(parser: *Parser) Error!type_module.Type {
    if (!parser.reads_types) {
        try parser.advance();
        try annotation_module.skip(parser);
        return .any;
    }
    if (parser.evaluator.options.dialect.types == .none) return parser.fail(parser.token.start, "this dialect has no type annotations", .{});
    try parser.advance();
    return annotation_module.read(parser);
}

fn augmented_operator(kind: token_module.Kind) ?ast.Operator {
    return switch (kind) {
        .plus_equal => .add,
        .minus_equal => .subtract,
        .star_equal => .multiply,
        .slash_equal => .divide,
        .slash_slash_equal => .floor_divide,
        .percent_equal => .modulo,
        .ampersand_equal => .bit_and,
        .bar_equal => .bit_or,
        .caret_equal => .bit_xor,
        .less_less_equal => .shift_left,
        .greater_greater_equal => .shift_right,
        else => null,
    };
}

/// The indented statements after a colon, or those on the same line.
fn parse_suite(parser: *Parser) Error![]const *ast.Statement {
    _ = try parser.expect(.colon);
    const mark = parser.statements.len;
    if (try parser.accept(.newline)) {
        if (!parser.is_at(.indent)) return parser.unexpected("indent");
        try parser.advance();
        while (!parser.is_at(.outdent) and !parser.is_at(.end_of_file)) try parse_statement(parser);
        _ = try parser.expect(.outdent);
    } else {
        try parse_simple_line(parser);
    }
    return parser.statements.take(&parser.evaluator.heap, mark);
}

fn parse_if(parser: *Parser) Error!*ast.Statement {
    const position = parser.token.start;
    const is_elif = parser.is_at(.keyword_elif);
    try parser.advance();
    const condition = try parser_expression.parse_test(parser);
    const then = try parse_suite(parser);
    return parser.new_statement(position, .{ .@"if" = .{
        .condition = condition,
        .then = then,
        .otherwise = try parse_otherwise(parser),
        .is_elif = is_elif,
    } });
}

/// What follows the block of an `if`. An `elif` is an `if` alone in an `else`.
fn parse_otherwise(parser: *Parser) Error![]const *ast.Statement {
    if (try parser.accept(.keyword_else)) return parse_suite(parser);
    if (!parser.is_at(.keyword_elif)) return &.{};
    try parser.enter();
    defer parser.leave();
    const nested = try parser.evaluator.heap.allocate_scratch(*ast.Statement, 1);
    nested[0] = try parse_if(parser);
    return nested;
}

fn parse_for(parser: *Parser) Error!*ast.Statement {
    const position = parser.token.start;
    try parser.advance();
    const target = try parser_expression.parse_loop_target(parser);
    _ = try parser.expect(.keyword_in);
    const iterable = try parser_expression.parse_list(parser);
    const body = try parse_suite(parser);
    const loop = try parser.evaluator.heap.create_scratch(ast.For, .{ .target = target, .iterable = iterable, .body = body });
    return parser.new_statement(position, .{ .@"for" = loop });
}

fn parse_def(parser: *Parser) Error!*ast.Statement {
    const position = parser.token.start;
    try parser.advance();
    const symbol = try parser.expect_identifier();
    _ = try parser.expect(.left_parenthesis);
    const parameters = try parse_parameters(parser, .right_parenthesis);
    _ = try parser.expect(.right_parenthesis);
    const result = if (parser.is_at(.arrow)) try parse_annotation(parser) else null;
    const body = try parse_suite(parser);
    const function = try parser.evaluator.heap.create_scratch(ast.Function, .{
        .position = position,
        .symbol = symbol,
        .parameters = parameters,
        .result = result,
        .body = .{ .statements = body },
    });
    return parser.new_statement(position, .{ .def = function });
}

/// The parameters up to the token `end`, which it does not take. It checks their order too.
pub fn parse_parameters(parser: *Parser, end: token_module.Kind) Error![]const *ast.Parameter {
    const mark = parser.parameters.len;
    while (!parser.is_at(end)) {
        const parameter = try parse_parameter(parser, end);
        try check_parameter(parser, parser.parameters.items[mark..parser.parameters.len], parameter);
        try parser.parameters.push(&parser.evaluator.heap, parameter);
        if (parser.is_at(end)) break;
        if (!parser.is_at(.comma)) return parser.unexpected("','");
        try parser.advance();
    }
    const parameters = try parser.parameters.take(&parser.evaluator.heap, mark);
    for (parameters, 1..) |parameter, next| {
        const is_bare = parameter.kind == .rest and parameter.symbol == null;
        if (is_bare and (next == parameters.len or parameters[next].kind != .plain)) return parser.fail(parameter.position, "bare * must be followed by keyword-only parameters", .{});
    }
    return parameters;
}

fn parse_parameter(parser: *Parser, end: token_module.Kind) Error!*ast.Parameter {
    const position = parser.token.start;
    var parameter: ast.Parameter = .{ .position = position, .symbol = null, .kind = .plain };
    if (try parser.accept(.star)) {
        parameter.kind = .rest;
        if (!parser.is_at(.identifier)) return parser.evaluator.heap.create_scratch(ast.Parameter, parameter);
    } else if (try parser.accept(.star_star)) {
        parameter.kind = .options;
    }
    parameter.symbol = try parser.expect_identifier();
    // A colon ends the parameters of a lambda, so they have no types.
    if (parser.is_at(.colon) and end != .colon) parameter.annotation = try parse_annotation(parser);
    if (parameter.kind == .plain and try parser.accept(.equal)) parameter.default = try parser_expression.parse_test(parser);
    return parser.evaluator.heap.create_scratch(ast.Parameter, parameter);
}

fn check_parameter(parser: *Parser, earlier: []const *ast.Parameter, parameter: *const ast.Parameter) Error!void {
    if (earlier.len == limits.parameters_max) return parser.fail(parameter.position, "a function has at most {d} parameters", .{limits.parameters_max});
    for (earlier) |other| {
        if (other.symbol != null and other.symbol == parameter.symbol) return parser.fail(parameter.position, "duplicate parameter: {s}", .{parameter.symbol.?.text()});
    }
    if (earlier.len == 0) return;
    // `**options` comes last, so only the parameter before this one can be it.
    const last = earlier[earlier.len - 1];
    if (last.kind == .options) return refuse_after_options(parser, last, parameter);
    if (has_rest(earlier)) {
        if (parameter.kind == .rest) return parser.fail(parameter.position, "multiple * parameters not allowed", .{});
        // A call always names a parameter after `*`, so its order does not matter.
        return;
    }
    if (parameter.is_required() and !last.is_required()) return parser.fail(parameter.position, "required parameter may not follow optional", .{});
}

fn has_rest(parameters: []const *ast.Parameter) bool {
    for (parameters) |parameter| {
        if (parameter.kind == .rest) return true;
    }
    return false;
}

fn refuse_after_options(parser: *Parser, options: *const ast.Parameter, parameter: *const ast.Parameter) Error {
    if (parameter.kind == .options) return parser.fail(parameter.position, "multiple ** parameters not allowed", .{});
    const what: []const u8 = if (parameter.kind == .rest) "* " else "";
    return parser.fail(parameter.position, "{s}parameter may not follow **{s}", .{ what, options.symbol.?.text() });
}

fn parse_load(parser: *Parser) Error!*ast.Statement {
    const position = parser.token.start;
    try parser.advance();
    _ = try parser.expect(.left_parenthesis);
    if (!parser.is_at(.string)) return parser.fail(parser.token.start, "first operand of load statement must be a string literal", .{});
    const module_position = parser.token.start;
    const module = (try literal.read_text(parser.evaluator, parser.token)).cast(object.String);
    try parser.advance();
    const mark = parser.load_names.len;
    while (try parser.accept(.comma)) {
        if (parser.is_at(.right_parenthesis)) break;
        try parser.load_names.push(&parser.evaluator.heap, try parse_load_name(parser));
    }
    _ = try parser.expect(.right_parenthesis);
    const names = try parser.load_names.take(&parser.evaluator.heap, mark);
    if (names.len == 0) return parser.fail(position, "load statement must import at least 1 symbol", .{});
    const load = try parser.evaluator.heap.create_scratch(ast.Load, .{ .module = module, .module_position = module_position, .names = names });
    try parser.loads.push(&parser.evaluator.heap, load);
    return parser.new_statement(position, .{ .load = load });
}

/// `"name"` or `local = "name"`
fn parse_load_name(parser: *Parser) Error!ast.Load.Name {
    const position = parser.token.start;
    const local = switch (parser.token.kind) {
        .string => null,
        .identifier => try parser.expect_identifier(),
        else => return parser.fail(position, "load operand must be \"name\" or localname=\"name\" (got {s})", .{parser.token.kind.text()}),
    };
    if (local) |symbol| {
        if (!try parser.accept(.equal)) {
            return parser.fail(position, "load operand must be \"{s}\" or {s}=\"originalname\"", .{ symbol.text(), symbol.text() });
        }
        if (!parser.is_at(.string)) {
            return parser.fail(parser.token.start, "original name of loaded symbol must be quoted: {s}=\"originalname\"", .{symbol.text()});
        }
    }
    const original_position = parser.token.start;
    const original = (try literal.read_text(parser.evaluator, parser.token)).cast(object.String);
    try parser.advance();
    if (original.len == 0) return parser.fail(original_position, "load: empty identifier", .{});
    if (original.text()[0] == '_') {
        return parser.fail(original_position, "load: names with leading underscores are not exported: {s}", .{original.text()});
    }
    return .{ .position = position, .local = local orelse try parser.symbol_of(original.text()), .original = original };
}
