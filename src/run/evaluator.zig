//! One interpreter: its memory, its stack, and the modules that it has run. It uses one thread.
const std = @import("std");
const stdx = @import("stdx");
const attributes = @import("attributes.zig");
const code_module = @import("../compile/code.zig");
const comparison = @import("../value/comparison.zig");
const dispatch = @import("dispatch.zig");
const failure_module = @import("failure.zig");
const function_call = @import("function_call.zig");
const heap_module = @import("../value/heap.zig");
const keys = @import("../value/keys.zig");
const limits = @import("../limits.zig");
const loading = @import("loading.zig");
const object = @import("../value/object.zig");
const representation = @import("../value/representation.zig");
const spelling = @import("spelling.zig");
const table_module = @import("../value/table.zig");
const text_builder = @import("../value/text_builder.zig");
const universal = @import("../builtin/universal.zig");
const value_module = @import("../value/value.zig");

const Allocator = std.mem.Allocator;
const Code = code_module.Code;
const Failure = failure_module.Failure;
const Heap = heap_module.Heap;
const Module = code_module.Module;
const Position = failure_module.Position;
const String = object.String;
const Value = value_module.Value;

/// `Failed` says that `Evaluator.failure` tells what went wrong.
pub const Error = error{ Failed, HeapFull };

pub const nearest = spelling.nearest;
pub const Nearest = spelling.Nearest;

/// The parts of the language that the specification leaves to each program.
pub const Dialect = struct {
    /// Whether a file may write types, as in `def f(x: int) -> str:`.
    types: bool = false,
    /// Whether a file may give a global a second value.
    global_reassignment: bool = false,
    /// Whether `if` and `for` may stand outside a function.
    top_level_control: bool = false,
};

/// Gives the source of the modules that `load` names.
pub const Loader = struct {
    context: ?*anyopaque = null,
    /// The source must live as long as the evaluator. Null says that there is no such module.
    find: *const fn (context: ?*anyopaque, name: []const u8) ?[]const u8,
};

/// Takes what `print` writes: one line, without its end.
pub const Printer = struct {
    context: ?*anyopaque = null,
    write: *const fn (context: ?*anyopaque, line: []const u8) void,
};

pub const Options = struct {
    /// The bytes of all the values that the files make. Nothing is freed before `deinit` or `reset`.
    heap_bytes: usize = 256 << 20,
    /// The steps of one run, or null for no limit. A step is a call, a turn of a loop, or an element that a
    /// built-in function or a comparison reads.
    steps_max: ?u64 = null,
    dialect: Dialect = .{},
    loader: ?Loader = null,
    printer: ?Printer = null,
    features: stdx.platform.CpuFeatures = .target(),
};

/// A call of a Starlark function that has not returned, with what its caller needs then.
pub const Frame = struct {
    code: *Code,
    ip: [*]const dispatch.Instruction,
    registers: [*]Value,
    constants: [*]const Value,
    globals: [*]Value,
    destination: *Value,
};

