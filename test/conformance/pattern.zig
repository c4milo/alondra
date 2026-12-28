//! Whether a message matches a regular expression.
const std = @import("std");
const stdx = @import("stdx");

const instructions_max = 1 << 14;
const cache_words = 1 << 14;
const pattern_bytes_max = 1024;

var instructions: [instructions_max]stdx.regex.Instruction = undefined;

/// Whether a bracket before the end opens a class of characters.
fn opens_class(before: []const u8) bool {
    const at = std.mem.findScalarLast(u8, before, '[') orelse return false;
    return at == 0 or before[at - 1] != '\\';
}

/// Go reads an unmatched bracket or brace as a literal character. stdx refuses it, so this escapes it.
fn escape(pattern: []const u8, buffer: *[pattern_bytes_max]u8) []const u8 {
    var len: usize = 0;
    var i: usize = 0;
    while (i < pattern.len) : (i += 1) {
        const byte = pattern[i];
        const is_alone = byte == '}' or byte == '{' or byte == ']' and !opens_class(pattern[0..i]);
        const is_escaped = i > 0 and pattern[i - 1] == '\\';
        if (is_alone and !is_escaped) {
            buffer[len] = '\\';
            len += 1;
        }
        buffer[len] = byte;
        len += 1;
    }
    return buffer[0..len];
}

pub fn matches(given: []const u8, message: []const u8) bool {
    var buffer: [pattern_bytes_max]u8 = undefined;
    const pattern = escape(given, &buffer);
    const program = stdx.regex.compile(pattern, .{}, &instructions) catch |err| {
        std.debug.print("the pattern {s} is wrong: {s}\n", .{ pattern, @errorName(err) });
        return false;
    };
    const gpa = std.heap.page_allocator;
    const memory = gpa.alloc(u64, stdx.regex.Searcher.memory_len(program.forward_len, program.slot_count(), cache_words)) catch return false;
    defer gpa.free(memory);
    var searcher: stdx.regex.Searcher = undefined;
    searcher.init(&program, &.{ .features = .target() }, memory);
    return searcher.find(message, 0) != null;
}
