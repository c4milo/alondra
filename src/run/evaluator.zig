//! One interpreter: its memory, its stack, and the modules that it has run. One thread uses it. Another thread can
//! call only `Evaluator.cancel`.
const std = @import("std");
const stdx = @import("stdx");
const attributes = @import("attributes.zig");
const code_module = @import("../compile/code.zig");
const cognitive_complexity = @import("../lint/cognitive_complexity.zig");
const comparison = @import("../value/comparison.zig");
const definition = @import("../host/definition.zig");
const diagnostic = @import("../lint/diagnostic.zig");
const dispatch = @import("dispatch.zig");
const failure_module = @import("failure.zig");
const formatter = @import("../format/formatter.zig");
const function_call = @import("function_call.zig");
const heap_module = @import("../value/heap.zig");
const host_call = @import("../host/host_call.zig");
const keys = @import("../value/keys.zig");
const limits = @import("../limits.zig");
const linter = @import("../lint/linter.zig");
const loading = @import("loading.zig");
const object = @import("../value/object.zig");
const representation = @import("../value/representation.zig");
const spelling = @import("spelling.zig");
const stack_trace = @import("stack_trace.zig");
const table_module = @import("../value/table.zig");
const text_builder = @import("../value/text_builder.zig");
const type_errors_module = @import("type_errors.zig");
const type_module = @import("../types/type.zig");
const universal = @import("../builtin/universal.zig");
const value_module = @import("../value/value.zig");

const Allocator = std.mem.Allocator;
const Code = code_module.Code;
const Failure = failure_module.Failure;
const Heap = heap_module.Heap;
const Module = code_module.Module;
const Position = failure_module.Position;
const String = object.String;
const Type = type_module.Type;
const Value = value_module.Value;

/// After `Failed`, `Evaluator.failure` tells what went wrong. After `HeapFull`, the heap has no more room, and
/// `failure` does not describe that. `evaluate` and `call` return `Failed` for a full heap too.
pub const Error = error{ Failed, HeapFull };

/// The bytes of a text that count as one step.
const step_bytes = 64;

pub const nearest = spelling.nearest;
pub const Nearest = spelling.Nearest;

/// The parts of the language that the specification leaves to each program.
pub const Dialect = struct {
    types: Types = .none,
    /// Whether a file may give a global a second value.
    global_reassignment: bool = false,
    /// Whether `if` and `for` may stand outside a function.
    top_level_control: bool = false,

    /// What a file may say about types, as in `def f(x: int) -> str:`.
    pub const Types = enum {
        /// An annotation is an error.
        none,
        /// The checker reads each file before any file runs. A file can leave out an annotation. The checker then
        /// finds the type itself, or allows every use.
        optional,
        /// As `optional`, but each parameter and each result of a `def` needs an annotation, and code must be right
        /// for every type that a value can have.
        required,
    };
};

const SourceFile = struct { name: []const u8, source: []const u8 };

/// Gives the source of the modules that `load` names.
pub const Loader = struct {
    context: ?*anyopaque = null,
    /// The source must stay valid until `reset` or `deinit`. Null says that there is no such module.
    find: *const fn (context: ?*anyopaque, name: []const u8) ?[]const u8,
};

/// Takes what `print` writes: one line, without its end.
pub const Printer = struct {
    context: ?*anyopaque = null,
    write: *const fn (context: ?*anyopaque, line: []const u8) void,
};

pub const Options = struct {
    /// The size of the heap, which holds the values, the compiled code and the working memory of the compiler.
    /// No value is freed before `reset` or `deinit`. The default is 256 MiB.
    heap_bytes: usize = 268_435_456,
    /// The steps that all the files and calls can take together until `reset`, or null for no limit. A step is a call
    /// of a function, a call in the result of `capture_trace`, an iteration of a loop, an element or 64 bytes of text
    /// that an operation reads, eight removed entries of a dict or a set that it passes, a conversion of the `%`
    /// operator such as `%s`, eight instructions that a search of `regex` can try, eight places of a hash table that a
    /// lookup or an insertion passes after the first 128, or an expression that the type checker reads. The checker
    /// reads the body of a loop more than once. A sort reads its elements several times. Each byte of a pattern of
    /// `regex` takes 160 steps when the pattern compiles.
    ///
    /// A file with 3,000 declarations of a resource takes about 70,000 steps, and most runs of 100 million take between
    /// one and ten seconds.
    steps_max: ?u64 = 100_000_000,
    dialect: Dialect = .{},
    loader: ?Loader = null,
    printer: ?Printer = null,
    features: stdx.platform.CpuFeatures = .target(),
};

