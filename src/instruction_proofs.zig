//! The proofs of the operands and the jumps of an instruction (`zig build prove -Dsapo`).
const instruction_module = @import("compile/instruction.zig");
const sapo = @import("sapo");

const Instruction = instruction_module.Instruction;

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

/// The number of instructions in the code of the next proof.
const code_len = 8;

/// A taken jump goes to the target that `jump_operand` encoded, forward or back.
pub fn proof_a_jump_goes_to_its_target() void {
    const from = sapo.any(u24);
    const target = sapo.any(u24);
    sapo.assume(from < code_len and target < code_len);
    var code: [code_len]Instruction = @splat(.{ .operation = .halt });
    code[from] = .{ .operation = .jump, .c = instruction_module.jump_operand(from, target) };
    const ip: [*]const Instruction = code[from..].ptr;
    sapo.assert(instruction_module.after(ip, true) == code[target..].ptr, "a taken jump goes to its target");
    sapo.assert(instruction_module.after(ip, false) == ip + 1, "a jump that is not taken goes to the next instruction");
}
pub const proof_a_jump_goes_to_its_target_options: sapo.Options = .{ .unwind = code_len + 1 };
