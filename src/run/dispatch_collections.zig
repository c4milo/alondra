//! The handlers that make lists, tuples and dicts, and that read and change the parts of a value.
const std = @import("std");
const attributes = @import("attributes.zig");
const dispatch_calls = @import("dispatch_calls.zig");
const dispatch = @import("dispatch.zig");
const evaluator_module = @import("evaluator.zig");
const iteration = @import("../value/iteration.zig");
const keys = @import("../value/keys.zig");
const list_module = @import("../value/list.zig");
const object = @import("../value/object.zig");
const subscript = @import("subscript.zig");
const value_module = @import("../value/value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Instruction = dispatch.Instruction;
const Status = dispatch.Status;
const Value = value_module.Value;

pub const handlers = struct {
    pub fn make_list(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        return dispatch.finish(list_module.create(&evaluator.heap, registers[ip[0].b..][0..ip[0].c]), ip, registers, constants, evaluator);
    }

    pub fn make_tuple(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const tuple = evaluator.heap.new_tuple(registers[ip[0].b..][0..ip[0].c]) catch |err| return dispatch.fail(err, ip, registers, evaluator);
        return dispatch.finish(.from_object(tuple), ip, registers, constants, evaluator);
    }

    pub fn make_dict(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        return dispatch.finish(create_dict(evaluator, ip[0].b), ip, registers, constants, evaluator);
    }

    pub fn insert_new(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        insert_first(evaluator, registers[ip[0].a], registers[ip[0].b], registers[ip[0].c]) catch |err| return dispatch.fail(err, ip, registers, evaluator);
        return dispatch.go(ip + 1, registers, constants, evaluator);
    }

    pub fn insert(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const dict = registers[ip[0].a].cast(object.Dict);
        keys.put(evaluator, &dict.table, registers[ip[0].b], registers[ip[0].c]) catch |err| return dispatch.fail(err, ip, registers, evaluator);
        return dispatch.go(ip + 1, registers, constants, evaluator);
    }

    pub fn append(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const list = registers[ip[0].a].cast(object.List);
        list_module.append(&evaluator.heap, list, registers[ip[0].b]) catch |err| return dispatch.fail(err, ip, registers, evaluator);
        return dispatch.go(ip + 1, registers, constants, evaluator);
    }

    pub fn index(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const at = registers[ip[0].c];
        const element = element_of(registers[ip[0].b], at) orelse return dispatch.leave_to(index_other, ip, registers, constants, evaluator);
        registers[ip[0].a] = element;
        return dispatch.go(ip + 1, registers, constants, evaluator);
    }

    pub fn index_constant(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const at = constants[ip[0].c];
        const element = element_of(registers[ip[0].b], at) orelse return dispatch.leave_to(index_constant_other, ip, registers, constants, evaluator);
        registers[ip[0].a] = element;
        return dispatch.go(ip + 1, registers, constants, evaluator);
    }

    pub fn store_index(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        subscript.store(evaluator, registers[ip[0].a], registers[ip[0].b], registers[ip[0].c]) catch |err| return dispatch.fail(err, ip, registers, evaluator);
        return dispatch.go(ip + 1, registers, constants, evaluator);
    }

    pub fn slice(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const operands = registers + ip[0].b;
        return dispatch.finish(subscript.slice(evaluator, operands[0], operands[1], operands[2], operands[3]), ip, registers, constants, evaluator);
    }

    pub fn attribute(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const name = constants[ip[0].c].cast(object.String);
        evaluator.stack_top = dispatch_calls.free_registers(evaluator, registers);
        return dispatch.finish(attributes.get(evaluator, registers[ip[0].b], name), ip, registers, constants, evaluator);
    }

    pub fn store_attribute(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const name = constants[ip[0].c].cast(object.String).text();
        return dispatch.fail(evaluator.fail("can't assign to .{s} field of {s}", .{ name, registers[ip[0].a].type_name() }), ip, registers, evaluator);
    }

    pub fn unpack(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
        const targets = registers[ip[0].b..][0..ip[0].c];
        if (iteration.slice_of(registers[ip[0].a])) |items| if (items.len == targets.len) {
            for (targets, items) |*target, item| target.* = item;
            return dispatch.go(ip + 1, registers, constants, evaluator);
        };
        unpack_other(evaluator, registers[ip[0].a], targets) catch |err| return dispatch.fail(err, ip, registers, evaluator);
        return dispatch.go(ip + 1, registers, constants, evaluator);
    }
};

/// The element of a list or of a tuple at a small integer from zero on, or null for all other cases.
inline fn element_of(collection: Value, at: Value) ?Value {
    if (!at.is_small() or !collection.is_object()) return null;
    const items = iteration.slice_of(collection) orelse return null;
    // As an unsigned number, a negative index is larger than the length of any list.
    const position: u64 = @bitCast(at.small());
    return if (position < items.len) items[position] else null;
}

fn index_other(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
    return dispatch.finish(subscript.get(evaluator, registers[ip[0].b], registers[ip[0].c]), ip, registers, constants, evaluator);
}

fn index_constant_other(ip: [*]const Instruction, registers: [*]Value, constants: [*]const Value, evaluator: *Evaluator) Status {
    return dispatch.finish(subscript.get(evaluator, registers[ip[0].b], constants[ip[0].c]), ip, registers, constants, evaluator);
}

fn create_dict(evaluator: *Evaluator, capacity: usize) Error!Value {
    const dict = try evaluator.heap.create(object.Dict, 0, .{});
    if (capacity > 0) try dict.table.reserve(&evaluator.heap, capacity);
    return .from_object(dict);
}

fn insert_first(evaluator: *Evaluator, dict_value: Value, key: Value, value: Value) Error!void {
    const dict = dict_value.cast(object.Dict);
    const hash = try keys.hash(evaluator, key);
    if (try keys.find(evaluator, &dict.table, hash, key) != null) return evaluator.fail_value("duplicate key: ", key, "");
    try dict.table.append(&evaluator.heap, hash, key, value);
}

fn unpack_other(evaluator: *Evaluator, value: Value, targets: []Value) Error!void {
    if (!iteration.is_iterable(value)) return evaluator.fail("got {s} in sequence assignment", .{value.type_name()});
    const count = iteration.count(value).?;
    if (count != targets.len) {
        const which: []const u8 = if (count > targets.len) "many" else "few";
        return evaluator.fail("too {s} values to unpack (got {d}, want {d})", .{ which, count, targets.len });
    }
    var position: u64 = 0;
    for (targets) |*target| target.* = (try iteration.next(&evaluator.heap, value, &position)).?;
}