/// A call of a Starlark function that has not returned. `code` is that of the function. The other fields are the
/// state of its caller, which the return restores.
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
    /// The innermost call. `frames[0]` belongs to no call.
    frame: [*]Frame,
    steps_left: u64,
    /// Whether the host has called `cancel` since the last `reset`.
    is_cancelled: std.atomic.Value(bool) = .init(false),
    /// Where the free registers start, while a built-in function runs.
    stack_top: [*]Value,
    /// The instruction that failed, or the one that called a built-in function or read an attribute. Without tail
    /// calls, `ip`, `registers` and `constants` are the state between two instructions too.
    ip: [*]const dispatch.Instruction = undefined,
    /// The registers of the function that failed.
    registers: [*]Value = undefined,
    constants: [*]const Value = undefined,

    options: Options,
    stack: []Value,
    frames: []Frame,
    /// Every name and every string literal of the sources, so that each text has one object.
    interned: table_module.Table = .{},
    defined: table_module.Table = .{},
    modules: table_module.Table = .{},
    /// The types of the host that annotations can name, as addresses.
    types: table_module.Table = .{},
    /// How many calls from Zig to a Starlark function have not returned.
    reentries: u32 = 0,
    /// For each of them, the `ip` to restore when it returns. It means nothing for a call from outside a run.
    reentry_ips: [limits.reentries_max][*]const dispatch.Instruction = undefined,
    load_depth: u32 = 0,
    /// The file that is compiled, formatted or scored now.
    compiled: ?SourceFile = null,
    failure: Failure = .{},
    /// The type errors that the checker has found so far in this `evaluate`. A host reads `Failure.type_errors`.
    type_errors: type_errors_module.TypeErrors = .{},

    /// The unit in which the heap is allocated. It gives the memory the alignment that the heap needs.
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

    /// Forgets every module, every value, and every name of `define`, `define_function` and `define_type`, and
    /// starts the count of steps again. It keeps the memory. Define the names again before the next file.
    pub fn reset(evaluator: *Evaluator) void {
        evaluator.heap.reset();
        evaluator.interned = .{};
        evaluator.defined = .{};
        evaluator.modules = .{};
        evaluator.types = .{};
        evaluator.compiled = null;
        evaluator.unwind(evaluator.frames.ptr);
        evaluator.stack_top = evaluator.stack.ptr;
        evaluator.steps_left = evaluator.options.steps_max orelse std.math.maxInt(u64);
        evaluator.is_cancelled.store(false, .monotonic);
    }

    /// Makes the run fail at its next step, and every later `evaluate` and `call` until `reset`. This is the only
    /// function that another thread can call while the evaluator runs. A signal handler can call it too. The evaluator
    /// must exist, so end the other thread, or its timer, before `deinit`. End it before `reset` too, or a late call can
    /// stop the next run.
    pub fn cancel(evaluator: *Evaluator) void {
        evaluator.is_cancelled.store(true, .monotonic);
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

    /// Gives every later file a function in Zig: `fn (context, evaluator: *Evaluator, parameters: P) Error!R`, where
    /// `context` is a pointer. The fields of the struct `P` are its parameters, which a call names. The checker knows
    /// their types and that of the result, and every call checks the values. The README lists the Zig types that a field can have.
    pub fn define_function(evaluator: *Evaluator, name: []const u8, context: anytype, comptime function: anytype) Error!void {
        return definition.define_function(evaluator, name, context, function);
    }

    /// Gives every later file the name of a Zig type for its annotations. A struct also gets a function of that
    /// name, which makes a value from its fields. An `alondra.Handle(T)` gets the name of `T` and no function. The
    /// call fails when the name already stands for another type.
    pub fn define_type(evaluator: *Evaluator, comptime Host: type) Error!void {
        return definition.define_type(evaluator, Host);
    }

    /// The type of the host with this name.
    pub fn find_type(evaluator: *const Evaluator, name: []const u8) ?Type {
        const position = evaluator.types.find_text(keys.hash_text(name), name) orelse return null;
        const found: *const Type = @ptrFromInt(evaluator.types.entries[position].value.bits());
        return found.*;
    }

    pub fn consider_types(evaluator: *const Evaluator, near: *Nearest) void {
        for (evaluator.types.all()) |entry| near.consider(entry.key.cast(String).text());
    }

    // Texts.

    /// The one string object with this text, which it makes the first time.
    pub fn intern(evaluator: *Evaluator, text: []const u8) Heap.Error!*String {
        const hash = keys.hash_text(text);
        const found = evaluator.interned.find_text_counted(hash, text);
        keys.deduct_places(evaluator, found.places);
        if (found.position) |position| return evaluator.interned.entries[position].key.cast(String);
        const string = try evaluator.heap.new_string(text);
        string.hash = hash;
        keys.deduct_places(evaluator, try evaluator.interned.append(&evaluator.heap, hash, .from_object(string), .none));
        return string;
    }

    /// As `intern`, for a loop that takes no other steps, such as the parser. It fails as soon as the steps end.
    pub fn intern_hashed(evaluator: *Evaluator, text: []const u8, hash: u32) Error!*String {
        if (try keys.find_text(evaluator, &evaluator.interned, hash, text)) |position| return evaluator.interned.entries[position].key.cast(String);
        return keys.append_string(evaluator, &evaluator.interned, hash, try evaluator.heap.new_string(text));
    }

    /// Finishes the builder, and returns the one object with its text. It fails as `intern_hashed` does.
    pub fn intern_built(evaluator: *Evaluator, builder: *text_builder.TextBuilder) Error!*String {
        const text = builder.written();
        const hash = keys.hash_text(text);
        if (try keys.find_text(evaluator, &evaluator.interned, hash, text)) |position| return evaluator.interned.entries[position].key.cast(String);
        return keys.append_string(evaluator, &evaluator.interned, hash, try builder.finish());
    }

    // Failures.

    /// Sets `failure` to this message and returns the error. A function of the host fails with it.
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
        try representation.write(evaluator, &builder, value);
        return evaluator.fail("{s}{s}{s}", .{ before, builder.written(), after });
    }

    /// The file is not valid Starlark at this offset of its source.
    pub fn fail_syntax(evaluator: *Evaluator, at: u32, comptime format: []const u8, arguments: anytype) Error {
        @branchHint(.cold);
        evaluator.failure = .{ .kind = .syntax, .position = .find(evaluator.file_name(), evaluator.source(), at) };
        evaluator.failure.write_message(format, arguments);
        return error.Failed;
    }

    /// Adds a type error at this offset of the file that is compiled now.
    pub fn add_type_error(evaluator: *Evaluator, at: u32, comptime format: []const u8, arguments: anytype) Heap.Error!void {
        @branchHint(.cold);
        const errors = &evaluator.type_errors;
        if (errors.is_full()) {
            errors.omitted += 1;
            return;
        }
        // `failure` holds the message, cut to its limit, until the heap has a copy.
        evaluator.failure = .{};
        evaluator.failure.write_message(format, arguments);
        const message = try evaluator.heap.new_string(evaluator.failure.message());
        errors.append(.{ .position = .find(evaluator.file_name(), evaluator.source(), at), .message = message.text() });
    }

    /// The failure for the type errors of the files, of which there is at least one.
    pub fn fail_types(evaluator: *Evaluator) Error {
        const errors = evaluator.type_errors.all();
        evaluator.failure = .{ .kind = .type, .position = errors[0].position, .type_errors = errors, .type_errors_omitted = evaluator.type_errors.omitted };
        evaluator.failure.write_message("{s}", .{errors[0].message});
        return error.Failed;
    }

    /// Counts the elements that a built-in function reads, so that `steps_max` bounds it and `cancel` stops it. A function
    /// of the host that takes long can call it too.
    pub inline fn spend(evaluator: *Evaluator, steps: usize) Error!void {
        if (steps > evaluator.steps_left or evaluator.is_cancelled.load(.monotonic)) return evaluator.fail_steps();
        evaluator.steps_left -= steps;
    }

    /// Counts the bytes of a text that an operation reads. A short text is free.
    pub inline fn spend_bytes(evaluator: *Evaluator, len: usize) Error!void {
        if (len >= step_bytes) try evaluator.spend(len / step_bytes);
    }

    /// Whether the run must end before its next step.
    pub inline fn must_stop(evaluator: *const Evaluator) bool {
        return evaluator.steps_left == 0 or evaluator.is_cancelled.load(.monotonic);
    }

    /// Counts one step, and returns false when the run must end before it. It is `spend` for the handlers of the
    /// loops, which fail in a handler of their own.
    pub inline fn take_step(evaluator: *Evaluator) bool {
        if (evaluator.must_stop()) return false;
        evaluator.steps_left -= 1;
        return true;
    }

    /// The failure for a run that the host has cancelled, or that has used all its steps.
    pub fn fail_steps(evaluator: *Evaluator) Error {
        @branchHint(.cold);
        if (evaluator.is_cancelled.load(.monotonic)) {
            evaluator.failure = .{ .kind = .cancelled };
            evaluator.failure.write_message("the run was cancelled", .{});
            return error.Failed;
        }
        evaluator.failure = .{ .kind = .step_limit };
        // Without a limit, only an operation on huge ranges, such as `zip` of nine ranges of 2^61 numbers, needs so many.
        evaluator.failure.write_message("the limit of {d} steps was reached", .{evaluator.options.steps_max orelse std.math.maxInt(u64)});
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
            // The `ip` of the caller is the instruction after its call.
            ip = frame[0].ip - 1;
            registers = frame[0].registers;
        }
        evaluator.unwind(base);
    }

    fn unwind(evaluator: *Evaluator, base: [*]Frame) void {
        while (evaluator.frame != base) _ = function_call.leave(evaluator);
    }

    /// Runs a file. The source must stay valid until `reset` or `deinit`. After an error, `failure` tells what
    /// went wrong. A function of the host cannot call it while a file runs.
    pub fn evaluate(evaluator: *Evaluator, name: []const u8, text: []const u8) error{Failed}!*Module {
        return loading.run(evaluator, name, text) catch |err| evaluator.explain(err);
    }

    /// Runs a file as `evaluate` does, then calls a function of it and returns its result. The fields of the struct
    /// `arguments` are the named arguments. An `alondra.Dict([]const u8, alondra.Value)` gives names that Zig does not know.
    /// With types on, it checks the arguments before any code runs. The function cannot change a list or a dict in them.
    pub fn evaluate_and_call(evaluator: *Evaluator, name: []const u8, text: []const u8, function: []const u8, arguments: anytype) error{Failed}!Value {
        return host_call.run(evaluator, name, text, function, arguments) catch |err| evaluator.explain(err);
    }

    /// Calls any function with values, from the host or from a built-in function.
    pub fn call(evaluator: *Evaluator, function: Value, arguments: []const Value) error{Failed}!Value {
        return function_call.call_value(evaluator, function, .{ .positional = arguments }) catch |err| evaluator.explain(err);
    }

    /// Writes the file in the format of alondra. The result means the same as the file. It runs nothing, and it accepts
    /// annotations in every dialect. When it returns `error.Failed`, such as for a syntax error, it has written
    /// nothing, and `failure` tells why. The name and the text must stay valid while the host reads `failure`. The work
    /// counts for `steps_max`. The heap needs room for the syntax tree and the tokens, which the function frees before
    /// it returns.
    pub fn format_source(evaluator: *Evaluator, name: []const u8, text: []const u8, writer: *std.Io.Writer) error{ Failed, WriteFailed }!void {
        return formatter.format(evaluator, name, text, writer);
    }

    /// Scores the cognitive complexity of each `def` of the file, in the order of the file. It runs nothing, and it
    /// accepts annotations in every dialect. When the file has a syntax error, `failure` tells where the error is. The
    /// name and the text must stay valid while the host reads the result or `failure`. The result is valid until `reset`
    /// or `deinit`. The work counts for `steps_max`.
    pub fn measure_cognitive_complexity(evaluator: *Evaluator, name: []const u8, text: []const u8) error{Failed}![]const cognitive_complexity.FunctionComplexity {
        return cognitive_complexity.measure(evaluator, name, text);
    }

    /// Finds the probable mistakes of the file, in the order of the file: names that are never used, code that never runs,
    /// and expressions whose result is not used. It leaves out what a comment disables, and reports the mistakes in such
    /// comments, except one that disables `complexity` for a function with a low score. It accepts the names, the
    /// annotations and the dialect of every host. For the rest, it works as `measure_cognitive_complexity` does.
    pub fn lint_source(evaluator: *Evaluator, name: []const u8, text: []const u8) error{Failed}![]const diagnostic.Diagnostic {
        return linter.lint(evaluator, name, text);
    }

    /// Returns the calls of Starlark functions that have not returned, the innermost first. A function of the host can
    /// keep them with what it makes, so that the host can show later where a file declared it. The result is valid
    /// until `reset` or `deinit`. Each call takes 16 bytes of the heap and one step. Outside a run, there are no calls.
    pub fn capture_trace(evaluator: *Evaluator) Error!stack_trace.StackTrace {
        return stack_trace.capture(evaluator);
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

    /// The text that `repr` returns. This takes steps, as `repr` does.
    pub fn representation_of(evaluator: *Evaluator, value: Value) Error![]const u8 {
        var builder: text_builder.TextBuilder = .init(&evaluator.heap);
        try representation.write(evaluator, &builder, value);
        return (try builder.finish()).text();
    }

    pub inline fn is_mutable(evaluator: *const Evaluator, pointer: *const anyopaque) bool {
        return evaluator.heap.is_mutable(pointer);
    }
};
