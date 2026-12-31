//! The parser's half for expressions. A binary expression climbs by precedence, and each other level of the
//! grammar is one function.
const std = @import("std");
const ast = @import("ast.zig");
const evaluator_module = @import("../run/evaluator.zig");
const limits = @import("../limits.zig");
const literal = @import("literal.zig");
const parser_module = @import("parser.zig");
const parser_statement = @import("parser_statement.zig");
const token_module = @import("token.zig");

const Error = evaluator_module.Error;
const Expression = ast.Expression;
const Kind = token_module.Kind;
const Parser = parser_module.Parser;

/// One expression, or a tuple with no parentheses.
pub fn parse_list(parser: *Parser) Error!*Expression {
    const first = try parse_test(parser);
    if (!parser.is_at(.comma)) return first;
    return parse_tuple_rest(parser, first, .newline);
}

/// The rest of a tuple whose first element is read. A comma may end it only before `end`, a closing sign.
fn parse_tuple_rest(parser: *Parser, first: *Expression, end: Kind) Error!*Expression {
    const mark = parser.expressions.len;
    try parser.expressions.push(&parser.evaluator.heap, first);
    while (parser.is_at(.comma)) {
        const comma = parser.token.start;
        try parser.advance();
        if (parser.is_at(end) and end != .newline) break;
        if (end == .newline and ends_tuple(parser.token.kind)) {
            return parser.fail(comma, "unparenthesized tuple with trailing comma", .{});
        }
        try parser.expressions.push(&parser.evaluator.heap, try parse_test(parser));
    }
    return parser.new_expression(first.position, .{ .tuple = try parser.expressions.take(&parser.evaluator.heap, mark) });
}

fn ends_tuple(kind: Kind) bool {
    return switch (kind) {
        .newline, .equal, .semicolon, .end_of_file, .colon, .keyword_in => true,
        else => false,
    };
}

/// A whole expression with no bare comma, including a conditional or a lambda.
pub fn parse_test(parser: *Parser) Error!*Expression {
    try parser.enter();
    defer parser.leave();
    if (parser.is_at(.keyword_lambda)) return parse_lambda(parser, true);
    const value = try parse_binary(parser, 0);
    if (!parser.is_at(.keyword_if)) return value;
    const position = parser.token.start;
    try parser.advance();
    const condition = try parse_binary(parser, 0);
    if (!try parser.accept(.keyword_else)) return parser.fail(parser.token.start, "conditional expression without else clause", .{});
    const conditional = try parser.evaluator.heap.create_scratch(ast.Conditional, .{
        .condition = condition,
        .if_true = value,
        .if_false = try parse_test(parser),
    });
    return parser.new_expression(position, .{ .conditional = conditional });
}

/// A conditional is not allowed here, because its `if` would read as the next clause of a comprehension.
fn parse_test_no_conditional(parser: *Parser) Error!*Expression {
    try parser.enter();
    defer parser.leave();
    if (parser.is_at(.keyword_lambda)) return parse_lambda(parser, false);
    return parse_binary(parser, 0);
}

fn parse_lambda(parser: *Parser, allows_conditional: bool) Error!*Expression {
    const position = parser.token.start;
    try parser.advance();
    const parameters = try parser_statement.parse_parameters(parser, .colon);
    _ = try parser.expect(.colon);
    const body = if (allows_conditional) try parse_test(parser) else try parse_test_no_conditional(parser);
    const function = try parser.evaluator.heap.create_scratch(ast.Function, .{
        .position = position,
        .symbol = null,
        .parameters = parameters,
        .body = .{ .expression = body },
    });
    return parser.new_expression(position, .{ .lambda = function });
}

const Level = struct {
    precedence: u8,
    operator: Operator,

    const Operator = union(enum) { binary: ast.Operator, logical_and, logical_or, not_in };
};

const comparison_precedence = 3;
const not_precedence = 2;

fn binary_level(kind: Kind) ?Level {
    const precedence: u8, const operator: ast.Operator = switch (kind) {
        .keyword_or => return .{ .precedence = 0, .operator = .logical_or },
        .keyword_and => return .{ .precedence = 1, .operator = .logical_and },
        .keyword_not => return .{ .precedence = comparison_precedence, .operator = .not_in },
        .equal_equal => .{ comparison_precedence, .equal },
        .bang_equal => .{ comparison_precedence, .not_equal },
        .less => .{ comparison_precedence, .less },
        .less_equal => .{ comparison_precedence, .less_or_equal },
        .greater => .{ comparison_precedence, .greater },
        .greater_equal => .{ comparison_precedence, .greater_or_equal },
        .keyword_in => .{ comparison_precedence, .in },
        .bar => .{ 4, .bit_or },
        .caret => .{ 5, .bit_xor },
        .ampersand => .{ 6, .bit_and },
        .less_less => .{ 7, .shift_left },
        .greater_greater => .{ 7, .shift_right },
        .plus => .{ 8, .add },
        .minus => .{ 8, .subtract },
        .star => .{ 9, .multiply },
        .slash => .{ 9, .divide },
        .slash_slash => .{ 9, .floor_divide },
        .percent => .{ 9, .modulo },
        else => return null,
    };
    return .{ .precedence = precedence, .operator = .{ .binary = operator } };
}

