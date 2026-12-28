//! The proofs of the instructions and of the fast paths for small integers (`zig build prove -Dsapo`).
const instruction_module = @import("compile/instruction.zig");
const sapo = @import("sapo");
const small_integers = @import("run/small_integers.zig");
const value_module = @import("value/value.zig");

const Instruction = instruction_module.Instruction;
const Value = value_module.Value;

fn any_small() i64 {
    return sapo.any(i63);
}

/// Requires the exact result, or null when it needs more than 63 bits.
fn check_result(result: ?Value, exact: i128) void {
    const fits = exact >= Value.small_min and exact <= Value.small_max;
    sapo.assert((result != null) == fits, "the fast path gives each result that fits, and no other");
    if (result) |value| sapo.assert(value.is_small() and value.small() == exact, "the result is exact");
}

pub fn proof_a_sum_is_exact() void {
    const left = any_small();
    const right = any_small();
    check_result(small_integers.add(.from_small(left), .from_small(right)), @as(i128, left) + right);
}

pub fn proof_a_difference_is_exact() void {
    const left = any_small();
    const right = any_small();
    check_result(small_integers.subtract(.from_small(left), .from_small(right)), @as(i128, left) - right);
}

pub fn proof_a_product_is_exact() void {
    const left = any_small();
    const right = any_small();
    check_result(small_integers.multiply(.from_small(left), .from_small(right)), @as(i128, left) * right);
}
pub const proof_a_product_is_exact_options: sapo.Options = .{ .solver = .kissat };

/// The fast paths of `//` and `%` divide by no zero, and each result fits. They leave a negative operand to the
/// slow path.
pub fn proof_a_division_fits() void {
    const left = any_small();
    const right = any_small();
    const quotient = small_integers.floor_divide(.from_small(left), .from_small(right));
    const remainder = small_integers.modulo(.from_small(left), .from_small(right));
    const is_plain = left >= 0 and right > 0;
    sapo.assert((quotient != null) == is_plain and (remainder != null) == is_plain, "both take the same operands");
    if (!is_plain) return;
    sapo.assert(quotient.?.small() >= 0 and quotient.?.small() <= left, "the quotient is not above the left operand");
    sapo.assert(remainder.?.small() >= 0 and remainder.?.small() < right, "the remainder is below the right operand");
}
pub const proof_a_division_fits_options: sapo.Options = .{ .solver = .kissat };

pub fn proof_the_bits_are_exact() void {
    const left = any_small();
    const right = any_small();
    const a: Value = .from_small(left);
    const b: Value = .from_small(right);
    check_result(small_integers.bit_and(a, b), left & right);
    check_result(small_integers.bit_or(a, b), left | right);
    check_result(small_integers.bit_xor(a, b), left ^ right);
}

pub fn proof_words_have_the_order_of_their_integers() void {
    const left = any_small();
    const right = any_small();
    const a: Value = .from_small(left);
    const b: Value = .from_small(right);
    sapo.assert(small_integers.compare(.{ .equality = true }, a, b) == (left == right), "equal");
    sapo.assert(small_integers.compare(.{ .equality = false }, a, b) == (left != right), "not equal");
    sapo.assert(small_integers.compare(.{ .order = .less }, a, b) == (left < right), "less");
    sapo.assert(small_integers.compare(.{ .order = .less_or_equal }, a, b) == (left <= right), "less or equal");
    sapo.assert(small_integers.compare(.{ .order = .greater }, a, b) == (left > right), "greater");
    sapo.assert(small_integers.compare(.{ .order = .greater_or_equal }, a, b) == (left >= right), "greater or equal");
}

/// An instruction keeps each operand, and the sign of a jump, in its 64 bits.
pub fn proof_an_instruction_keeps_its_operands() void {
    const operation = sapo.any(instruction_module.Operation);
    const a = sapo.any(u16);
    const b = sapo.any(u16);
    const offset = sapo.any(i24);
    const word: u64 = @bitCast(Instruction{ .operation = operation, .a = a, .b = b, .c = @bitCast(offset) });
    const read: Instruction = .from_word(word);
    sapo.assert(read.operation == operation and read.a == a and read.b == b, "the operands are the same");
    sapo.assert(read.jump_offset() == offset, "the offset is the same");
}

const code_len = 8;

/// A jump inside the code goes where the compiler meant, forward or back.
pub fn proof_a_jump_goes_to_its_target() void {
    const from = sapo.any(u24);
    const target = sapo.any(u24);
    sapo.assume(from < code_len and target < code_len);
    var code: [code_len]Instruction = @splat(.{ .operation = .halt });
    code[from] = .{ .operation = .jump, .c = instruction_module.jump_operand(from, target) };
    const ip: [*]const Instruction = code[from..].ptr;
    sapo.assert(instruction_module.after(ip, true) == code[target..].ptr, "a taken jump goes to its target");
    sapo.assert(instruction_module.after(ip, false) == ip + 1, "another one goes on");
}
pub const proof_a_jump_goes_to_its_target_options: sapo.Options = .{ .unwind = code_len + 1 };
