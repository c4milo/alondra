//! One part of a test file of starlark-go. Lines of `---` divide a file into chunks, and each chunk is a
//! program of its own. A comment `### "regex"` means that its line must fail with a message that matches.
const std = @import("std");

pub const separator = "\n---\n";
pub const pattern_bytes_max = 1024;

pub const Chunk = struct {
    text: []const u8,
    /// The number of the chunk's first line in its file.
    line: u32,

    /// Whether the chunk has the comment `# option:<name>`.
    pub fn has_option(chunk: *const Chunk, name: []const u8) bool {
        var options = std.mem.splitSequence(u8, chunk.text, "option:");
        _ = options.next();
        while (options.next()) |rest| {
            const end = std.mem.findAny(u8, rest, " \n") orelse rest.len;
            if (std.mem.eql(u8, rest[0..end], name)) return true;
        }
        return false;
    }

    pub fn expected(chunk: *const Chunk) ExpectedIterator {
        return .{ .lines = std.mem.splitScalar(u8, chunk.text, '\n'), .line = chunk.line };
    }
};

pub const Chunks = struct {
    parts: std.mem.SplitIterator(u8, .sequence),
    line: u32 = 1,

    pub fn init(source: []const u8) Chunks {
        return .{ .parts = std.mem.splitSequence(u8, source, separator) };
    }

    pub fn next(chunks: *Chunks) ?Chunk {
        const text = chunks.parts.next() orelse return null;
        const chunk: Chunk = .{ .text = text, .line = chunks.line };
        chunks.line += @intCast(std.mem.countScalar(u8, text, '\n') + 2);
        return chunk;
    }
};

pub const Expected = struct {
    line: u32,
    /// A literal of Go: a string between quotes or between backquotes.
    literal: []const u8,

    /// The regular expression that the literal denotes.
    pub fn pattern(expected: *const Expected, buffer: *[pattern_bytes_max]u8) []const u8 {
        const literal = expected.literal;
        const inner = literal[1 .. literal.len - 1];
        if (literal[0] == '`') return inner;
        var len: usize = 0;
        var i: usize = 0;
        while (i < inner.len) : (i += 1) {
            if (inner[i] == '\\') i += 1;
            buffer[len] = inner[i];
            len += 1;
        }
        return buffer[0..len];
    }
};

pub const ExpectedIterator = struct {
    lines: std.mem.SplitIterator(u8, .scalar),
    line: u32,

    pub fn next(iterator: *ExpectedIterator) ?Expected {
        while (iterator.lines.next()) |text| {
            const line = iterator.line;
            iterator.line += 1;
            const at = std.mem.find(u8, text, "###") orelse continue;
            return .{ .line = line, .literal = std.mem.trim(u8, text[at + 3 ..], " \t") };
        }
        return null;
    }
};
