//! The parts of the message of a failure, such as its function and the two types of a mismatch.
//!
//! The code that fails marks the arguments of its template: `fail("{f}: got {f}, want int", .{ function(name), got(type) })`.
//! `write` keeps where each marked argument stands in the message. So the message and its parts cannot differ.
const std = @import("std");
const heap_module = @import("../value/heap.zig");

const Heap = heap_module.Heap;
const Writer = std.Io.Writer;

/// The way from a call to a value in one of its arguments. The first step names the argument, or counts it from zero.
pub const PathStep = union(enum) {
    /// A named argument, a field of a struct, or a key of a dict.
    name: []const u8,
    /// An element of a list or a tuple, or the value of an entry of a dict. The first entry has the index 0.
    index: usize,
    /// The key of the entry of a dict at this index.
    key: usize,

    fn write(step: PathStep, writer: *Writer, is_first: bool) Writer.Error!void {
        switch (step) {
            .name => |name| {
                if (!is_first) try writer.writeByte('.');
                try writer.writeAll(name);
            },
            // A message counts the arguments from one.
            .index => |index| if (is_first) try writer.print("{d}", .{index + 1}) else try writer.print("[{d}]", .{index}),
            .key => {},
        }
    }
};

/// The path to a value that a conversion reads. Each level adds a step without memory of the heap.
pub const NestedPath = struct {
    /// The function that has the argument.
    function: []const u8,
    outer: ?*const NestedPath = null,
    step: PathStep,
    depth: usize = 1,

    pub fn then(path: *const NestedPath, step: PathStep) NestedPath {
        return .{ .function = path.function, .outer = path, .step = step, .depth = path.depth + 1 };
    }

    fn write(path: *const NestedPath, writer: *Writer) Writer.Error!void {
        if (path.outer) |outer| try outer.write(writer);
        try path.step.write(writer, path.outer == null);
    }

    fn copy(path: *const NestedPath, heap: *Heap) Heap.Error![]const PathStep {
        const steps = try heap.allocate_array(PathStep, path.depth);
        var next: ?*const NestedPath = path;
        while (next) |level| : (next = level.outer) steps[level.depth - 1] = level.step;
        return steps;
    }
};

/// The types of a value that does not have the right one.
pub const Mismatch = struct {
    /// What has the value, such as a variable, when it is not the parameter of a function.
    subject: ?[]const u8,
    got: []const u8,
    want: []const u8,
};

/// The parts of a message. They are slices of it.
pub const MessageParts = struct {
    /// The message without the function and the parameter before it, and without the suggestion after it. A message that
    /// names them inside a sentence, such as `missing argument for name`, keeps them here too.
    problem: []const u8,
    /// The function whose call is wrong.
    function: ?[]const u8 = null,
    /// The argument with the path inside it, such as `ingress[0].cidr_ip`. An argument without a name has its number,
    /// from one.
    parameter: ?[]const u8 = null,
    mismatch: ?Mismatch = null,
    /// The known name that a wrong one looks like, without a dot or quotes.
    suggestion: ?[]const u8 = null,
    /// Whether `problem` starts with a word of alondra, and not with a name or a value of the file.
    starts_with_word: bool = false,
};

const Tag = enum {
    function,
    parameter,
    /// A parameter that the call gives, but must not. The range of the failure is its name.
    argument_name,
    /// What describes the argument of this index. The message does not name the argument.
    argument,
    subject,
    got,
    want,
    suggestion,
    /// The name of an attribute that a value does not have.
    attribute,
    /// What describes the value that is called.
    callee,
    /// What describes the value after `*`.
    rest,
    /// What describes the value after `**`.
    options,
    /// A word of alondra that the template does not have itself.
    word,

    fn is_kept(tag: Tag) bool {
        return switch (tag) {
            .function, .parameter, .argument_name, .subject, .got, .want, .suggestion => true,
            .argument, .attribute, .callee, .rest, .options, .word => false,
        };
    }
};

