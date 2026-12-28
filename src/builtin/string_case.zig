//! The methods of a string that ask for the kind of its characters, or that change their case.
const characters = @import("../value/characters.zig");
const arguments_module = @import("../run/arguments.zig");
const evaluator_module = @import("../run/evaluator.zig");
const interpolation = @import("interpolation.zig");
const letters = @import("../value/letters.zig");
const object = @import("../value/object.zig");
const text_builder = @import("../value/text_builder.zig");
const value_module = @import("../value/value.zig");

const Arguments = arguments_module.Arguments;
const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Value = value_module.Value;

/// Goes through the code points of the receiver.
const Iterator = struct {
    text: []const u8,
    at: usize = 0,

    fn init(evaluator: *Evaluator, arguments: *const Arguments) Error!Iterator {
        try arguments.expect(evaluator, 0, 0);
        return .{ .text = arguments.receiver.cast(object.String).text() };
    }

    fn next(iterator: *Iterator) ?u21 {
        if (iterator.at >= iterator.text.len) return null;
        const found = characters.first_code_point(iterator.text[iterator.at..]);
        iterator.at += found.len;
        return found.value;
    }
};

fn is_all(evaluator: *Evaluator, arguments: *const Arguments, comptime accepts: fn (u21) bool) Error!Value {
    var iterator: Iterator = try .init(evaluator, arguments);
    while (iterator.next()) |code_point| {
        if (!accepts(code_point)) return .false;
    }
    return .from_bool(iterator.text.len > 0);
}

/// Whether some character has a case, and each one that has is as `change` leaves it.
fn is_in_case(evaluator: *Evaluator, arguments: *const Arguments, comptime change: fn (u21) u21) Error!Value {
    var iterator: Iterator = try .init(evaluator, arguments);
    var is_any_cased = false;
    while (iterator.next()) |code_point| {
        if (change(code_point) != code_point) return .false;
        if (letters.is_cased(code_point)) is_any_cased = true;
    }
    return .from_bool(is_any_cased);
}

fn is_letter_or_digit(code_point: u21) bool {
    return letters.is_letter(code_point) or letters.is_digit(code_point);
}

pub fn isalnum(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    return is_all(evaluator, arguments, is_letter_or_digit);
}

pub fn isalpha(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    return is_all(evaluator, arguments, letters.is_letter);
}

pub fn isdigit(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    return is_all(evaluator, arguments, letters.is_digit);
}

pub fn isspace(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    return is_all(evaluator, arguments, letters.is_space);
}

pub fn islower(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    return is_in_case(evaluator, arguments, letters.to_lower);
}

pub fn isupper(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    return is_in_case(evaluator, arguments, letters.to_upper);
}

/// Whether each word starts with a capital, and has no other one.
pub fn istitle(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    var iterator: Iterator = try .init(evaluator, arguments);
    var is_any_cased = false;
    var is_in_word = false;
    while (iterator.next()) |code_point| {
        const is_start = letters.is_title(code_point);
        if (!is_start and !letters.is_lower(code_point)) {
            if (letters.is_upper(code_point)) return .false;
            is_in_word = false;
            continue;
        }
        if (is_start == is_in_word) return .false;
        is_in_word = true;
        is_any_cased = true;
    }
    return .from_bool(is_any_cased);
}

/// What `change` gives for each ASCII character, which is ASCII too.
fn AsciiTable(comptime change: fn (u21) u21) type {
    return struct {
        const bytes: [128]u8 = blk: {
            @setEvalBranchQuota(100_000);
            var table: [128]u8 = undefined;
            for (&table, 0..) |*slot, code_point| slot.* = @intCast(change(code_point));
            break :blk table;
        };
    };
}

fn changed(evaluator: *Evaluator, arguments: *const Arguments, comptime change: fn (u21) u21) Error!Value {
    var iterator: Iterator = try .init(evaluator, arguments);
    var builder: text_builder.TextBuilder = .init(&evaluator.heap);
    const text = iterator.text;
    if (characters.is_ascii(text)) {
        for (try builder.reserve(text.len), text) |*byte, original| byte.* = AsciiTable(change).bytes[original];
        return .from_object(try builder.finish());
    }
    while (iterator.next()) |code_point| try interpolation.append_code_point(&builder, change(code_point));
    return .from_object(try builder.finish());
}

pub fn lower(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    return changed(evaluator, arguments, letters.to_lower);
}

pub fn upper(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    return changed(evaluator, arguments, letters.to_upper);
}

pub fn capitalize(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    var iterator: Iterator = try .init(evaluator, arguments);
    var builder: text_builder.TextBuilder = .init(&evaluator.heap);
    while (iterator.next()) |code_point| {
        const is_first = builder.len == 0;
        try interpolation.append_code_point(&builder, if (is_first) letters.to_title(code_point) else letters.to_lower(code_point));
    }
    return .from_object(try builder.finish());
}

pub fn title(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
    var iterator: Iterator = try .init(evaluator, arguments);
    var builder: text_builder.TextBuilder = .init(&evaluator.heap);
    var is_in_word = false;
    while (iterator.next()) |code_point| {
        try interpolation.append_code_point(&builder, if (is_in_word) letters.to_lower(code_point) else letters.to_title(code_point));
        is_in_word = letters.is_cased(code_point);
    }
    return .from_object(try builder.finish());
}
