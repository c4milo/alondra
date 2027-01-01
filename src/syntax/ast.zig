//! The syntax tree of one file. Its nodes lie in the scratch end of the heap, and end with the compilation.
const failure = @import("../run/failure.zig");
const object = @import("../value/object.zig");
const stack_module = @import("stack.zig");
const token_module = @import("token.zig");
const tokenizer = @import("tokenizer.zig");
const type_module = @import("../types/type.zig");
const value_module = @import("../value/value.zig");

const Place = failure.Place;
const Range = token_module.Range;
const Type = type_module.Type;
const Value = value_module.Value;

/// One name of a file. Every identifier with the same text shares it, so the resolver finds what a name
/// means now with one load.
pub const Symbol = struct {
    name: *object.String,
    /// The innermost binding of the name where the resolver is, or null when nothing binds it.
    binding: ?*Binding = null,

    pub fn text(symbol: *const Symbol) []const u8 {
        return symbol.name.text();
    }
};

/// What a name refers to.
pub const Binding = struct {
    symbol: *Symbol,
    kind: Kind,
    /// The function that has the variable, or null for a predeclared name.
    owner: ?*Function,
    /// Where the source binds the name first.
    position: u32,
    /// The register of a local variable, or the number of a global one.
    index: u32 = 0,
    /// Which block of the owner binds it: the number of bindings that were open when the block began.
    block: usize = 0,
    /// The value of a predeclared name.
    value: Value = .unbound,
    /// Whether a nested function uses the variable, so that it lives in a cell.
    is_captured: bool = false,
    /// Whether a `load` binds the name, so that other modules cannot load it from here.
    is_loaded: bool = false,
    /// Whether the file reads the variable. Only the linter sets it.
    is_read: bool = false,
    /// The binding that this one hides. The resolver restores it at the end of the block.
    hidden: ?*Binding = null,

    /// The checker sets the fields from here on. This one is the type of the annotation, or that of a loaded or
    /// a predeclared name.
    declared: ?Type = null,
    /// The types of all the values that the variable gets.
    assigned: Type = .never,
    /// The type where the checker is, or null when it knows no more than `declared` and `assigned`.
    current: ?Type = null,
    /// The type at the end of a branch, while the checker joins it with another branch.
    joined: ?Type = null,
    /// Whether the checker has joined the type already.
    is_joined: bool = false,
    /// The access paths from this variable that a condition has read, each one field or element long. Longer ones follow
    /// from the bindings of these.
    paths: ?*AccessPath = null,

    pub const Kind = enum { local, global, predeclared };
};

/// A field or an element of the value of a variable. See `check/checker_path.zig`.
pub const AccessPath = struct {
    key: Key,
    binding: Binding,
    next: ?*AccessPath,

    pub const Key = union(enum) { field: *Symbol, element: i64 };
};

pub const Expression = struct {
    /// The offset in the source that a failure names: that of the operator, or else the start.
    position: u32,
    /// The levels of the tree below, this one included.
    height: u32,
    /// The offsets of the first byte of the expression and of the byte after it, with the parentheses around it.
    start: u32,
    end: u32,
    data: Data,

    pub const Data = union(enum) {
        identifier: Identifier,
        constant: Value,
        list: []const *Expression,
        tuple: []const *Expression,
        dict: []const Entry,
        comprehension: *Comprehension,
        conditional: *Conditional,
        unary: Unary,
        binary: Binary,
        /// `and`, `or`
        logical: Logical,
        call: *Call,
        dot: Dot,
        index: Index,
        slice: *Slice,
        lambda: *Function,
    };

    pub fn range(expression: *const Expression) Range {
        return .{ .start = expression.start, .end = expression.end };
    }

    /// The place of an error in the whole expression.
    pub fn place(expression: *const Expression) Place {
        return .{ .offset = expression.position, .range = expression.range() };
    }

    /// The name of a variable or of an attribute, or null for another expression.
    pub fn name(expression: *const Expression) ?[]const u8 {
        return switch (expression.data) {
            .identifier => |identifier| identifier.symbol.text(),
            .dot => |dot| dot.symbol.text(),
            else => null,
        };
    }
};