fn Part(comptime part_tag: Tag, comptime Value: type) type {
    return struct {
        value: Value,
        /// The index of the argument, when `value` does not give its place in the call.
        index: ?usize = null,

        const tag = part_tag;
        const starts_with_word = part_tag == .word or @hasDecl(Bare(Value), "is_phrase");
    };
}

/// The type without a pointer, for a look at its declarations.
fn Bare(comptime Value: type) type {
    return switch (@typeInfo(Value)) {
        .pointer => struct {},
        else => Value,
    };
}

pub fn function(name: []const u8) Part(.function, []const u8) {
    return .{ .value = name };
}

/// The value is a name, the index of an argument without a name, a slice of `PathStep`, or a `*const NestedPath`.
pub fn parameter(value: anytype) Part(.parameter, @TypeOf(value)) {
    return .{ .value = value };
}

/// A parameter that a call can give with its name or at the index.
pub fn numbered_parameter(name: []const u8, index: usize) Part(.parameter, []const u8) {
    return .{ .value = name, .index = index };
}

pub fn argument_name(name: []const u8) Part(.argument_name, []const u8) {
    return .{ .value = name };
}

/// The value describes the argument, or is `index`, which the message counts from one.
pub fn argument(index: usize, value: anytype) Part(.argument, @TypeOf(value)) {
    return .{ .value = value, .index = index };
}

/// The same part of the message, which is about the argument at the index.
pub fn of_argument(index: usize, part: anytype) @TypeOf(part) {
    var marked = part;
    marked.index = index;
    return marked;
}

/// As `argument`, for words of alondra, such as `substring`.
pub fn argument_phrase(index: usize, text: []const u8) Part(.argument, Phrase) {
    return .{ .value = .{ .text = text }, .index = index };
}

pub fn subject(value: anytype) Part(.subject, @TypeOf(value)) {
    return .{ .value = value };
}

/// As `subject`, for words of alondra, such as `list` and ` index`.
pub fn phrase(text: []const u8, end: []const u8) Part(.subject, Phrase) {
    return .{ .value = .{ .text = text, .end = end } };
}

const Phrase = struct {
    text: []const u8,
    end: []const u8 = "",

    pub const is_phrase = {};

    pub fn format(words: Phrase, writer: *Writer) Writer.Error!void {
        try writer.print("{s}{s}", .{ words.text, words.end });
    }
};

pub fn got(value: anytype) Part(.got, @TypeOf(value)) {
    return .{ .value = value };
}

pub fn want(value: anytype) Part(.want, @TypeOf(value)) {
    return .{ .value = value };
}

pub fn suggestion(name: []const u8) Part(.suggestion, []const u8) {
    return .{ .value = name };
}

pub fn attribute(name: []const u8) Part(.attribute, []const u8) {
    return .{ .value = name };
}

pub fn callee(type_name: []const u8) Part(.callee, []const u8) {
    return .{ .value = type_name };
}

pub fn rest(type_name: []const u8) Part(.rest, []const u8) {
    return .{ .value = type_name };
}

pub fn options(type_name: []const u8) Part(.options, []const u8) {
    return .{ .value = type_name };
}

pub fn word(text: []const u8) Part(.word, []const u8) {
    return .{ .value = text };
}

const Span = struct { start: u16 = 0, end: u16 = 0 };

const suggestion_start = " (did you mean ";
const parameter_start = "for parameter ";

