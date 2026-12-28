//! The instructions of the interpreter. Each one is 64 bits: an operation and three operands.
//!
//! Most operands are registers of the running function. `run/dispatch.zig` maps each operation to its
//! handler. An operation that ends in `_constant` takes its last operand from the constants of the function.
const std = @import("std");

pub const Operation = enum(u8) {
    /// Ends the run. The compiler never gives it: a call from Zig returns to it.
    halt,

    // Values. `a` is the register of the result.
    /// a = b
    move,
    /// a = constant c
    load_constant,
    /// a = global b, which is unbound until the file sets it
    load_global,
    /// a = the content of the cell in b
    load_cell,
    /// the content of the cell in a = b
    store_cell,
    /// a = the content of captured cell b
    load_captured,
    /// a = captured cell b itself, for a function made here
    load_captured_cell,
    /// a = a new cell with the value of a
    make_cell,
    /// Fails when variable a has no value.
    check_local,
    /// The registers from a on, b of them, lose their values.
    clear,

    // Operators. a = b ∘ c
    add,
    subtract,
    multiply,
    divide,
    floor_divide,
    modulo,
    bit_and,
    bit_or,
    bit_xor,
    shift_left,
    shift_right,
    add_constant,
    subtract_constant,
    multiply_constant,
    floor_divide_constant,
    modulo_constant,
    /// `b ∘= c` changes a list, a dict or a set in place. For other values it is the plain operator.
    add_in_place,
    bit_and_in_place,
    bit_or_in_place,
    bit_xor_in_place,
    subtract_in_place,
    negate,
    plus,
    invert,
    not,
    equal,
    not_equal,
    less,
    less_or_equal,
    greater,
    greater_or_equal,
    in,
    not_in,

    // Jumps. The offset counts from the next instruction.
    /// Goes to c.
    jump,
    /// Goes to c when a is true.
    jump_if,
    jump_unless,
    /// Goes to c unless a ∘ b.
    jump_unless_equal,
    jump_unless_not_equal,
    jump_unless_less,
    jump_unless_less_or_equal,
    jump_unless_greater,
    jump_unless_greater_or_equal,
    jump_unless_equal_constant,
    jump_unless_not_equal_constant,
    jump_unless_less_constant,
    jump_unless_less_or_equal_constant,
    jump_unless_greater_constant,
    jump_unless_greater_or_equal_constant,

    // Loops. A loop has `loop_registers` registers from a on.
    /// Starts to iterate over b, and goes to c, its `loop_next`.
    loop_begin,
    /// b = the next element, and goes to c. After the last element, the next instruction runs.
    loop_next,
    /// Lets the collection change again.
    loop_end,
    /// Starts to count over the arguments of `range`, which lie in the registers from a on, and goes to c.
    range_begin,
    range_next,

    // Collections.
    /// a = the list, or the tuple, of the c registers from b on
    make_list,
    make_tuple,
    /// a = an empty dict with room for b entries
    make_dict,
    /// a[b] = c in a dict literal, where a key can occur once
    insert_new,
    /// a[b] = c in a dict comprehension
    insert,
    /// Adds b to the list a of a comprehension.
    append,
    /// a = b[c]
    index,
    index_constant,
    /// a[b] = c
    store_index,
    /// a = the slice of b with the bounds in the three registers from b + 1 on
    slice,
    /// a = b.name, with the name in constant c
    attribute,
    /// a.name = b, with the name in constant c
    store_attribute,
    /// The c registers from b on = the elements of a
    unpack,

    // Calls. The function is in b, and its arguments follow it. a = the result
    /// c positional arguments
    call,
    /// c positional arguments. The next word is a `CallShape`.
    call_shape,
    /// As `call`, but b holds a receiver, and the next word names its method.
    call_method,
    /// As `call_method`, with a `CallShape` in the word after the name.
    call_method_shape,
    /// a = len(b)
    length,
    /// a = a function made of nested code c. Its defaults, and then its cells, lie from b on.
    make_function,
    @"return",
    return_none,
};

/// The state of a loop: for a collection its value and a position, and for `range` the next number, the count
/// of numbers left and the step.
pub const loop_registers = 3;

pub const Instruction = packed struct(u64) {
    operation: Operation,
    a: u16 = 0,
    b: u16 = 0,
    c: u24 = 0,

    pub inline fn jump_offset(instruction: Instruction) i24 {
        return @bitCast(instruction.c);
    }

    pub inline fn from_word(word: anytype) Instruction {
        comptime std.debug.assert(@bitSizeOf(@TypeOf(word)) == 64);
        return @bitCast(word);
    }
};

/// The operand `c` of a jump: the distance from the instruction after the jump to its target.
pub fn jump_operand(from: u24, to: u24) u24 {
    return @bitCast(@as(i24, @intCast(@as(i32, to) - @as(i32, from) - 1)));
}

/// The instruction after the jump, or its target.
pub inline fn after(ip: [*]const Instruction, is_taken: bool) [*]const Instruction {
    const offset: isize = if (is_taken) ip[0].jump_offset() else 0;
    return if (offset >= 0) ip + 1 + @as(usize, @intCast(offset)) else ip + 1 - @as(usize, @intCast(-offset));
}

/// The last word of a call with more than positional arguments. After the positional ones lie the values of
/// the named ones, and then `*rest` and `**options`.
pub const CallShape = packed struct(u64) {
    /// The constant that holds the names of the named arguments, as a tuple.
    names: u32,
    named_len: u16,
    has_rest: bool,
    has_options: bool,
    padding: u14 = 0,
};

/// The second word of a `call_method` or a `call_method_shape`.
pub const MethodName = packed struct(u64) {
    /// The constant that holds the name.
    name: u32,
    /// The number of the name among those of all built-in methods, or `unknown_method`.
    method: u8,
    padding: u24 = 0,
};

/// The number for a name that no built-in type has as a method.
pub const unknown_method: u8 = 255;

comptime {
    std.debug.assert(@bitSizeOf(Instruction) == 64);
}
