//! The objects of the heap. Each one starts with a `Header`, which names its kind. An object never moves, and
//! only a reset of the whole heap frees it.
const std = @import("std");
const code_module = @import("../compile/code.zig");
const table_module = @import("table.zig");
const type_module = @import("../types/type.zig");
const value_module = @import("value.zig");
const arguments_module = @import("../run/arguments.zig");
const evaluator_module = @import("../run/evaluator.zig");

const Value = value_module.Value;
const Evaluator = evaluator_module.Evaluator;

pub const Kind = enum(u8) {
    none,
    boolean,
    integer,
    float,
    string,
    bytes,
    list,
    tuple,
    dict,
    set,
    range,
    function,
    builtin,
    bound_method,
    /// What `elems`, `elem_ords`, `codepoints` and `codepoint_ords` return.
    string_view,
    structure,
    /// A value of the host program.
    native,
    /// An index that only the host can read. See `Handle`.
    handle,
    /// The variable that a nested function shares with the function around it. No expression has a cell as its
    /// value.
    cell,

    pub const count = @typeInfo(Kind).@"enum".fields.len;

    pub fn type_name(kind: Kind) []const u8 {
        return switch (kind) {
            .none => "NoneType",
            .boolean => "bool",
            .integer => "int",
            .structure => "struct",
            .builtin, .bound_method => "builtin_function_or_method",
            .string_view => "string.elems",
            else => @tagName(kind),
        };
    }
};

pub const Header = extern struct { kind: Kind };

/// An integer that does not fit in 63 bits: a sign and a magnitude of 64-bit limbs, the lowest first.
pub const Integer = extern struct {
    header: Header = .{ .kind = .integer },
    is_negative: bool,
    len: u32,

    pub const object_kind: Kind = .integer;

    pub fn limbs(integer: *Integer) []std.math.big.Limb {
        const first: [*]std.math.big.Limb = @ptrFromInt(@intFromPtr(integer) + @sizeOf(Integer));
        return first[0..integer.len];
    }

    pub fn to_const(integer: *Integer) std.math.big.int.Const {
        return .{ .limbs = integer.limbs(), .positive = !integer.is_negative };
    }
};

pub const Float = extern struct {
    header: Header = .{ .kind = .float },
    number: f64,

    pub const object_kind: Kind = .float;
};

/// Text in UTF-8, or the bytes that a slice through a code point leaves.
pub const String = extern struct {
    header: Header = .{ .kind = .string },
    len: u32,
    /// Zero until the first use.
    hash: u32 = 0,

    pub const object_kind: Kind = .string;

    pub inline fn text(string: *const String) []const u8 {
        const first: [*]const u8 = @ptrFromInt(@intFromPtr(string) + @sizeOf(String));
        return first[0..string.len];
    }
};

pub const Bytes = extern struct {
    header: Header = .{ .kind = .bytes },
    len: u32,
    hash: u32 = 0,

    pub const object_kind: Kind = .bytes;

    pub inline fn text(bytes: *const Bytes) []const u8 {
        const first: [*]const u8 = @ptrFromInt(@intFromPtr(bytes) + @sizeOf(Bytes));
        return first[0..bytes.len];
    }
};

pub const List = extern struct {
    header: Header = .{ .kind = .list },
    /// The number of iterations over the list that have not ended. Until it is zero, nothing may change the list.
    iterators: u32 = 0,
    len: u32 = 0,
    capacity: u32 = 0,
    items: [*]Value = undefined,

    pub const object_kind: Kind = .list;

    pub inline fn slice(list: *const List) []Value {
        return list.items[0..list.len];
    }
};

pub const Tuple = extern struct {
    header: Header = .{ .kind = .tuple },
    len: u32,

    pub const object_kind: Kind = .tuple;

    pub inline fn slice(tuple: *const Tuple) []Value {
        const first: [*]Value = @ptrFromInt(@intFromPtr(tuple) + @sizeOf(Tuple));
        return first[0..tuple.len];
    }
};

pub const Dict = extern struct {
    header: Header = .{ .kind = .dict },
    iterators: u32 = 0,
    table: table_module.Table = .{},

    pub const object_kind: Kind = .dict;
};

pub const Set = extern struct {
    header: Header = .{ .kind = .set },
    iterators: u32 = 0,
    table: table_module.Table = .{},

    pub const object_kind: Kind = .set;
};

pub const Range = extern struct {
    header: Header = .{ .kind = .range },
    start: i64,
    stop: i64,
    step: i64,
    len: i64,

    pub const object_kind: Kind = .range;

    pub inline fn at(range: *const Range, index: i64) i64 {
        std.debug.assert(index >= 0 and index < range.len);
        return range.start + index * range.step;
    }
};

/// A function of a Starlark file. After it lie the defaults of its optional parameters, and then the cells of
/// the variables that it shares with the functions around it.
pub const Function = extern struct {
    header: Header = .{ .kind = .function },
    defaults_len: u32,
    code: *code_module.Code,

    pub const object_kind: Kind = .function;

    pub inline fn defaults(function: *const Function) [*]Value {
        return @ptrFromInt(@intFromPtr(function) + @sizeOf(Function));
    }

    pub inline fn captured(function: *const Function) [*]Value {
        return function.defaults() + function.defaults_len;
    }
};

