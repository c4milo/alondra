//! What the compiler makes of one function: its instructions and what they need.
const std = @import("std");
const instruction_module = @import("instruction.zig");
const iteration = @import("../value/iteration.zig");
const object = @import("../value/object.zig");
const type_module = @import("../types/type.zig");
const value_module = @import("../value/value.zig");

const Instruction = instruction_module.Instruction;
const Type = type_module.Type;
const Value = value_module.Value;

/// The name of the function that holds the code of a whole file.
pub const file_function_name = "<toplevel>";

/// One file, while it runs and after it.
pub const Module = struct {
    name: []const u8,
    source: []const u8,
    /// The values of the globals. While the file runs, they are the first registers of its code.
    globals: [*]Value,
    /// The name of each global.
    global_names: []const *object.String,
    /// Whether another file can load the global: not one that starts with `_`, and not a loaded one.
    is_exported: []const bool,
    code: *Code,
    /// What the file loads. The values are there before it runs.
    loads: []const Import = &.{},
    /// The type of each global, when the dialect has types.
    global_types: []const Type = &.{},
    /// How deep the modules nest that it loads.
    height: usize = 0,
    state: State = .compiling,
    /// Whether the checker found a type error in the file or in one that it loads. Such a module has no `code`.
    is_refused: bool = false,

    pub const State = enum { compiling, compiled, running, done, failed };

    /// The type of a global for a file that loads it.
    pub fn type_of(module: *const Module, name: []const u8) Type {
        const index = module.find(name) orelse return .any;
        return if (index < module.global_types.len) module.global_types[index] else .any;
    }

    /// The value of a global, or null when the file does not bind the name or has not set it.
    pub fn get(module: *const Module, name: []const u8) ?Value {
        const index = module.find(name) orelse return null;
        const value = module.globals[index];
        return if (value == .unbound) null else value;
    }

    pub fn find(module: *const Module, name: []const u8) ?usize {
        for (module.global_names, 0..) |known, i| {
            if (std.mem.eql(u8, known.text(), name)) return i;
        }
        return null;
    }
};

/// One name that a file loads from another one.
pub const Import = struct {
    module: *Module,
    original: *object.String,
    position: u32,
    /// The global that gets the value.
    index: u32,
};

pub const Code = struct {
    name: *object.String,
    module: *Module,
    instructions: []const Instruction,
    /// The offset in the source of each instruction, for failures.
    positions: []const u32,
    constants: []const Value,
    children: []const *Code,
    /// The parameters that take one argument each: first those that can be positional, then the others.
    parameters_len: u32,
    /// How many of the parameters can be positional.
    positional_len: u32,
    /// How many of the positional ones have no default.
    required_len: u32,
    /// Whether an extra positional argument goes to `*rest`, whose register follows those of the parameters.
    has_rest: bool,
    has_options: bool,
    /// Whether a call with exactly the positional arguments can start at once: the function has no other
    /// parameters.
    is_simple: bool,
    /// Whether a call of the function has not returned. No function may call itself, directly or through others.
    is_active: bool = false,
    /// The registers from this one up to `cleared_end` can be read before the code sets them.
    cleared_start: u32,
    cleared_end: u32,
    registers_len: u32,
    /// The names of the parameters and of the other variables, by register.
    local_names: []const *object.String,
    /// For each parameter, whether it has a default. Those of the function object lie in this order.
    has_default: []const bool,
    captured_names: []const *object.String,
    held_loops: []const HeldLoop,

    /// A loop over a collection. While an instruction from `start` up to `end` runs, the loop refuses
    /// changes of the collection in the register `state`.
    pub const HeldLoop = struct { start: u32, end: u32, state: u16 };

    fn index_of(code: *const Code, instruction: [*]const Instruction) usize {
        return (@intFromPtr(instruction) - @intFromPtr(code.instructions.ptr)) / @sizeOf(Instruction);
    }

    /// Allows changes again of the collections whose loops a failure at this instruction ends.
    pub fn end_loops(code: *const Code, instruction: [*]const Instruction, registers: [*]Value) void {
        const index = code.index_of(instruction);
        for (code.held_loops) |loop| {
            if (index >= loop.start and index < loop.end) iteration.unlock(registers[loop.state]);
        }
    }

    pub fn position_of(code: *const Code, instruction: [*]const Instruction) u32 {
        return code.positions[@min(code.index_of(instruction), code.positions.len - 1)];
    }

    pub fn rest_register(code: *const Code) u32 {
        std.debug.assert(code.has_rest);
        return code.parameters_len;
    }

    pub fn options_register(code: *const Code) u32 {
        std.debug.assert(code.has_options);
        return code.parameters_len + @intFromBool(code.has_rest);
    }
};
