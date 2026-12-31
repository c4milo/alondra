//! The compiled patterns of the module `regex`. Each pattern compiles once, and its program stays in the heap.
const std = @import("std");
const stdx = @import("stdx");
const evaluator_module = @import("../run/evaluator.zig");
const keys = @import("../value/keys.zig");
const limits = @import("../limits.zig");
const message = @import("../run/message.zig");
const object = @import("../value/object.zig");
const table_module = @import("../value/table.zig");
const value_module = @import("../value/value.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Value = value_module.Value;
const regex = stdx.regex;

/// The units of work of stdx, in a compile or in a search, that count as one step. On an Apple M5 Pro, one step of most
/// patterns took between 15 and 75 ns. In the slowest case that we measured, `(?i)` with 2,000 characters `ſ`, it took
/// 156 ns.
const step_work = 8;

/// The programs of an evaluator, by the text of their patterns.
pub const Cache = struct {
    table: table_module.Table = .{},

    /// The program of the pattern, which compiles the first time. `function` is the name for a failure.
    pub fn get(cache: *Cache, evaluator: *Evaluator, function: []const u8, text: *object.String) Error!*const Pattern {
        if (text.len > limits.regex_pattern_bytes_max) {
            return evaluator.fail("{f}: {f} has {d} bytes, and the limit is {d}", .{ message.function(function), message.argument_phrase(0, "the pattern"), text.len, limits.regex_pattern_bytes_max });
        }
        const hash = keys.hash_string(text);
        if (try keys.find_text(evaluator, &cache.table, hash, text.text())) |position| {
            return @ptrFromInt(cache.table.entries[position].value.bits());
        }
        const pattern = try compile(evaluator, function, text);
        try keys.append(evaluator, &cache.table, hash, .from_object(text), .from_object(pattern));
        return pattern;
    }
};

pub const Pattern = struct {
    program: regex.Program,
    names: []const GroupName,

    pub const GroupName = struct { group: u32, name: *object.String };

    /// The groups in parentheses. The whole match is group 0, and does not count.
    pub fn group_count(pattern: *const Pattern) u32 {
        return pattern.program.group_count - 1;
    }

    pub fn find_group(pattern: *const Pattern, name: []const u8) ?u32 {
        for (pattern.names) |known| {
            if (std.mem.eql(u8, known.name.text(), name)) return known.group;
        }
        return null;
    }
};

fn compile(evaluator: *Evaluator, function: []const u8, text: *object.String) Error!*const Pattern {
    const heap = &evaluator.heap;
    const mark = heap.scratch_start;
    defer heap.release_scratch(mark);
    // The storage for the largest program can be most of a small heap, so it takes a quarter of the free memory at most.
    const storage_len = @min(limits.regex_instructions_max, (heap.scratch_start - heap.end) / 4 / @sizeOf(regex.Instruction));
    const storage = try heap.allocate_scratch(regex.Instruction, storage_len);
    const names = try heap.allocate_scratch(regex.GroupName, regex.constants.group_names_max);
    var diagnostics: regex.Diagnostics = .{};
    const result = regex.compile(text.text(), .{
        // `Matcher` never reads a text backward, so it needs no program for that.
        .reverse = false,
        .names = names,
        .work_max = evaluator.steps_left *| step_work,
        .diagnostics = &diagnostics,
    }, storage);
    // It fails after `error.WorkTooLarge`, because the work is then more than `work_max`.
    try spend_work(evaluator, diagnostics.work);
    var program = result catch |err| {
        if (err == error.NoSpaceLeft and storage_len < limits.regex_instructions_max) return error.HeapFull;
        const offset = switch (err) {
            // The whole pattern is too large, and no one part is wrong.
            error.NoSpaceLeft, error.GroupNamesTooMany => null,
            else => diagnostics.offset,
        };
        return refuse(evaluator, function, text, reason_of(err), offset);
    };
    if (find_two_digit_escape(text.text())) |offset| {
        return refuse(evaluator, function, text, "a backreference, such as \"\\10\", is not supported (write a character in a form such as \"\\x08\")", offset);
    }
    if (program.group_count - 1 > limits.regex_groups_max) return refuse(evaluator, function, text, reason_of(error.GroupsTooMany), null);

    const instructions = try heap.allocate_array(regex.Instruction, program.instructions.len);
    @memcpy(instructions, program.instructions);
    program.instructions = instructions;
    const kept = try heap.allocate_array(Pattern.GroupName, program.names.len);
    for (kept, program.names) |*name, *known| name.* = .{ .group = known.group, .name = try evaluator.intern(known.name()) };
    program.names = &.{};
    return heap.create(Pattern, 0, .{ .program = program, .names = kept });
}

/// Counts the work that one call of stdx did, and one step for the call. When it is more than the steps that are left,
/// it takes them all, because the work is done.
pub fn spend_work(evaluator: *Evaluator, work: u64) Error!void {
    const steps = 1 + work / step_work;
    if (steps > evaluator.steps_left) evaluator.steps_left = 0;
    try evaluator.spend(steps);
}

/// The offset of the first escape such as `\10` outside brackets, in a pattern that compiled. In Python it stands for
/// group 10, and in RE2 for the character with this octal number. An escape that starts with 0, that has three digits,
/// or that is inside brackets is a backreference in neither.
fn find_two_digit_escape(pattern: []const u8) ?usize {
    var at: usize = 0;
    while (at < pattern.len) {
        switch (pattern[at]) {
            '\\' => {
                const escape = pattern[at + 1 ..];
                const len = std.mem.findNone(u8, escape, "01234567") orelse escape.len;
                if (len == 2 and escape[0] != '0') return at;
                at += 2;
            },
            '[' => at = end_of_brackets(pattern, at),
            else => at += 1,
        }
    }
    return null;
}

/// Where the text after the brackets starts, which open at `start`.
fn end_of_brackets(pattern: []const u8, start: usize) usize {
    const first = if (std.mem.startsWith(u8, pattern[start..], "[^")) start + 2 else start + 1;
    var at = first;
    // A `]` that comes first stands for itself.
    while (at < pattern.len and (pattern[at] != ']' or at == first)) {
        at = switch (pattern[at]) {
            '\\' => at + 2,
            // Only a class such as `[:alpha:]` starts so.
            '[' => (std.mem.findPos(u8, pattern, at, ":]") orelse at) + 2,
            else => at + 1,
        };
    }
    return at + 1;
}

/// `offset` counts the bytes before the part that is wrong. It is null when no one part is wrong.
fn refuse(evaluator: *Evaluator, function: []const u8, text: *object.String, reason: []const u8, offset: ?usize) Error {
    const pattern = try evaluator.representation_of(.from_object(text));
    const at = offset orelse return evaluator.fail("{f}: {s} in the pattern {f}", .{ message.function(function), reason, message.argument(0, pattern) });
    return evaluator.fail("{f}: at byte {d}: {s} in the pattern {f}", .{ message.function(function), at, reason, message.argument(0, pattern) });
}

fn reason_of(err: regex.Error) []const u8 {
    return switch (err) {
        error.InvalidUtf8 => "there are bytes that are not UTF-8",
        error.UnmatchedParenthesis => "a \")\" closes no group",
        error.MissingParenthesis => "a \"(\" has no \")\"",
        error.MissingBracket => "a \"[\" has no \"]\"",
        error.InvalidClass => "a \"[\" inside brackets needs a \"\\\" before it, or a known class after it, such as \"[:alpha:]\",",
        error.InvalidClassRange => "a range inside brackets needs a lower and then a higher character, as in \"a-z\",",
        error.MissingOperand => "a repeat has nothing to repeat",
        error.NestedQuantifier => "a repeat follows another repeat, as in \"a**\" or \"a*+\",",
        error.InvalidQuantifier => "a \"{\" needs a \"\\\" before it, or a valid repeat after it, such as \"{2}\" or \"{2,5}\",",
        error.InvalidEscape => "a \"\\\" starts no valid escape, such as \"\\d\", \"\\.\" or \"\\\\\",",
        error.InvalidScalarValue => "a \"\\x\" names no Unicode character",
        error.InvalidProperty => "a \"\\p\" names no property of Unicode",
        error.InvalidGroup => "a \"(?\" starts no group that is supported",
        error.InvalidGroupName => "a group needs a name of ASCII letters, digits and \"_\", and a \">\" after it,",
        error.DuplicateGroupName => "two groups have the same name",
        error.UnescapedCharacter => "a \"]\" or a \"}\" needs a \"\\\" before it",
        error.RepeatTooLarge => std.fmt.comptimePrint("a part repeats more than {d} times", .{regex.constants.repeat_max}),
        error.DepthTooLarge => std.fmt.comptimePrint("groups nest more than {d} deep", .{regex.constants.depth_max}),
        error.ClassTooLarge => "one pair of brackets has too many ranges",
        error.GroupsTooMany, error.GroupNamesTooMany => std.fmt.comptimePrint("there are more than {d} groups (\"(?:\" in place of \"(\" makes none)", .{limits.regex_groups_max}),
        error.UnsupportedBackreference => "a backreference, such as \"\\1\" or \"(?P=name)\", is not supported",
        error.UnsupportedLookaround => "a lookahead or a lookbehind, such as \"(?=a)\" or \"(?<!a)\", is not supported",
        error.GroupNameTooLong => std.fmt.comptimePrint("the name of a group has more than {d} bytes", .{regex.constants.group_name_len_max}),
        error.NoSpaceLeft => std.fmt.comptimePrint("the repeats and the classes such as \"\\p{{L}}\" are too large (more than {d} instructions)", .{limits.regex_instructions_max}),
        // `spend_work` fails before the first one gets here, and only a pattern for bytes gives the second.
        error.WorkTooLarge, error.UnsupportedUnicode => unreachable,
    };
}

comptime {
    std.debug.assert(regex.constants.group_names_max >= limits.regex_groups_max);
    std.debug.assert(@alignOf(Pattern) <= 8);
}