pub const Evaluator = struct {
    heap: Heap,
    /// The globals of the function that runs.
    globals: [*]Value,
    /// The innermost call. The first frame is of no call.
    frame: [*]Frame,
    steps_left: u64,
    /// Where the free registers start, while a built-in function runs.
    stack_top: [*]Value,
    /// The instruction and the registers of the function that failed.
    ip: [*]const dispatch.Instruction = undefined,
    registers: [*]Value = undefined,
    constants: [*]const Value = undefined,

    options: Options,
    stack: []Value,
    frames: []Frame,
    /// Every name and every short text of a source, so that each has one object.
    interned: table_module.Table = .{},
    defined: table_module.Table = .{},
    modules: table_module.Table = .{},
    reentries: u32 = 0,
    load_depth: u32 = 0,
    /// The module that is compiled now.
    compiled: ?*const Module = null,
    failure: Failure = .{},

    /// The memory of the heap has its alignment, and a size that is a multiple of it.
    const HeapBlock = extern struct { bytes: [Heap.block_alignment]u8 align(Heap.block_alignment) };

    /// `Allocator.alloc` writes each byte in the safe modes, so it would touch every page. This does not.
    fn allocate(comptime Item: type, gpa: Allocator, len: usize) Allocator.Error![]Item {
        const memory = gpa.rawAlloc(len * @sizeOf(Item), .of(Item), @returnAddress()) orelse return error.OutOfMemory;
        return @as([*]Item, @ptrCast(@alignCast(memory)))[0..len];
    }

    fn free(comptime Item: type, gpa: Allocator, items: []Item) void {
        gpa.rawFree(@ptrCast(items), .of(Item), @returnAddress());
    }

    pub fn init(evaluator: *Evaluator, gpa: Allocator, options: Options) Allocator.Error!void {
        const stack = try allocate(Value, gpa, limits.stack_registers_max);
        errdefer free(Value, gpa, stack);
        const frames = try allocate(Frame, gpa, limits.frames_max + 1);
        errdefer free(Frame, gpa, frames);
        const blocks = try allocate(HeapBlock, gpa, std.math.divCeil(usize, options.heap_bytes, Heap.block_alignment) catch unreachable);
        evaluator.* = .{
            .heap = .init(std.mem.sliceAsBytes(blocks)),
            .options = options,
            .stack = stack,
            .frames = frames,
            .globals = stack.ptr,
            .frame = frames.ptr,
            .steps_left = options.steps_max orelse std.math.maxInt(u64),
            .stack_top = stack.ptr,
        };
    }

    pub fn deinit(evaluator: *Evaluator, gpa: Allocator) void {
        free(HeapBlock, gpa, @ptrCast(evaluator.heap.memory));
        free(Frame, gpa, evaluator.frames);
        free(Value, gpa, evaluator.stack);
        evaluator.* = undefined;
    }

    /// Forgets every module, name and value, and keeps the memory.
    pub fn reset(evaluator: *Evaluator) void {
        evaluator.heap.reset();
        evaluator.interned = .{};
        evaluator.defined = .{};
        evaluator.modules = .{};
        evaluator.compiled = null;
        evaluator.unwind(evaluator.frames.ptr);
        evaluator.stack_top = evaluator.stack.ptr;
        evaluator.steps_left = evaluator.options.steps_max orelse std.math.maxInt(u64);
    }

    /// Gives every later file a name with this value.
    pub fn define(evaluator: *Evaluator, name: []const u8, value: Value) Heap.Error!void {
        try evaluator.defined.put_string(&evaluator.heap, try evaluator.intern(name), value);
    }

    pub fn predeclared(evaluator: *const Evaluator, name: []const u8) ?Value {
        if (evaluator.defined.find_text(keys.hash_text(name), name)) |position| return evaluator.defined.entries[position].value;
        return universal.find(name);
    }

    pub fn consider_predeclared(evaluator: *const Evaluator, near: *Nearest) void {
        for (evaluator.defined.all()) |entry| near.consider(entry.key.cast(String).text());
        for (universal.names) |name| near.consider(name);
    }

    // Texts.

    pub fn intern(evaluator: *Evaluator, text: []const u8) Heap.Error!*String {
        return evaluator.intern_hashed(text, keys.hash_text(text));
    }

    pub fn intern_hashed(evaluator: *Evaluator, text: []const u8, hash: u32) Heap.Error!*String {
        if (evaluator.interned.find_text(hash, text)) |position| return evaluator.interned.entries[position].key.cast(String);
        const string = try evaluator.heap.new_string(text);
        string.hash = hash;
        try evaluator.interned.append(&evaluator.heap, hash, .from_object(string), .none);
        return string;
    }

    /// The one object with the text of the builder, which it ends.
    pub fn intern_built(evaluator: *Evaluator, builder: *text_builder.TextBuilder) Heap.Error!*String {
        const text = builder.written();
        const hash = keys.hash_text(text);
        if (evaluator.interned.find_text(hash, text)) |position| return evaluator.interned.entries[position].key.cast(String);
        const string = try builder.finish();
        string.hash = hash;
        try evaluator.interned.append(&evaluator.heap, hash, .from_object(string), .none);
        return string;
    }

    // Failures.

    pub fn fail(evaluator: *Evaluator, comptime format: []const u8, arguments: anytype) Error {
        @branchHint(.cold);
        evaluator.failure = .{};
        evaluator.failure.write_message(format, arguments);
        return error.Failed;
    }

    /// A failure whose message shows a value between two texts.
    pub fn fail_value(evaluator: *Evaluator, before: []const u8, value: Value, after: []const u8) Error {
        @branchHint(.cold);
        var builder: text_builder.TextBuilder = .init(&evaluator.heap);
        try representation.write(&builder, value);
        return evaluator.fail("{s}{s}{s}", .{ before, builder.written(), after });
    }

    /// The file is no Starlark at this offset of its source.
    pub fn fail_syntax(evaluator: *Evaluator, at: u32, comptime format: []const u8, arguments: anytype) Error {
        @branchHint(.cold);
        evaluator.failure = .{ .kind = .syntax, .position = .find(evaluator.file_name(), evaluator.source(), at) };
        evaluator.failure.write_message(format, arguments);
        return error.Failed;
    }

    /// Counts the elements that a built-in function reads, so that `steps_max` bounds it too.
    pub inline fn spend(evaluator: *Evaluator, steps: usize) Error!void {
        if (steps > evaluator.steps_left) return evaluator.fail_steps();
        evaluator.steps_left -= steps;
    }

    /// The run has used all its steps.
    pub fn fail_steps(evaluator: *Evaluator) Error {
        evaluator.failure = .{ .kind = .step_limit };
        evaluator.failure.write_message("the run took more than {d} steps", .{evaluator.options.steps_max.?});
        return error.Failed;
    }

    /// The source of the file that is compiled now.
    pub fn source(evaluator: *const Evaluator) []const u8 {
        return evaluator.compiled.?.source;
    }

    pub fn file_name(evaluator: *const Evaluator) []const u8 {
        return evaluator.compiled.?.name;
    }

    /// Says that the heap is full, when that is why the run stopped.
    pub fn explain(evaluator: *Evaluator, err: Error) error{Failed} {
        @branchHint(.cold);
        if (err == error.HeapFull) {
            evaluator.failure = .{ .kind = .heap_full };
            evaluator.failure.write_message("the heap of {d} bytes is full", .{evaluator.heap.memory.len});
        }
        return error.Failed;
    }

    /// Adds to the failure the calls above `base`, and ends them.
    pub fn end_failed_calls(evaluator: *Evaluator, base: [*]Frame) void {
        const failure = &evaluator.failure;
        var ip = evaluator.ip;
        var registers = evaluator.registers;
        var frame = evaluator.frame;
        while (frame != base) : (frame -= 1) {
            const code = frame[0].code;
            code.end_loops(ip, registers);
            if (failure.calls_len < limits.backtrace_max) {
                const position: Position = .find(code.module.name, code.module.source, code.position_of(ip));
                if (failure.calls_len == 0) failure.position = position;
                failure.calls_storage[failure.calls_len] = .{ .function = code.name.text(), .position = position };
                failure.calls_len += 1;
            }
            // The next one out waits after its call.
            ip = frame[0].ip - 1;
            registers = frame[0].registers;
        }
        evaluator.unwind(base);
    }

    fn unwind(evaluator: *Evaluator, base: [*]Frame) void {
        while (evaluator.frame != base) : (evaluator.frame -= 1) {
            evaluator.frame[0].code.is_active = false;
            evaluator.globals = evaluator.frame[0].globals;
        }
    }

    /// Runs a file. The source must live as long as the evaluator. After an error, `failure` tells what
    /// went wrong. A function of the host cannot call it while a file runs.
    pub fn evaluate(evaluator: *Evaluator, name: []const u8, text: []const u8) error{Failed}!*Module {
        // The end of a file freezes every value, so another file must not run meanwhile.
        if (evaluator.load_depth != 0 or evaluator.frame != evaluator.frames.ptr) {
            return evaluator.explain(evaluator.fail("cannot evaluate {s} while a file runs: use load", .{name}));
        }
        return loading.run(evaluator, name, text) catch |err| evaluator.explain(err);
    }

    /// Calls any function with values, from the host or from a built-in function.
    pub fn call(evaluator: *Evaluator, function: Value, arguments: []const Value) Error!Value {
        return function_call.call_value(evaluator, function, .{ .positional = arguments });
    }

    // What a host can ask of values.

    /// `value.name`: a field of a struct or a method. It fails when the value has no such attribute.
    pub fn attribute(evaluator: *Evaluator, value: Value, name: []const u8) Error!Value {
        return attributes.get(evaluator, value, try evaluator.intern(name));
    }

    pub fn is_equal(evaluator: *Evaluator, left: Value, right: Value) Error!bool {
        return comparison.is_equal(evaluator, left, right);
    }

    /// `left < right`, which fails for values without an order.
    pub fn is_less(evaluator: *Evaluator, left: Value, right: Value) Error!bool {
        return comparison.compare(evaluator, .less, left, right);
    }

    /// `item in container`.
    pub fn contains(evaluator: *Evaluator, container: Value, item: Value) Error!bool {
        return comparison.contains(evaluator, container, item);
    }

    /// The text that `repr` gives.
    pub fn representation_of(evaluator: *Evaluator, value: Value) Heap.Error![]const u8 {
        var builder: text_builder.TextBuilder = .init(&evaluator.heap);
        try representation.write(&builder, value);
        return (try builder.finish()).text();
    }

    pub inline fn is_mutable(evaluator: *const Evaluator, pointer: *const anyopaque) bool {
        return evaluator.heap.is_mutable(pointer);
    }
};
