//! `regex`: a struct with functions that search a text for a regular expression. The specification has no such name, so a
//! host gives it to its files with `evaluator.define("regex", try alondra.create_regex(&evaluator))`.
//!
//! `search`, `sub` and `split` have the names of functions in Python's module `re`, and the README lists the differences.
//! A match is a struct instead of an object with methods, so that the type checker knows its fields.
const std = @import("std");
const arguments_module = @import("../run/arguments.zig");
const characters = @import("../value/characters.zig");
const conversion = @import("../host/conversion.zig");
const evaluator_module = @import("../run/evaluator.zig");
const heap_module = @import("../value/heap.zig");
const keys = @import("../value/keys.zig");
const list_module = @import("../value/list.zig");
const message = @import("../run/message.zig");
const object = @import("../value/object.zig");
const pattern_module = @import("regex_pattern.zig");
const reflection = @import("../host/reflection.zig");
const search_module = @import("regex_search.zig");
const signatures = @import("signatures.zig");
const structures = @import("structures.zig");
const template_module = @import("regex_template.zig");
const value_module = @import("../value/value.zig");

const Arguments = arguments_module.Arguments;
const Cache = pattern_module.Cache;
const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Heap = heap_module.Heap;
const Matches = search_module.Matches;
const Pattern = pattern_module.Pattern;
const Value = value_module.Value;

/// One match. With `Evaluator.define_type`, a file can write `Match` in its annotations.
pub const Match = struct {
    text: []const u8,
    /// The offsets of the match in the text that was searched. They count bytes, as the index of a string does.
    start: u64,
    end: u64,
    /// The text of each group, with the whole match first. A group that took no part in the match has `None`.
    groups: []const ?[]const u8,
    /// The groups that have a name.
    named: reflection.Dict([]const u8, ?[]const u8),
};

const functions = struct {
    /// The first match, or `None`.
    pub fn search(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 2, 2);
        const pattern = try read_pattern(evaluator, arguments);
        const text = try arguments.string(evaluator, 1);
        const mark = evaluator.heap.scratch_start;
        defer evaluator.heap.release_scratch(mark);
        var matches: Matches = try .init(evaluator, pattern, text, .groups);
        _ = try matches.next() orelse return .none;
        return create_match(&matches);
    }

    /// Every match, in a list.
    pub fn search_all(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 2, 2);
        const pattern = try read_pattern(evaluator, arguments);
        const text = try arguments.string(evaluator, 1);
        const heap = &evaluator.heap;
        const mark = heap.scratch_start;
        defer heap.release_scratch(mark);
        var matches: Matches = try .init(evaluator, pattern, text, .groups);
        const list = try list_module.create_with_capacity(heap, 0);
        while (try matches.next()) |_| try list_module.append(heap, list, try create_match(&matches));
        return .from_object(list);
    }

    /// The text with each match replaced.
    pub fn sub(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 3, 3);
        const pattern = try read_pattern(evaluator, arguments);
        const replacement = try arguments.string(evaluator, 1);
        const text = try arguments.string(evaluator, 2);
        const mark = evaluator.heap.scratch_start;
        defer evaluator.heap.release_scratch(mark);
        const template: template_module.Template = try .parse(evaluator, pattern, replacement);
        var matches: Matches = try .init(evaluator, pattern, text, template.captures);
        return template.replace(&matches);
    }

    /// The parts of the text between the matches.
    pub fn split(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 2, 2);
        const pattern = try read_pattern(evaluator, arguments);
        const text = try arguments.string(evaluator, 1);
        // Python adds the text of each group to the parts, which is easy to do by mistake.
        if (pattern.group_count() > 0) return evaluator.fail("{f}: the pattern has a group: write \"(?:\" in place of \"(\" or \"(?P<name>\"", .{message.function("split")});
        const heap = &evaluator.heap;
        const mark = heap.scratch_start;
        defer heap.release_scratch(mark);
        var matches: Matches = try .init(evaluator, pattern, text, .span);
        const list = try list_module.create_with_capacity(heap, 0);
        var part_start: usize = 0;
        while (try matches.next()) |span| {
            try list_module.append(heap, list, try copy(evaluator, text[part_start..span.start]));
            part_start = span.end;
        }
        try list_module.append(heap, list, try copy(evaluator, text[part_start..]));
        return .from_object(list);
    }
};

const objects = object.Builtin.init_all(functions, signatures.regex);

pub fn create(evaluator: *Evaluator) Heap.Error!Value {
    const cache = try evaluator.heap.create(Cache, 0, .{});
    var fields: [objects.len]Value = undefined;
    var values: [objects.len]Value = undefined;
    for (&fields, &values, objects) |*field, *value, builtin| {
        const made = try evaluator.heap.create(object.Builtin, 0, builtin);
        made.context = cache;
        field.* = .from_object(try evaluator.intern(builtin.name()));
        value.* = .from_object(made);
    }
    return structures.create(&evaluator.heap, &fields, &values);
}

fn read_pattern(evaluator: *Evaluator, arguments: *const Arguments) Error!*const Pattern {
    const text = arguments.positional[0].as(object.String) orelse return arguments.refuse_type(evaluator, 0, "string");
    const cache: *Cache = @ptrCast(@alignCast(arguments.function.context.?));
    return cache.get(evaluator, arguments.name(), text);
}

/// A string with this part of the text.
fn copy(evaluator: *Evaluator, text: []const u8) Error!Value {
    try evaluator.spend_bytes(text.len);
    return characters.string_of(&evaluator.heap, text);
}

/// The struct of the last match of `matches`. Its fields share the strings.
fn create_match(matches: *const Matches) Error!Value {
    const evaluator = matches.evaluator;
    const names = matches.pattern.names;
    const heap = &evaluator.heap;
    const groups = try list_module.create_buffer(heap, matches.pattern.group_count() + 1);
    try evaluator.spend(groups.len);
    for (groups.slice(), 0..) |*group, index| {
        group.* = if (matches.group(@intCast(index))) |span| try copy(evaluator, span.slice(matches.text)) else .none;
    }
    const named = try heap.create(object.Dict, 0, .{});
    try named.table.reserve(heap, names.len);
    for (names) |known| try keys.put(evaluator, &named.table, .from_object(known.name), groups.slice()[known.group]);

    const span = matches.group(0).?;
    return conversion.create_record(Match, evaluator, .{
        .text = groups.slice()[0],
        .start = .from_small(@intCast(span.start)),
        .end = .from_small(@intCast(span.end)),
        .groups = .from_object(groups),
        .named = .from_object(named),
    });
}