/// Where the parts stand in a message.
pub const Spans = struct {
    spans: std.EnumArray(Tag, Span) = .initFill(.{}),
    starts_with_word: bool = false,

    fn find(spans: *const Spans, message: []const u8, tag: Tag) ?[]const u8 {
        const span = spans.spans.get(tag);
        return if (span.end > span.start) message[span.start..span.end] else null;
    }

    pub fn parts(spans: *const Spans, message: []const u8) MessageParts {
        const mismatch: ?Mismatch = if (spans.find(message, .got)) |found|
            if (spans.find(message, .want)) |wanted| .{ .subject = spans.find(message, .subject), .got = found, .want = wanted } else null
        else
            null;
        return .{
            .problem = message[spans.problem_start(message)..spans.problem_end(message)],
            .function = spans.find(message, .function),
            .parameter = spans.find(message, .parameter) orelse spans.find(message, .argument_name),
            .mismatch = mismatch,
            .suggestion = spans.find(message, .suggestion),
            .starts_with_word = spans.starts_with_word,
        };
    }

    fn problem_start(spans: *const Spans, message: []const u8) usize {
        const after_function = skip_prefix(message, 0, spans.spans.get(.function));
        if (!std.mem.startsWith(u8, message[after_function..], parameter_start)) return after_function;
        const path_start = after_function + parameter_start.len;
        const end = skip_prefix(message, path_start, spans.spans.get(.parameter));
        return if (end == path_start) after_function else end;
    }

    /// The offset after the span and its colon, when the span starts at `start`.
    fn skip_prefix(message: []const u8, start: usize, span: Span) usize {
        if (span.start != start or span.end == span.start) return start;
        return if (std.mem.startsWith(u8, message[span.end..], ": ")) span.end + ": ".len else start;
    }

    fn problem_end(spans: *const Spans, message: []const u8) usize {
        const span = spans.spans.get(.suggestion);
        if (span.end == span.start) return message.len;
        return std.mem.findLast(u8, message[0..span.start], suggestion_start).?;
    }
};

/// The part of a call that a failure is about.
pub const WrongPart = union(enum) {
    /// The failure is about no call, or it names no part of it.
    unknown,
    /// The failure is about a call that Zig code made, such as that of the key of `sorted`. No file writes its arguments.
    outside,
    /// A value in an argument.
    argument: []const PathStep,
    /// An argument that a call can give with its name or at its index.
    numbered_argument: struct { name: []const u8, index: usize },
    argument_name: []const u8,
    /// The name of a method.
    attribute: []const u8,
    callee,
    /// The value after `*`.
    rest,
    /// The value after `**`.
    options,
};

/// Writes a message to a writer with a fixed buffer, and returns where its parts are. A message that does not fit is cut,
/// and a part that the cut removes is not kept.
pub fn write(writer: *Writer, comptime template: []const u8, arguments: anytype) Spans {
    const Arguments = @TypeOf(arguments);
    var spans: Spans = .{ .starts_with_word = comptime starts_with_word(template, Arguments) };
    if (comptime !has_parts(Arguments)) {
        writer.print(template, arguments) catch {};
        return spans;
    }
    var recorded: RecordedArguments(Arguments) = undefined;
    inline for (arguments, 0..) |given, i| {
        recorded[i] = if (comptime is_part(@TypeOf(given))) .{ .part = given, .spans = &spans } else given;
    }
    writer.print(template, recorded) catch {};
    return spans;
}

/// The part of the call that the message is about. The path lies in the heap, because the caller can keep its own on the stack.
pub fn find_wrong(heap: *Heap, arguments: anytype) Heap.Error!WrongPart {
    inline for (arguments) |given| {
        if (comptime !is_part(@TypeOf(given))) continue;
        const tag = @TypeOf(given).tag;
        if (given.index) |index| {
            if (comptime tag == .parameter and @TypeOf(given.value) == []const u8) return .{ .numbered_argument = .{ .name = try dupe(heap, u8, given.value), .index = index } };
            return .{ .argument = try dupe(heap, PathStep, &.{.{ .index = index }}) };
        }
        switch (tag) {
            .parameter => return .{ .argument = try copy_path(heap, given.value) },
            .argument_name => return .{ .argument_name = try dupe(heap, u8, given.value) },
            .attribute => return .{ .attribute = try dupe(heap, u8, given.value) },
            inline .callee, .rest, .options => |whole| return @unionInit(WrongPart, @tagName(whole), {}),
            else => {},
        }
    }
    return .unknown;
}

