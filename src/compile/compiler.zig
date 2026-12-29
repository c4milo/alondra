//! Turns the tree of one function into instructions. This file holds the state of that work, and the
//! registers, constants and jumps that its parts share.
//!
//! The variables of the function have the first registers. Above them lie the values of unfinished
//! expressions, as a stack. An expression goes straight to the register where its value is wanted.
const std = @import("std");
const ast = @import("../syntax/ast.zig");
const code_module = @import("code.zig");
const evaluator_module = @import("../run/evaluator.zig");
const instruction_module = @import("instruction.zig");
const keys = @import("../value/keys.zig");
const limits = @import("../limits.zig");
const object = @import("../value/object.zig");
const stack_module = @import("../syntax/stack.zig");
const value_module = @import("../value/value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Instruction = instruction_module.Instruction;
const Operation = instruction_module.Operation;
const Stack = stack_module.Stack;
const Value = value_module.Value;

/// The jumps to a place that the compiler has not reached, as a linked list. Until `land` sets its target, the
/// operand `c` of each jump holds the index of the jump before it.
pub const Jumps = struct {
    last: u24 = none,

    const none = std.math.maxInt(u24);
};

/// The loop around a statement.
pub const Loop = struct {
    outer: ?*Loop,
    breaks: Jumps = .{},
    continues: Jumps = .{},
    /// The register of the collection that the loop locks, or null for a loop over `range`.
    held: ?u16,
};

/// The bits of one word of `Compiler.assigned`, and of a value.
const word_bits = 64;
/// The bits of a hash that choose a place in `Compiler.recent`.
const recent_bits = 8;

pub const Compiler = struct {
    evaluator: *Evaluator,
    module: *code_module.Module,
    function: *const ast.Function,
    instructions: Stack(Instruction) = .{},
    positions: Stack(u32) = .{},
    constants: Stack(Value) = .{},
    children: Stack(*code_module.Code) = .{},
    held_loops: Stack(code_module.Code.HeldLoop) = .{},
    /// The place in `constants` of the last constant with each hash. It saves most repeats.
    recent: [1 << recent_bits]u32 = @splat(0),
    /// The first register above the unfinished expressions.
    top: u32,
    registers_len: u32,
    loop: ?*Loop = null,
    /// The variables that certainly have a value here, one bit for each.
    assigned: []u64,
    /// Whether the run can come here at all.
    is_reachable: bool = true,
    /// The registers that the function must clear before it starts.
    cleared_start: u32 = std.math.maxInt(u32),
    cleared_end: u32 = 0,

    pub fn init(evaluator: *Evaluator, module: *code_module.Module, function: *const ast.Function) Error!Compiler {
        const assigned = try evaluator.heap.allocate_scratch(u64, function.locals_len / word_bits + 1);
        @memset(assigned, 0);
        return .{
            .evaluator = evaluator,
            .module = module,
            .function = function,
            .top = function.locals_len,
            .registers_len = function.locals_len,
            .assigned = assigned,
        };
    }

    pub fn is_file(compiler: *const Compiler) bool {
        return compiler.function.parent == null;
    }

    pub fn fail(compiler: *Compiler, position: u32, comptime format: []const u8, arguments: anytype) Error {
        return compiler.evaluator.fail_syntax(position, format, arguments);
    }

    // Instructions.

    pub fn emit(compiler: *Compiler, position: u32, instruction: Instruction) Error!void {
        std.debug.assert(compiler.instructions.len == compiler.positions.len);
        const heap = &compiler.evaluator.heap;
        if (compiler.instructions.len == limits.instructions_max) return compiler.fail(position, "the function is too long", .{});
        try compiler.instructions.push(heap, instruction);
        try compiler.positions.push(heap, position);
    }

    pub fn here(compiler: *const Compiler) u24 {
        return @intCast(compiler.instructions.len);
    }

    /// Emits a jump to a place that `land` names later. Its other operands are in `instruction`.
    pub fn emit_jump(compiler: *Compiler, position: u32, instruction: Instruction, jumps: *Jumps) Error!void {
        var linked = instruction;
        linked.c = jumps.last;
        jumps.last = compiler.here();
        try compiler.emit(position, linked);
    }

    /// The jumps in the list go to the next instruction.
    pub fn land(compiler: *Compiler, jumps: Jumps) void {
        var at = jumps.last;
        while (at != Jumps.none) {
            std.debug.assert(at < compiler.here());
            const instruction = &compiler.instructions.items[at];
            const earlier = instruction.c;
            std.debug.assert(earlier < at or earlier == Jumps.none);
            instruction.c = instruction_module.jump_operand(at, compiler.here());
            at = earlier;
        }
    }

    pub fn emit_jump_back(compiler: *Compiler, position: u32, instruction: Instruction, target: u24) Error!void {
        std.debug.assert(target <= compiler.here());
        var jump = instruction;
        jump.c = instruction_module.jump_operand(compiler.here(), target);
        try compiler.emit(position, jump);
    }

    // Registers.

    /// `count` consecutive registers, above the unfinished expressions.
    pub fn reserve(compiler: *Compiler, position: u32, count: usize) Error!u16 {
        std.debug.assert(compiler.top <= compiler.registers_len);
        const first = compiler.top;
        if (first + count > limits.registers_max) return compiler.fail(position, "the function needs more than {d} registers", .{limits.registers_max});
        compiler.top += @intCast(count);
        compiler.registers_len = @max(compiler.registers_len, compiler.top);
        return @intCast(first);
    }

    /// Frees the registers above `mark`, an earlier `top`.
    pub fn release(compiler: *Compiler, mark: u32) void {
        std.debug.assert(mark <= compiler.top);
        compiler.top = mark;
    }

    // Constants.

    pub fn constant(compiler: *Compiler, position: u32, value: Value) Error!u24 {
        // An address must not decide which constants repeat, because each run must use as much of the heap as
        // the last one.
        const word = if (value.as(object.String)) |string| string.hash else if (value.is_object()) 0 else value.bits();
        const hash = (word *% keys.hash_multiplier) >> (word_bits - recent_bits);
        const near = compiler.recent[hash];
        if (near < compiler.constants.len and compiler.constants.items[near] == value) return @intCast(near);
        if (compiler.constants.len == limits.constants_max) return compiler.fail(position, "the function has too many constants", .{});
        const index: u24 = @intCast(compiler.constants.len);
        try compiler.constants.push(&compiler.evaluator.heap, value);
        compiler.recent[hash] = index;
        return index;
    }

    pub fn emit_constant(compiler: *Compiler, position: u32, target: u16, value: Value) Error!void {
        try compiler.emit(position, .{ .operation = .load_constant, .a = target, .c = try compiler.constant(position, value) });
    }

    // Which variables have a value.

    pub fn is_assigned(compiler: *const Compiler, register: u32) bool {
        std.debug.assert(register < compiler.function.locals_len);
        return compiler.assigned[register / word_bits] >> @intCast(register % word_bits) & 1 == 1;
    }

    pub fn mark_assigned(compiler: *Compiler, register: u32) void {
        std.debug.assert(register < compiler.function.locals_len);
        compiler.assigned[register / word_bits] |= @as(u64, 1) << @intCast(register % word_bits);
    }

    pub fn mark_unassigned(compiler: *Compiler, register: u32) void {
        std.debug.assert(register < compiler.function.locals_len);
        compiler.assigned[register / word_bits] &= ~(@as(u64, 1) << @intCast(register % word_bits));
    }

    /// The register must hold no value when the function starts.
    pub fn clear_at_start(compiler: *Compiler, register: u32) void {
        std.debug.assert(register < compiler.function.locals_len);
        compiler.cleared_start = @min(compiler.cleared_start, register);
        compiler.cleared_end = @max(compiler.cleared_end, register + 1);
    }

    pub const Flow = struct { assigned: []u64, is_reachable: bool };

    /// What is known here, to come back to it when another path starts at the same place.
    pub fn save_flow(compiler: *Compiler) Error!Flow {
        const copy = try compiler.evaluator.heap.allocate_scratch(u64, compiler.assigned.len);
        @memcpy(copy, compiler.assigned);
        return .{ .assigned = copy, .is_reachable = compiler.is_reachable };
    }

    pub fn restore_flow(compiler: *Compiler, flow: Flow) void {
        @memcpy(compiler.assigned, flow.assigned);
        compiler.is_reachable = flow.is_reachable;
    }

    /// Two paths meet here: this one, and the one that ended with `other`.
    pub fn merge_flow(compiler: *Compiler, other: Flow) void {
        if (!other.is_reachable) return;
        if (!compiler.is_reachable) return compiler.restore_flow(other);
        for (compiler.assigned, other.assigned) |*word, other_word| word.* &= other_word;
    }
};