/// A variable that two functions share.
pub const Cell = extern struct {
    header: Header = .{ .kind = .cell },
    content: Value,

    pub const object_kind: Kind = .cell;
};

/// A function that Zig code implements.
pub const Builtin = extern struct {
    header: Header = .{ .kind = .builtin },
    name_len: u32,
    name_text: [*]const u8,
    /// A `Call`. An `extern` struct cannot name the type of a Zig function.
    implementation: *const anyopaque,
    /// A pointer for the host, which its function reads as `arguments.function.context`.
    context: ?*anyopaque = null,
    /// What the function takes and returns, or null when the checker shall allow every call.
    signature: ?*const type_module.Signature = null,

    pub const object_kind: Kind = .builtin;
    pub const Call = *const fn (evaluator: *Evaluator, arguments: *const arguments_module.Arguments) evaluator_module.Error!Value;

    pub fn init(text: []const u8, implementation: Call) Builtin {
        return .{ .name_len = @intCast(text.len), .name_text = text.ptr, .implementation = @ptrCast(implementation) };
    }

    /// One for each declaration of `functions`. `signatures` has the signature of the same name.
    pub fn init_all(comptime functions: type, comptime signatures: type) [std.meta.declarations(functions).len]Builtin {
        var made: [std.meta.declarations(functions).len]Builtin = undefined;
        for (&made, std.meta.declarations(functions)) |*builtin, declaration| {
            builtin.* = .init(declaration.name, @field(functions, declaration.name));
            builtin.signature = &@field(signatures, declaration.name);
        }
        return made;
    }

    pub inline fn call(builtin: *const Builtin, evaluator: *Evaluator, arguments: *const arguments_module.Arguments) evaluator_module.Error!Value {
        try evaluator.spend(1);
        const implementation: Call = @ptrCast(@alignCast(builtin.implementation));
        return implementation(evaluator, arguments);
    }

    pub fn name(builtin: *const Builtin) []const u8 {
        return builtin.name_text[0..builtin.name_len];
    }
};

/// A method with its receiver, such as `"".join` without its call.
pub const BoundMethod = extern struct {
    header: Header = .{ .kind = .bound_method },
    method: *const Builtin,
    receiver: Value,

    pub const object_kind: Kind = .bound_method;
};

/// The elements of a string or of a bytes value, which an iteration makes one at a time.
pub const StringView = extern struct {
    header: Header = .{ .kind = .string_view },
    unit: Unit,
    is_ordinal: bool,
    /// The number of elements, which is not the number of bytes when they are code points.
    len: u32,
    source: Value,

    pub const object_kind: Kind = .string_view;
    pub const Unit = enum(u8) { byte, codepoint };

    pub fn type_name(view: *const StringView) []const u8 {
        if (view.source.is_kind(.bytes)) return "bytes.elems";
        return if (view.unit == .byte) "string.elems" else "string.codepoints";
    }

    pub fn text(view: *const StringView) []const u8 {
        if (view.source.as(String)) |string| return string.text();
        return view.source.cast(Bytes).text();
    }
};

/// What `struct(a = 1)` gives: names and values, sorted by name.
pub const Structure = extern struct {
    header: Header = .{ .kind = .structure },
    len: u32,
    /// The type of the host that the struct has, or null for one that `struct` made.
    record: ?*const type_module.Record = null,

    pub const object_kind: Kind = .structure;

    pub fn names(structure: *const Structure) []Value {
        const first: [*]Value = @ptrFromInt(@intFromPtr(structure) + @sizeOf(Structure));
        return first[0..structure.len];
    }

    pub fn values(structure: *const Structure) []Value {
        return (structure.names().ptr + structure.len)[0..structure.len];
    }
};

/// A value of the host program. A file can pass it on, compare it by identity, use it as a key and read its
/// attributes.
pub const Native = extern struct {
    header: Header = .{ .kind = .native },
    interface: *const Interface,
    pointer: *anyopaque,

    pub const object_kind: Kind = .native;

    pub const Interface = struct {
        type_name: []const u8,
        /// The value of an attribute, or null when there is none of that name.
        attribute: ?*const fn (evaluator: *Evaluator, pointer: *anyopaque, name: []const u8) evaluator_module.Error!?Value = null,
    };
};

/// What `alondra.Handle` becomes in a file. Unlike a `Native`, it has a type that the checker knows, and no attributes.
pub const Handle = extern struct {
    header: Header = .{ .kind = .handle },
    index: u32,
    type: *const type_module.Handle,

    pub const object_kind: Kind = .handle;

    pub fn is_equal(left: *const Handle, right: *const Handle) bool {
        return left.type == right.type and left.index == right.index;
    }
};

comptime {
    // A string's bytes follow its header with no gap, and each other object ends on a whole word.
    std.debug.assert(@sizeOf(String) == 12 and @sizeOf(Bytes) == 12);
    for (.{ Integer, Float, List, Tuple, Dict, Set, Range, Function, Cell, Builtin, BoundMethod, StringView, Structure, Native, Handle }) |Object| {
        std.debug.assert(@sizeOf(Object) % 8 == 0 and @alignOf(Object) <= 8);
        std.debug.assert(@offsetOf(Object, "header") == 0);
    }
}