/// How tightly a binary operator binds, or null for another token. `not` counts as the start of `not in`.
pub fn precedence_of(kind: Kind) ?u8 {
    return if (binary_level(kind)) |level| level.precedence else null;
}

fn parse_binary(parser: *Parser, minimum: u8) Error!*Expression {
    try parser.enter();
    defer parser.leave();
    var left = if (parser.is_at(.keyword_not) and minimum <= not_precedence) try parse_not(parser) else try parse_unary(parser);
    // The operator of the last comparison, which no other comparison may follow.
    var compared: ?ast.Operator = null;
    while (binary_level(parser.token.kind)) |level| {
        if (level.precedence < minimum) break;
        const position = parser.token.start;
        try parser.advance();
        const operator = try binary_operator(parser, level.operator);
        compared = try check_chain(parser, position, compared, operator);
        const right = try parse_binary(parser, level.precedence + 1);
        left = try parser.new_expression(position, if (operator) |known|
            .{ .binary = .{ .operator = known, .left = left, .right = right } }
        else
            .{ .logical = .{ .is_and = level.operator == .logical_and, .left = left, .right = right } });
    }
    return left;
}

/// The operator of two values, or null for `and` and `or`. The first word of `not in` has been taken.
fn binary_operator(parser: *Parser, operator: Level.Operator) Error!?ast.Operator {
    switch (operator) {
        .logical_and, .logical_or => return null,
        .binary => |binary| return binary,
        .not_in => {
            if (!parser.is_at(.keyword_in)) return parser.unexpected("in");
            try parser.advance();
            return .not_in;
        },
    }
}

/// The last comparison after the operator `next`, or null. It fails when `next` is a second comparison, because
/// `a < b < c` is not valid Starlark.
fn check_chain(parser: *Parser, position: u32, compared: ?ast.Operator, next: ?ast.Operator) Error!?ast.Operator {
    const operator = next orelse return null;
    if (!operator.is_comparison()) return compared;
    if (compared) |first| return refuse_chain(parser, position, first, operator);
    return operator;
}

fn refuse_chain(parser: *Parser, position: u32, first: ast.Operator, second: ast.Operator) Error {
    return parser.fail(position, "{s} does not associate with {s} (use parens)", .{ first.text(), second.text() });
}

fn parse_not(parser: *Parser) Error!*Expression {
    const position = parser.token.start;
    try parser.advance();
    const operand = try parse_binary(parser, not_precedence);
    return parser.new_expression(position, .{ .unary = .{ .operator = .keyword_not, .operand = operand } });
}

fn parse_unary(parser: *Parser) Error!*Expression {
    switch (parser.token.kind) {
        .minus, .plus, .tilde => {},
        else => return parse_primary(parser),
    }
    const operator = parser.token;
    try parser.enter();
    defer parser.leave();
    try parser.advance();
    const operand = try parse_unary(parser);
    return parser.new_expression(operator.start, .{ .unary = .{ .operator = operator.kind, .operand = operand } });
}

/// An operand with the calls, fields and subscripts after it.
fn parse_primary(parser: *Parser) Error!*Expression {
    var expression = try parse_operand(parser);
    // Each turn takes at least one token of the file.
    while (try parse_suffix(parser, expression)) |longer| expression = longer;
    return expression;
}

/// The expression with the next call, field or subscript, or null when none follows.
fn parse_suffix(parser: *Parser, expression: *Expression) Error!?*Expression {
    const position = parser.token.start;
    switch (parser.token.kind) {
        .dot => {
            try parser.advance();
            const symbol = try parser.expect_identifier();
            return try parser.new_expression(position, .{ .dot = .{ .object = expression, .symbol = symbol } });
        },
        .left_bracket => return try parse_subscript(parser, expression),
        .left_parenthesis => return try parse_call(parser, expression),
        else => return null,
    }
}