/// The name at the end of `a.b`, or the whole expression when it is no such name.
pub fn name_range(function: *const Expression, source: []const u8) Range {
    if (function.data != .dot) return function.range();
    const end = tokenizer.find_range(source, function.position).end;
    return .{ .start = end - @as(u32, @intCast(function.data.dot.symbol.text().len)), .end = end };
}

/// Where the expression starts whose operator or first token is at `position`.
pub fn start_of(position: u32, data: Expression.Data) u32 {
    return switch (data) {
        .binary => |binary| binary.left.start,
        .logical => |logical| logical.left.start,
        .conditional => |conditional| conditional.if_true.start,
        .call => |call| call.function.start,
        .dot => |dot| dot.object.start,
        .index => |index| index.object.start,
        .slice => |slice| slice.object.start,
        .tuple => |items| if (items.len > 0) items[0].start else position,
        .identifier, .constant, .list, .dict, .comprehension, .unary, .lambda => position,
    };
}

/// The levels of a tree whose root holds `data`.
pub fn height_of(data: Expression.Data) u32 {
    return 1 + switch (data) {
        .identifier, .constant => 0,
        .list, .tuple => |items| highest(items),
        .dict => |entries| blk: {
            var height: u32 = 0;
            for (entries) |entry| height = @max(height, entry.key.height, entry.value.height);
            break :blk height;
        },
        .comprehension => |comprehension| height_of_comprehension(comprehension),
        .conditional => |conditional| @max(conditional.condition.height, conditional.if_true.height, conditional.if_false.height),
        .unary => |unary| unary.operand.height,
        .binary => |binary| @max(binary.left.height, binary.right.height),
        .logical => |logical| @max(logical.left.height, logical.right.height),
        .call => |call| height_of_call(call),
        .dot => |dot| dot.object.height,
        .index => |index| @max(index.object.height, index.index.height),
        .slice => |slice| @max(slice.object.height, height_or_zero(slice.start), height_or_zero(slice.stop), height_or_zero(slice.step)),
        .lambda => |function| height_of_lambda(function),
    };
}

fn height_or_zero(expression: ?*const Expression) u32 {
    return if (expression) |known| known.height else 0;
}

fn highest(items: []const *Expression) u32 {
    var height: u32 = 0;
    for (items) |item| height = @max(height, item.height);
    return height;
}

fn height_of_call(call: *const Call) u32 {
    var height = @max(call.function.height, highest(call.positional), height_or_zero(call.rest), height_or_zero(call.options));
    for (call.named) |named| height = @max(height, named.value.height);
    return height;
}

fn height_of_lambda(function: *const Function) u32 {
    var height = function.body.expression.height;
    for (function.parameters) |parameter| height = @max(height, height_or_zero(parameter.default));
    return height;
}

/// Each clause lies inside the one before it, so each one adds a level.
fn height_of_comprehension(comprehension: *const Comprehension) u32 {
    var height = @max(comprehension.value.height, height_or_zero(comprehension.key));
    for (comprehension.clauses) |clause| height = @max(height, switch (clause) {
        .loop => |loop| @max(loop.target.height, loop.iterable.height),
        .condition => |condition| condition.height,
    });
    return height + @as(u32, @intCast(comprehension.clauses.len));
}

pub const Identifier = struct { symbol: *Symbol, binding: ?*Binding = null };
pub const Entry = struct { position: u32, key: *Expression, value: *Expression };
pub const Conditional = struct { condition: *Expression, if_true: *Expression, if_false: *Expression };
pub const Unary = struct { operator: token_module.Kind, operand: *Expression };
pub const Binary = struct { operator: Operator, left: *Expression, right: *Expression };
pub const Logical = struct { is_and: bool, left: *Expression, right: *Expression };
pub const Dot = struct { object: *Expression, symbol: *Symbol };
pub const Index = struct { object: *Expression, index: *Expression };
pub const Slice = struct { object: *Expression, start: ?*Expression, stop: ?*Expression, step: ?*Expression };

