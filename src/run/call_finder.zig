//! Finds the wrong part of a call that has failed, such as an argument of a built-in function.
//!
//! The compiled code keeps one offset for each instruction, that of the parenthesis for a call. To keep the ranges of all
//! arguments would make each run slower. So this parses the file again up to the call, and follows the path of the failure.
const std = @import("std");
const ast = @import("../syntax/ast.zig");
const attributes = @import("attributes.zig");
const code_module = @import("../compile/code.zig");
const evaluator_module = @import("evaluator.zig");
const message = @import("message.zig");
const object = @import("../value/object.zig");
const parser = @import("../syntax/parser.zig");
const token = @import("../syntax/token.zig");
const tokenizer = @import("../syntax/tokenizer.zig");
const value_module = @import("../value/value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Expression = ast.Expression;
const Code = code_module.Code;
const Module = code_module.Module;
const PathStep = message.PathStep;
const Range = token.Range;
const Value = value_module.Value;
const WrongPart = message.WrongPart;

const Ranges = struct { wrong: Range, call: ?Range };

/// Sets the ranges of the failure when it is about the call at the offset of the code. The search takes steps and memory. When
/// too few are left, the ranges stay as they are. The memory is free again afterwards.
pub fn find_ranges(evaluator: *Evaluator, code: *const Code, offset: u32) void {
    const module = code.module;
    if (module.source[offset] != '(') return;
    switch (evaluator.wrong_part) {
        .outside => return,
        .unknown => if (evaluator.failure.parts().function == null) return,
        else => {},
    }
    const outer = evaluator.compiled;
    evaluator.compiled = .{ .name = module.name, .source = module.source };
    defer evaluator.compiled = outer;
    const heap = &evaluator.heap;
    const scratch_mark = heap.scratch_start;
    defer heap.release_scratch(scratch_mark);
    const end = heap.end;
    const names_len = evaluator.interned.len;
    // The first parse has interned every name, so nothing that stays points to the new objects.
    defer if (evaluator.interned.len == names_len) heap.shrink(end);
    // A parse that fails writes its own failure.
    const failure = evaluator.failure;
    const found = find(evaluator, code, offset) catch null;
    evaluator.failure = failure;
    const ranges = found orelse return;
    evaluator.failure.range = ranges.wrong;
    evaluator.failure.call = ranges.call;
}

fn find(evaluator: *Evaluator, code: *const Code, offset: u32) Error!?Ranges {
    const module = code.module;
    const failure = &evaluator.failure;
    const wrong_part = evaluator.wrong_part;
    const parts = failure.parts();
    const expression = try parser.find_call(evaluator, module.source, offset) orelse return null;
    const call = expression.data.call;
    // The function can be one that the call got as an argument, such as the key of `sorted`. The call does not write the
    // arguments of that one.
    if (parts.function) |function| if (!is_named(call.function, function, module.source)) return null;
    const finder: Finder = .{ .evaluator = evaluator, .code = code, .call = call };
    if (wrong_part == .attribute) return finder.find_attribute(wrong_part.attribute);
    const wrong = try finder.find_wrong(wrong_part, parts.mismatch != null);
    return .{ .wrong = wrong orelse ast.name_range(call.function, module.source), .call = expression.range() };
}

fn is_named(callee: *const Expression, function: []const u8, source: []const u8) bool {
    return std.mem.eql(u8, callee.name() orelse return false, function) or std.mem.eql(u8, callee.range().text(source), function);
}

const Finder = struct {
    evaluator: *Evaluator,
    code: *const Code,
    call: *const ast.Call,

    /// The dot and the name of a method that does not exist. The call itself is not wrong.
    fn find_attribute(finder: Finder, name: []const u8) ?Ranges {
        const callee = finder.call.function;
        // A function of the host can read an attribute that the call does not write.
        if (callee.data != .dot or !std.mem.eql(u8, callee.name().?, name)) return null;
        return .{ .wrong = tokenizer.find_range(finder.code.module.source, callee.position), .call = null };
    }

    /// The range of what the failure says is wrong, or null when it is the whole call.
    fn find_wrong(finder: Finder, part: WrongPart, is_mismatch: bool) Error!?Range {
        const call = finder.call;
        switch (part) {
            .argument => |path| {
                var value = finder.argument_at(path[0]) orelse return null;
                for (path[1..]) |step| value = try finder.follow(value, step) orelse break;
                return value.range();
            },
            .numbered_argument => |numbered| return range_of(numbered_argument(call, numbered.name, numbered.index)),
            .argument_name => |name| {
                if (find_named(call, name)) |named| return named.name_range();
                return range_of(call.options);
            },
            // A message with the two types does not name the argument when the function takes only one.
            .unknown, .outside => return if (is_mismatch and has_one_argument(call)) call.positional[0].range() else null,
            .callee, .attribute => return null,
            .rest => return range_of(call.rest),
            .options => return range_of(call.options),
        }
    }

    /// The argument, or the one after `*` or `**` that has it.
    fn argument_at(finder: Finder, step: PathStep) ?*const Expression {
        const call = finder.call;
        switch (step) {
            .name => |name| return if (find_named(call, name)) |named| named.value else call.options,
            .index => |index| return if (index < call.positional.len) call.positional[index] else call.rest,
            .key => return null,
        }
    }

    /// The part of a value that the step names, or null when the file computes it somewhere else.
    fn follow(finder: Finder, value: *const Expression, step: PathStep) Error!?*const Expression {
        switch (value.data) {
            .list, .tuple => |items| return if (step == .index and step.index < items.len) items[step.index] else null,
            .dict => |entries| return find_in_dict(entries, step),
            .call => |call| {
                if (step != .name or !try finder.makes_struct(call.function)) return null;
                return if (find_named(call, step.name)) |named| named.value else null;
            },
            else => return null,
        }
    }

    /// Whether the function makes a struct whose fields are its named arguments.
    fn makes_struct(finder: Finder, function: *const Expression) Error!bool {
        const value = try finder.find_predeclared(function) orelse return false;
        const builtin = value.as(object.Builtin) orelse return false;
        const signature = builtin.signature orelse return false;
        return signature.is_constructor;
    }

    /// Whether the function that has the call, or one around it, has a variable of this name.
    fn has_variable(finder: Finder, name: []const u8) bool {
        for ([_][]const *object.String{ finder.code.local_names, finder.code.captured_names }) |names| {
            for (names) |known| if (std.mem.eql(u8, known.text(), name)) return true;
        }
        return false;
    }

    /// The value of the host that the expression names, or null for anything else.
    fn find_predeclared(finder: Finder, expression: *const Expression) Error!?Value {
        switch (expression.data) {
            .identifier => |identifier| {
                const text = identifier.symbol.text();
                // The file can give the name to another value.
                if (finder.code.module.find(text) != null or finder.has_variable(text)) return null;
                return finder.evaluator.predeclared(text);
            },
            .dot => |dot| {
                if (dot.object.data != .identifier) return null;
                const module = try finder.find_predeclared(dot.object) orelse return null;
                return if (module.is_kind(.structure)) try attributes.find(finder.evaluator, module, dot.symbol.name) else null;
            },
            else => return null,
        }
    }
};

fn find_named(call: *const ast.Call, name: []const u8) ?*const ast.Call.Named {
    for (call.named) |*named| {
        if (std.mem.eql(u8, named.symbol.text(), name)) return named;
    }
    return null;
}

fn numbered_argument(call: *const ast.Call, name: []const u8, index: usize) ?*const Expression {
    if (find_named(call, name)) |named| return named.value;
    return if (index < call.positional.len) call.positional[index] else call.rest orelse call.options;
}

fn has_one_argument(call: *const ast.Call) bool {
    return call.positional.len == 1 and call.named.len == 0 and call.rest == null and call.options == null;
}

fn range_of(expression: ?*const Expression) ?Range {
    return if (expression) |known| known.range() else null;
}

fn find_in_dict(entries: []const ast.Entry, step: PathStep) ?*const Expression {
    switch (step) {
        .index => |index| return if (index < entries.len) entries[index].value else null,
        .key => |index| return if (index < entries.len) entries[index].key else null,
        .name => |name| for (entries) |entry| {
            if (entry.key.data == .constant and is_text(entry.key.data.constant, name)) return entry.value;
        },
    }
    return null;
}

fn is_text(value: Value, text: []const u8) bool {
    return std.mem.eql(u8, value.text() orelse return false, text);
}