fn parse_operand(parser: *Parser) Error!*Expression {
    const token = parser.token;
    const constant = switch (token.kind) {
        .identifier => {
            const symbol = try parser.expect_identifier();
            return parser.new_expression(token.start, .{ .identifier = .{ .symbol = symbol } });
        },
        .integer => try literal.read_integer(parser.evaluator, token),
        .float => try literal.read_float(parser.evaluator, token),
        .string, .bytes => try literal.read_text(parser.evaluator, token),
        .left_parenthesis => return parse_parentheses(parser),
        .left_bracket => return parse_brackets(parser),
        .left_brace => return parse_braces(parser),
        else => return parser.unexpected("primary expression"),
    };
    try parser.advance();
    if (token.kind == .string and parser.is_at(.string)) {
        return parser.fail(parser.token.start, "got string literal, want newline: strings are joined with +", .{});
    }
    return parser.new_expression(token.start, .{ .constant = constant });
}

fn parse_parentheses(parser: *Parser) Error!*Expression {
    const position = (try parser.expect(.left_parenthesis)).start;
    if (try parser.accept(.right_parenthesis)) return parser.new_expression(position, .{ .tuple = &.{} });
    const first = try parse_test(parser);
    const expression = if (parser.is_at(.comma)) try parse_tuple_rest(parser, first, .right_parenthesis) else first;
    _ = try parser.expect(.right_parenthesis);
    expression.start = position;
    expression.end = parser.previous_end;
    return expression;
}

fn parse_brackets(parser: *Parser) Error!*Expression {
    const position = (try parser.expect(.left_bracket)).start;
    const heap = &parser.evaluator.heap;
    const mark = parser.expressions.len;
    while (!parser.is_at(.right_bracket)) {
        const item = try parse_test(parser);
        if (parser.is_at(.keyword_for) and parser.expressions.len == mark) {
            return parse_comprehension(parser, position, position, null, item, .right_bracket);
        }
        try parser.expressions.push(heap, item);
        if (parser.is_at(.right_bracket)) break;
        _ = try parser.expect(.comma);
    }
    _ = try parser.expect(.right_bracket);
    return parser.new_expression(position, .{ .list = try parser.expressions.take(heap, mark) });
}

fn parse_braces(parser: *Parser) Error!*Expression {
    const position = (try parser.expect(.left_brace)).start;
    const heap = &parser.evaluator.heap;
    const mark = parser.entries.len;
    while (!parser.is_at(.right_brace)) {
        const key = try parse_test(parser);
        const colon = try parser.expect(.colon);
        const value = try parse_test(parser);
        if (parser.is_at(.keyword_for) and parser.entries.len == mark) {
            return parse_comprehension(parser, colon.start, position, key, value, .right_brace);
        }
        try parser.entries.push(heap, .{ .position = colon.start, .key = key, .value = value });
        if (parser.is_at(.right_brace)) break;
        _ = try parser.expect(.comma);
    }
    _ = try parser.expect(.right_brace);
    return parser.new_expression(position, .{ .dict = try parser.entries.take(heap, mark) });
}

fn parse_comprehension(parser: *Parser, position: u32, start: u32, key: ?*Expression, value: *Expression, end: Kind) Error!*Expression {
    const heap = &parser.evaluator.heap;
    const mark = parser.clauses.len;
    while (!parser.is_at(end)) {
        const at = parser.token.start;
        if (try parser.accept(.keyword_for)) {
            const target = try parse_loop_target(parser);
            _ = try parser.expect(.keyword_in);
            // No conditional here: its `if` starts the next clause.
            const iterable = try parse_binary(parser, 0);
            try parser.clauses.push(heap, .{ .loop = .{ .position = at, .target = target, .iterable = iterable } });
        } else if (try parser.accept(.keyword_if)) {
            try parser.clauses.push(heap, .{ .condition = try parse_test_no_conditional(parser) });
        } else {
            return parser.fail(at, "got {s}, want {s}, for, or if", .{ parser.token.kind.text(), end.text() });
        }
    }
    _ = try parser.expect(end);
    const comprehension = try heap.create_scratch(ast.Comprehension, .{
        .key = key,
        .value = value,
        .clauses = try parser.clauses.take(heap, mark),
    });
    const expression = try parser.new_expression(position, .{ .comprehension = comprehension });
    expression.start = start;
    return expression;
}

/// The variables between `for` and `in`.
pub fn parse_loop_target(parser: *Parser) Error!*Expression {
    try parser.enter();
    defer parser.leave();
    const first = try parse_primary(parser);
    if (!parser.is_at(.comma)) return first;
    const heap = &parser.evaluator.heap;
    const mark = parser.expressions.len;
    try parser.expressions.push(heap, first);
    while (try parser.accept(.comma)) try parser.expressions.push(heap, try parse_primary(parser));
    return parser.new_expression(first.position, .{ .tuple = try parser.expressions.take(heap, mark) });
}