pub const Operator = enum {
    equal,
    not_equal,
    less,
    less_or_equal,
    greater,
    greater_or_equal,
    in,
    not_in,
    bit_or,
    bit_xor,
    bit_and,
    shift_left,
    shift_right,
    add,
    subtract,
    multiply,
    divide,
    floor_divide,
    modulo,

    pub fn text(operator: Operator) []const u8 {
        return switch (operator) {
            .equal => "==",
            .not_equal => "!=",
            .less => "<",
            .less_or_equal => "<=",
            .greater => ">",
            .greater_or_equal => ">=",
            .in => "in",
            .not_in => "not in",
            .bit_or => "|",
            .bit_xor => "^",
            .bit_and => "&",
            .shift_left => "<<",
            .shift_right => ">>",
            .add => "+",
            .subtract => "-",
            .multiply => "*",
            .divide => "/",
            .floor_divide => "//",
            .modulo => "%",
        };
    }

    pub fn is_comparison(operator: Operator) bool {
        return @intFromEnum(operator) <= @intFromEnum(Operator.not_in);
    }
};

pub const Call = struct {
    function: *Expression,
    positional: []const *Expression,
    named: []const Named,
    /// `*rest`
    rest: ?*Expression,
    /// `**options`
    options: ?*Expression,

    pub const Named = struct {
        position: u32,
        symbol: *Symbol,
        value: *Expression,

        pub fn name_range(named: *const Named) Range {
            return .{ .start = named.position, .end = named.position + @as(u32, @intCast(named.symbol.text().len)) };
        }
    };
};

pub const Comprehension = struct {
    /// The key of a dict comprehension, or null for a list.
    key: ?*Expression,
    value: *Expression,
    clauses: []const Clause,
    bindings: []*Binding = &.{},

    pub const Clause = union(enum) {
        loop: Loop,
        condition: *Expression,
    };
    pub const Loop = struct { position: u32, target: *Expression, iterable: *Expression };
};

pub const Parameter = struct {
    position: u32,
    /// Null for a bare `*`.
    symbol: ?*Symbol,
    kind: Kind,
    default: ?*Expression = null,
    /// The type after the colon, which only a dialect with types allows.
    annotation: ?Type = null,
    binding: ?*Binding = null,

    pub const Kind = enum { plain, rest, options };

    /// Whether each call must give it a value.
    pub fn is_required(parameter: *const Parameter) bool {
        return parameter.kind == .plain and parameter.default == null;
    }
};

/// A `def`, a `lambda`, or the code of the file itself.
pub const Function = struct {
    position: u32,
    /// Null for a lambda and for the file.
    symbol: ?*Symbol,
    parameters: []const *Parameter,
    result: ?Type = null,
    body: Body,

    /// The resolver sets the fields from here on.
    parent: ?*Function = null,
    binding: ?*Binding = null,
    locals_len: u32 = 0,
    /// The name of each variable, by register.
    names: stack_module.Stack(*Symbol) = .{},
    /// How many of the variables of a file are globals. They come first.
    globals_len: u32 = 0,
    /// The variables of the functions around it that this one uses, in the order of their cells.
    captured: stack_module.Stack(*Binding) = .{},
    /// What the checker found for the calls of the function. Null until it has read the definition.
    signature: ?*const type_module.Signature = null,

    pub const Body = union(enum) { statements: []const *Statement, expression: *Expression };
};

pub const Statement = struct {
    start: u32,
    /// The offset in the source that a failure names: that of the operator for an assignment, or else the start.
    position: u32,
    data: Data,

    pub const Data = union(enum) {
        expression: *Expression,
        assign: Assign,
        augment: Augment,
        def: *Function,
        @"return": ?*Expression,
        @"if": If,
        @"for": *For,
        load: *Load,
        @"break",
        @"continue",
        pass,
    };
};

pub const Assign = struct { target: *Expression, value: *Expression, annotation: ?Type = null };
pub const Augment = struct { operator: Operator, target: *Expression, value: *Expression };
pub const If = struct {
    condition: *Expression,
    then: []const *Statement,
    otherwise: []const *Statement,
    /// Whether the source has `elif`. The statement is then alone in the `otherwise` of another `if`.
    is_elif: bool,
};
pub const For = struct { target: *Expression, iterable: *Expression, body: []const *Statement };

pub const Load = struct {
    module: *object.String,
    module_position: u32,
    names: []const Name,

    pub const Name = struct { position: u32, local: *Symbol, original: *object.String, binding: ?*Binding = null };
};

/// A file after the parser.
pub const File = struct {
    function: *Function,
    loads: []const *Load,
};
