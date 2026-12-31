//! Builds a string at the end of the heap, so its bytes are written once and never copied. Until `finish`, the
//! caller must not make another object. A builder that is not finished leaves nothing in the heap.
const std = @import("std");
const stdx = @import("stdx");
const heap_module = @import("heap.zig");
const limits = @import("../limits.zig");
const object = @import("object.zig");

const Heap = heap_module.Heap;
const utf8 = stdx.unicode.utf8;

pub const TextBuilder = struct {
    heap: *Heap,
    start: usize,
    len: usize = 0,
    /// Whether a handle that is not formattable is an error, as in `%` and `format`.
    refuses_unformattable: bool = false,

    pub const Error = Heap.Error;

    pub fn init(heap: *Heap) TextBuilder {
        return .{ .heap = heap, .start = heap.end };
    }

    inline fn bytes_start(builder: *const TextBuilder) usize {
        return builder.start + @sizeOf(object.String);
    }

    /// The bytes after the text, up to the scratch memory or the longest string.
    inline fn free_bytes(builder: *const TextBuilder) Error![]u8 {
        std.debug.assert(builder.heap.end == builder.start);
        const at = builder.bytes_start() + builder.len;
        const end = @min(builder.heap.scratch_start, builder.bytes_start() + limits.string_bytes_max);
        if (at > end) return error.HeapFull;
        return @as([*]u8, @ptrFromInt(at))[0 .. end - at];
    }

    /// Room for `len` more bytes, which the caller writes.
    pub inline fn reserve(builder: *TextBuilder, len: usize) Error![]u8 {
        const free = try builder.free_bytes();
        if (len > free.len) return error.HeapFull;
        builder.len += len;
        return free[0..len];
    }

    pub inline fn append(builder: *TextBuilder, text: []const u8) Error!void {
        @memcpy(try builder.reserve(text.len), text);
    }

    pub inline fn append_byte(builder: *TextBuilder, byte: u8) Error!void {
        (try builder.reserve(1))[0] = byte;
    }

    /// Writes the code point in UTF-8. Half of a surrogate pair becomes U+FFFD.
    pub fn append_code_point(builder: *TextBuilder, code_point: u21) Error!void {
        const is_surrogate = code_point >= 0xd800 and code_point <= 0xdfff;
        const written_point = if (is_surrogate) std.unicode.replacement_character else code_point;
        _ = utf8.encode(written_point, try builder.reserve(utf8.encoded_len(written_point)));
    }

    pub fn print(builder: *TextBuilder, comptime format: []const u8, arguments: anytype) Error!void {
        const text = std.fmt.bufPrint(try builder.free_bytes(), format, arguments) catch return error.HeapFull;
        builder.len += text.len;
    }

    pub fn written(builder: *const TextBuilder) []u8 {
        return @as([*]u8, @ptrFromInt(builder.bytes_start()))[0..builder.len];
    }

    pub fn finish(builder: *TextBuilder) Error!*object.String {
        std.debug.assert(builder.heap.end == builder.start);
        return builder.heap.create(object.String, builder.len, .{ .len = @intCast(builder.len) });
    }

    /// The same bytes as a bytes value, whose header has the same size.
    pub fn finish_bytes(builder: *TextBuilder) Error!*object.Bytes {
        std.debug.assert(builder.heap.end == builder.start);
        return builder.heap.create(object.Bytes, builder.len, .{ .len = @intCast(builder.len) });
    }
};

test "a text ends as a string, or leaves nothing" {
    var memory: [128]u8 align(Heap.block_alignment) = undefined;
    var heap: Heap = .init(&memory);
    var builder: TextBuilder = .init(&heap);
    try builder.append("ab");
    try builder.print("{d}", .{12});
    try std.testing.expectEqual(@as(usize, 0), heap.used_bytes());
    try std.testing.expectEqualStrings("ab12", (try builder.finish()).text());
    var long: TextBuilder = .init(&heap);
    try std.testing.expectError(error.HeapFull, long.append(&@as([200]u8, @splat('x'))));
}