/// `x[i]`, `x[i, j]` or `x[i:j:k]`
fn parse_subscript(parser: *Parser, indexed: *Expression) Error!*Expression {
    const position = (try parser.expect(.left_bracket)).start;
    var slice: ast.Slice = .{ .object = indexed, .start = null, .stop = null, .step = null };
    if (!parser.is_at(.colon)) {
        const first = try parse_test(parser);
        slice.start = if (parser.is_at(.comma)) try parse_tuple_rest(parser, first, .right_bracket) else first;
        if (try parser.accept(.right_bracket)) {
            return parser.new_expression(position, .{ .index = .{ .object = indexed, .index = slice.start.? } });
        }
    }
    _ = try parser.expect(.colon);
    if (!parser.is_at(.colon) and !parser.is_at(.right_bracket)) slice.stop = try parse_test(parser);
    if (try parser.accept(.colon)) {
        if (!parser.is_at(.right_bracket)) slice.step = try parse_test(parser);
    }
    _ = try parser.expect(.right_bracket);
    return parser.new_expression(position, .{ .slice = try parser.evaluator.heap.create_scratch(ast.Slice, slice) });
}

fn parse_call(parser: *Parser, function: *Expression) Error!*Expression {
    const position = (try parser.expect(.left_parenthesis)).start;
    const heap = &parser.evaluator.heap;
    const mark = parser.expressions.len;
    const named_mark = parser.named.len;
    var call: ast.Call = .{ .function = function, .positional = &.{}, .named = &.{}, .rest = null, .options = null };
    while (!parser.is_at(.right_parenthesis)) {
        try parse_argument(parser, &call, named_mark);
        if (parser.is_at(.right_parenthesis)) break;
        if (!parser.is_at(.comma)) return parser.unexpected("')'");
        try parser.advance();
    }
    _ = try parser.expect(.right_parenthesis);
    call.positional = try parser.expressions.take(heap, mark);
    call.named = try parser.named.take(heap, named_mark);
    const expression = try parser.new_expression(position, .{ .call = try heap.create_scratch(ast.Call, call) });
    if (parser.sought_call == position) {
        parser.found_call = expression;
        // `find_call` needs nothing of the rest of the file.
        return error.Failed;
    }
    return expression;
}

fn parse_argument(parser: *Parser, call: *ast.Call, named_mark: usize) Error!void {
    const position = parser.token.start;
    if (try parser.accept(.star)) {
        if (call.options != null) return parser.fail(position, "*args may not follow **kwargs", .{});
        if (call.rest != null) return parser.fail(position, "multiple *args not allowed", .{});
        call.rest = try parse_test(parser);
        return;
    }
    if (try parser.accept(.star_star)) {
        if (call.options != null) return parser.fail(position, "multiple **kwargs not allowed", .{});
        call.options = try parse_test(parser);
        return;
    }
    const argument = try parse_test(parser);
    if (parser.is_at(.equal)) return parse_named(parser, call, argument, named_mark);
    if (call.options != null) return parser.fail(position, "positional argument may not follow **kwargs", .{});
    if (call.rest != null) return parser.fail(position, "positional argument may not follow *args", .{});
    if (parser.named.len != named_mark) return parser.fail(position, "positional argument may not follow named", .{});
    try parser.expressions.push(&parser.evaluator.heap, argument);
}

fn parse_named(parser: *Parser, call: *const ast.Call, name: *const Expression, named_mark: usize) Error!void {
    if (name.data != .identifier) return parser.fail(name.position, "keyword argument must have form name=expr", .{});
    const symbol = name.data.identifier.symbol;
    try parser.advance();
    if (call.options != null) return parser.fail(name.position, "keyword argument may not follow **kwargs", .{});
    if (call.rest != null) return parser.fail(name.position, "keyword argument may not follow *args", .{});
    const earlier = parser.named.items[named_mark..parser.named.len];
    if (earlier.len == limits.parameters_max) return parser.fail(name.position, "a call has at most {d} named arguments", .{limits.parameters_max});
    for (earlier) |other| {
        if (other.symbol == symbol) return parser.fail(name.position, "keyword argument \"{s}\" is repeated", .{symbol.text()});
    }
    const value = try parse_test(parser);
    try parser.named.push(&parser.evaluator.heap, .{ .position = name.position, .symbol = symbol, .value = value });
}