fn copy_path(heap: *Heap, path: anytype) Heap.Error![]const PathStep {
    if (@TypeOf(path) == usize) return dupe(heap, PathStep, &.{.{ .index = path }});
    if (@TypeOf(path) == *const NestedPath) return path.copy(heap);
    if (@TypeOf(path) != []const PathStep) return dupe(heap, PathStep, &.{.{ .name = path }});
    const steps = try dupe(heap, PathStep, path);
    for (steps) |*step| {
        if (step.* == .name) step.name = try dupe(heap, u8, step.name);
    }
    return steps;
}

fn dupe(heap: *Heap, comptime Item: type, items: []const Item) Heap.Error![]Item {
    const copy = try heap.allocate_array(Item, items.len);
    @memcpy(copy, items);
    return copy;
}

fn is_part(comptime Argument: type) bool {
    return @typeInfo(Argument) == .@"struct" and @hasDecl(Argument, "tag") and @TypeOf(Argument.tag) == Tag;
}

fn has_parts(comptime Arguments: type) bool {
    for (@typeInfo(Arguments).@"struct".fields) |field| if (is_part(field.type)) return true;
    return false;
}

fn RecordedArguments(comptime Arguments: type) type {
    const fields = @typeInfo(Arguments).@"struct".fields;
    var types: [fields.len]type = undefined;
    for (fields, &types) |field, *Recorded| {
        Recorded.* = if (is_part(field.type)) RecordedPart(field.type) else if (field.type == comptime_int) i128 else field.type;
    }
    return @Tuple(&types);
}

fn RecordedPart(comptime Marked: type) type {
    return struct {
        part: Marked,
        spans: *Spans,

        pub fn format(recorded: @This(), writer: *Writer) Writer.Error!void {
            const start = writer.end;
            try write_value(writer, recorded.part.value);
            if (comptime Marked.tag.is_kept()) recorded.spans.spans.set(Marked.tag, .{ .start = @intCast(start), .end = @intCast(writer.end) });
            if (comptime Marked.tag == .parameter) if (ends_with_key(recorded.part.value)) try writer.writeAll(": a key");
        }
    };
}

fn write_value(writer: *Writer, value: anytype) Writer.Error!void {
    const Value = @TypeOf(value);
    if (Value == []const PathStep) {
        for (value, 0..) |step, i| try step.write(writer, i == 0);
    } else if (Value == *const NestedPath) {
        try value.write(writer);
    } else if (Value == usize) {
        // Only `parameter` marks a number: the index of an argument.
        try writer.print("{d}", .{value + 1});
    } else if (@typeInfo(Value) == .pointer) {
        try writer.writeAll(value);
    } else try value.format(writer);
}

fn ends_with_key(path: anytype) bool {
    if (@TypeOf(path) == *const NestedPath) return path.step == .key;
    if (@TypeOf(path) == []const PathStep) return path.len > 0 and path[path.len - 1] == .key;
    return false;
}

/// Whether the text of the template after the function and the parameter starts with a word.
fn starts_with_word(comptime template: []const u8, comptime Arguments: type) bool {
    var text = template;
    var next: usize = 0;
    const fields = @typeInfo(Arguments).@"struct".fields;
    for ([_]Tag{ .function, .parameter }, [_][]const u8{ "{f}: ", parameter_start ++ "{f}: " }) |tag, prefix| {
        if (next == fields.len or !is_part(fields[next].type) or fields[next].type.tag != tag) continue;
        text = std.mem.cutPrefix(u8, text, prefix) orelse break;
        next += 1;
    }
    if (std.mem.startsWith(u8, text, "{f}")) return is_part(fields[next].type) and fields[next].type.starts_with_word;
    return is_word_first(text);
}

pub fn is_word_first(template: []const u8) bool {
    return template.len > 0 and std.ascii.isAlphabetic(template[0]);
}
