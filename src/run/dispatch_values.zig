//! The handlers that move values between registers, constants, globals and shared variables.
const dispatch = @import("dispatch.zig");
const evaluator_module = @import("evaluator.zig");
const message = @import("message.zig");
const object = @import("../value/object.zig");
const value_module = @import("../value/value.zig");

const Evaluator = evaluator_module.Evaluator;
const Instruction = dispatch.Instruction;
const Status = dispatch.Status;
const Value = value_module.Value;

pub const handlers = struct {
    pub fn move(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        registers[ip[0].a] = registers[ip[0].b];
        return dispatch.go(ip + 1, registers, constants, evaluator);
    }

    pub fn load_constant(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        registers[ip[0].a] = constants[ip[0].c];
        return dispatch.go(ip + 1, registers, constants, evaluator);
    }

    pub fn load_global(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const value = evaluator.globals[ip[0].b];
        if (value == .unbound) return dispatch.leave_to(refuse_global, ip, registers, constants, evaluator);
        registers[ip[0].a] = value;
        return dispatch.go(ip + 1, registers, constants, evaluator);
    }

    pub fn load_cell(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const value = registers[ip[0].b].cast(object.Cell).content;
        if (value == .unbound) return dispatch.leave_to(refuse_cell, ip, registers, constants, evaluator);
        registers[ip[0].a] = value;
        return dispatch.go(ip + 1, registers, constants, evaluator);
    }

    pub fn store_cell(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        registers[ip[0].a].cast(object.Cell).content = registers[ip[0].b];
        return dispatch.go(ip + 1, registers, constants, evaluator);
    }

    pub fn load_captured(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const value = captured_cell(ip, registers).cast(object.Cell).content;
        if (value == .unbound) return dispatch.leave_to(refuse_captured, ip, registers, constants, evaluator);
        registers[ip[0].a] = value;
        return dispatch.go(ip + 1, registers, constants, evaluator);
    }

    pub fn load_captured_cell(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        registers[ip[0].a] = captured_cell(ip, registers);
        return dispatch.go(ip + 1, registers, constants, evaluator);
    }

    pub fn make_cell(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const slot = &registers[ip[0].a];
        const cell = evaluator.heap.create(object.Cell, 0, .{ .content = slot.* }) catch |err| return dispatch.fail(err, ip, registers, evaluator);
        slot.* = .from_object(cell);
        return dispatch.go(ip + 1, registers, constants, evaluator);
    }

    pub fn check_local(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        if (registers[ip[0].a] == .unbound) return dispatch.leave_to(refuse_local, ip, registers, constants, evaluator);
        return dispatch.go(ip + 1, registers, constants, evaluator);
    }

    pub fn clear(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        for (registers[ip[0].a..][0..ip[0].b]) |*register| register.* = .unbound;
        return dispatch.go(ip + 1, registers, constants, evaluator);
    }
};

/// The cell of a variable that the running function shares with a function around it.
inline fn captured_cell(ip: [*]const Instruction, registers: [*]Value) Value {
    return (registers - 1)[0].cast(object.Function).captured()[ip[0].b];
}

fn refuse_global(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
    _ = constants;
    const name = evaluator.frame[0].code.module.global_names[ip[0].b];
    return dispatch.fail(evaluator.fail("global variable {s} referenced before assignment", .{name.text()}), ip, registers, evaluator);
}

fn refuse_local(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
    return refuse_register(ip[0].a, ip, registers, constants, evaluator);
}

fn refuse_cell(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
    return refuse_register(ip[0].b, ip, registers, constants, evaluator);
}

fn refuse_register(register: u16, ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
    _ = constants;
    const code = evaluator.frame[0].code;
    const is_global = code.module.code == code and register < code.module.global_names.len;
    const kind: []const u8 = if (is_global) "global" else "local";
    return dispatch.fail(evaluator.fail("{f} variable {s} referenced before assignment", .{ message.word(kind), code.local_names[register].text() }), ip, registers, evaluator);
}

fn refuse_captured(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
    _ = constants;
    const name = evaluator.frame[0].code.captured_names[ip[0].b];
    return dispatch.fail(evaluator.fail("local variable {s} referenced before assignment", .{name.text()}), ip, registers, evaluator);
}
