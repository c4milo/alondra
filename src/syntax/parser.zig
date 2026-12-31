//! Reads a file into its syntax tree. This file holds the parser's state and what its two halves share:
//! `parser_statement.zig` and `parser_expression.zig`.
const std = @import("std");
const stdx = @import("stdx");
const ast = @import("ast.zig");
const evaluator_module = @import("../run/evaluator.zig");
const keys = @import("../value/keys.zig");
const limits = @import("../limits.zig");
const parser_statement = @import("parser_statement.zig");
const stack_module = @import("stack.zig");
const scanner_module = @import("scanner.zig");
const table_module = @import("../value/table.zig");
const token_module = @import("token.zig");
const type_module = @import("../types/type.zig");
const value_module = @import("../value/value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Stack = stack_module.Stack;
const Token = token_module.Token;
const Value = value_module.Value;

pub const Parser = struct {
    evaluator: *Evaluator,
    scanner: scanner_module.Scanner,
    token: Token,
    /// Where the token before `token` ends.
    previous_end: u32 = 0,
    /// The offset of the parenthesis of the call that `find_call` looks for. The parser stops after that call.
    sought_call: ?u32 = null,
    found_call: ?*ast.Expression = null,
    /// The levels of expressions and blocks around the token.
    depth: u32 = 0,
    /// Whether an annotation is read as a type. The formatter and the linter do not know the types of the host,
    /// so for them the parser checks only the syntax of an annotation.
    reads_types: bool = true,
    /// The symbol of each name, as an address. The table lies in the heap, and so do the names.
    symbols: table_module.Table = .{},
    expressions: Stack(*ast.Expression) = .{},
    statements: Stack(*ast.Statement) = .{},
    entries: Stack(ast.Entry) = .{},
    named: Stack(ast.Call.Named) = .{},
    clauses: Stack(ast.Comprehension.Clause) = .{},
    parameters: Stack(*ast.Parameter) = .{},
    loads: Stack(*ast.Load) = .{},
    load_names: Stack(ast.Load.Name) = .{},
    types: Stack(type_module.Type) = .{},
    /// The names that the annotation has so far.
    type_names: usize = 0,

    fn init(evaluator: *Evaluator, source: []const u8, reads_types: bool) Parser {
        const start: Token = .{ .kind = .newline, .start = 0, .end = 0 };
        return .{ .evaluator = evaluator, .scanner = .init(evaluator, source), .token = start, .reads_types = reads_types };
    }

    pub fn advance(parser: *Parser) Error!void {
        parser.previous_end = parser.token.end;
        parser.token = try parser.scanner.next();
        if (parser.sought_call != null) try parser.count_steps();
    }

    /// A run searches again for each failure that the host forgets, so a search takes steps, unlike the first parse.
    fn count_steps(parser: *Parser) Error!void {
        // The parser has read the token already. With steps left, each later search would read it again.
        errdefer parser.evaluator.steps_left = 0;
        try parser.evaluator.spend(1);
        try parser.evaluator.spend_bytes(parser.token.end -| parser.previous_end);
    }

    pub inline fn is_at(parser: *const Parser, kind: token_module.Kind) bool {
        return parser.token.kind == kind;
    }

    /// Takes the token when it is of `kind`, and says whether it was.
    pub fn accept(parser: *Parser, kind: token_module.Kind) Error!bool {
        if (parser.token.kind != kind) return false;
        try parser.advance();
        return true;
    }

    pub fn expect(parser: *Parser, kind: token_module.Kind) Error!Token {
        const token = parser.token;
        if (token.kind != kind) return parser.unexpected(kind.text());
        try parser.advance();
        return token;
    }

    pub fn unexpected(parser: *Parser, wanted: []const u8) Error {
        if (parser.token.kind == .reserved) {
            return parser.fail(parser.token.start, "{s} is a reserved word", .{parser.evaluator.source()[parser.token.start..parser.token.end]});
        }
        return parser.fail(parser.token.start, "got {s}, want {s}", .{ parser.token.kind.text(), wanted });
    }

    pub fn fail(parser: *Parser, at: u32, comptime format: []const u8, arguments: anytype) Error {
        return parser.evaluator.fail_syntax(at, format, arguments);
    }

    /// Goes one level deeper. `leave` ends the level.
    pub fn enter(parser: *Parser) Error!void {
        if (parser.depth == limits.nesting_max) return parser.fail(parser.token.start, "the code nests more than {d} deep", .{limits.nesting_max});
        parser.depth += 1;
    }

    pub fn leave(parser: *Parser) void {
        parser.depth -= 1;
    }

    pub fn new_expression(parser: *Parser, position: u32, data: ast.Expression.Data) Error!*ast.Expression {
        const height = ast.height_of(data);
        if (height > limits.expression_height_max) return parser.fail(position, "the expression has more than {d} levels", .{limits.expression_height_max});
        return parser.evaluator.heap.create_scratch(ast.Expression, .{
            .position = position,
            .height = height,
            .start = ast.start_of(position, data),
            .end = parser.previous_end,
            .data = data,
        });
    }

    pub fn new_statement(parser: *Parser, start: u32, data: ast.Statement.Data) Error!*ast.Statement {
        return parser.evaluator.heap.create_scratch(ast.Statement, .{ .start = start, .position = start, .data = data });
    }

    pub fn new_assignment(parser: *Parser, start: u32, sign: u32, data: ast.Statement.Data) Error!*ast.Statement {
        return parser.evaluator.heap.create_scratch(ast.Statement, .{ .start = start, .position = sign, .data = data });
    }

    pub fn expect_identifier(parser: *Parser) Error!*ast.Symbol {
        if (!parser.is_at(.identifier)) return parser.fail(parser.token.start, "got {s}, not an identifier", .{parser.token.kind.text()});
        const symbol = try parser.symbol_of(parser.token.text(parser.scanner.tokenizer.source));
        try parser.advance();
        return symbol;
    }

    pub fn symbol_of(parser: *Parser, text: []const u8) Error!*ast.Symbol {
        const hash = keys.hash_text(text);
        if (try keys.find_text(parser.evaluator, &parser.symbols, hash, text)) |position| {
            return @ptrFromInt(parser.symbols.entries[position].value.bits());
        }
        const name = try parser.evaluator.intern_hashed(text, hash);
        const symbol = try parser.evaluator.heap.create_scratch(ast.Symbol, .{ .name = name });
        try keys.append(parser.evaluator, &parser.symbols, hash, .from_object(name), .from_object(symbol));
        return symbol;
    }
};

pub fn parse(evaluator: *Evaluator, source: []const u8) Error!ast.File {
    return parse_file(evaluator, source, true);
}

/// Parses a file, but reads no annotation as a type. It takes annotations in every dialect, with any names.
pub fn parse_without_types(evaluator: *Evaluator, source: []const u8) Error!ast.File {
    return parse_file(evaluator, source, false);
}

/// The call whose parenthesis is at the offset, or null. The source has no syntax error. Each token takes steps.
pub fn find_call(evaluator: *Evaluator, source: []const u8, offset: u32) Error!?*ast.Expression {
    var parser: Parser = .init(evaluator, source, false);
    parser.sought_call = offset;
    parse_statements(&parser) catch |err| return parser.found_call orelse err;
    return null;
}

fn parse_statements(parser: *Parser) Error!void {
    try parser.advance();
    _ = try parser_statement.parse_file(parser);
}

fn parse_file(evaluator: *Evaluator, source: []const u8, reads_types: bool) Error!ast.File {
    if (source.len > limits.source_bytes_max) return evaluator.fail_syntax(0, "the file has more than {d} bytes", .{limits.source_bytes_max});
    if (!stdx.unicode.utf8.is_valid(source, evaluator.options.features)) return evaluator.fail_syntax(0, "the file is not UTF-8", .{});
    var parser: Parser = .init(evaluator, source, reads_types);
    try parser.advance();
    return parser_statement.parse_file(&parser);
}
