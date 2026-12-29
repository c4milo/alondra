//! The memory of one evaluator: one block, which `Evaluator.init` allocates.
//!
//! Objects fill it from the low end, and stay until `reset`. Temporary data, called scratch, fills it from the
//! high end: the syntax tree until the compilation ends, and the working memory of a sort or of a division.
//! So an allocation is one compare and one add, there is no garbage collection, and two runs of one file use the
//! same amount of memory.
//!
//! A module's values freeze when it ends. All of them lie below the end of the heap at that moment, so to
//! freeze them is to move one address, `mutable_start`. One compare tells whether an object is frozen.
const std = @import("std");
const object = @import("object.zig");
const value_module = @import("value.zig");
const limits = @import("../limits.zig");

const Value = value_module.Value;

pub const Heap = struct {
    memory: []align(block_alignment) u8,
    /// The address after the last object.
    end: usize,
    /// The lowest address of the scratch memory. The free memory ends here.
    scratch_start: usize,
    /// Each object below this address is frozen.
    mutable_start: usize,

    pub const block_alignment = 16;
    pub const Error = error{HeapFull};

    pub fn init(memory: []align(block_alignment) u8) Heap {
        const start = @intFromPtr(memory.ptr);
        return .{ .memory = memory, .end = start, .scratch_start = start + memory.len, .mutable_start = start };
    }

    /// Ends every object at once.
    pub fn reset(heap: *Heap) void {
        heap.* = .init(heap.memory);
    }

    pub fn used_bytes(heap: *const Heap) usize {
        return heap.end - @intFromPtr(heap.memory.ptr);
    }

    /// Room for `len` bytes, aligned to 8 bytes.
    pub inline fn allocate(heap: *Heap, len: usize) Error![*]align(8) u8 {
        const rounded = std.mem.alignForward(usize, len, 8);
        if (rounded > heap.scratch_start - heap.end) return error.HeapFull;
        const start = heap.end;
        heap.end = start + rounded;
        return @ptrFromInt(start);
    }

    pub inline fn allocate_array(heap: *Heap, comptime Item: type, len: usize) Error![]Item {
        comptime std.debug.assert(@alignOf(Item) <= 8);
        const first = try heap.allocate(len * @sizeOf(Item));
        return @as([*]Item, @ptrCast(first))[0..len];
    }

    /// One object with `trailing` bytes after it.
    pub inline fn create(heap: *Heap, comptime Object: type, trailing: usize, fields: Object) Error!*Object {
        const pointer: *Object = @ptrCast(try heap.allocate(@sizeOf(Object) + trailing));
        pointer.* = fields;
        return pointer;
    }

    /// Makes the block that ends at `block_end` longer in place. Returns false when it is not the last block, or
    /// when there is no room.
    pub fn extend(heap: *Heap, block_end: usize, more: usize) bool {
        std.debug.assert(more % 8 == 0);
        if (block_end != heap.end or more > heap.scratch_start - heap.end) return false;
        heap.end += more;
        return true;
    }

    /// Gives back what follows `block_end`, which must lie in the last block.
    pub fn shrink(heap: *Heap, block_end: usize) void {
        std.debug.assert(block_end <= heap.end and block_end >= heap.mutable_start);
        heap.end = std.mem.alignForward(usize, block_end, 8);
    }

    /// Room at the high end, until `release_scratch`.
    pub fn allocate_scratch(heap: *Heap, comptime Item: type, len: usize) Error![]Item {
        const bytes = len * @sizeOf(Item) + @alignOf(Item);
        if (bytes > heap.scratch_start - heap.end) return error.HeapFull;
        heap.scratch_start = std.mem.alignBackward(usize, heap.scratch_start - len * @sizeOf(Item), @alignOf(Item));
        std.debug.assert(heap.scratch_start >= heap.end);
        return @as([*]Item, @ptrFromInt(heap.scratch_start))[0..len];
    }

    pub fn create_scratch(heap: *Heap, comptime Item: type, fields: Item) Error!*Item {
        const items = try heap.allocate_scratch(Item, 1);
        items[0] = fields;
        return &items[0];
    }

    /// Ends all that `allocate_scratch` gave since `mark`, an earlier `scratch_start`.
    pub fn release_scratch(heap: *Heap, mark: usize) void {
        std.debug.assert(mark >= heap.scratch_start and mark <= @intFromPtr(heap.memory.ptr) + heap.memory.len);
        heap.scratch_start = mark;
    }

    /// Freezes every object that the heap holds now.
    pub fn freeze(heap: *Heap) void {
        std.debug.assert(heap.mutable_start <= heap.end);
        heap.mutable_start = heap.end;
    }

    /// Whether the object was made after the last freeze. An object outside the heap, such as a constant of the
    /// program, is never mutable.
    pub inline fn is_mutable(heap: *const Heap, pointer: *const anyopaque) bool {
        const address = @intFromPtr(pointer);
        return address -% heap.mutable_start < heap.end - heap.mutable_start;
    }

    pub fn new_string(heap: *Heap, text: []const u8) Error!*object.String {
        const string = try heap.new_string_buffer(text.len);
        @memcpy(@constCast(string.text()), text);
        return string;
    }

    /// A string whose bytes the caller writes before any other code sees it.
    pub fn new_string_buffer(heap: *Heap, len: usize) Error!*object.String {
        if (len > limits.string_bytes_max) return error.HeapFull;
        return heap.create(object.String, len, .{ .len = @intCast(len) });
    }

    pub fn new_bytes(heap: *Heap, text: []const u8) Error!*object.Bytes {
        const bytes = try heap.new_bytes_buffer(text.len);
        @memcpy(@constCast(bytes.text()), text);
        return bytes;
    }

    /// As `new_string_buffer`, for a bytes value.
    pub fn new_bytes_buffer(heap: *Heap, len: usize) Error!*object.Bytes {
        if (len > limits.string_bytes_max) return error.HeapFull;
        return heap.create(object.Bytes, len, .{ .len = @intCast(len) });
    }

    pub fn new_float(heap: *Heap, number: f64) Error!Value {
        return .from_object(try heap.create(object.Float, 0, .{ .number = number }));
    }

    /// A tuple whose elements the caller writes before any other code sees it.
    pub fn new_tuple_buffer(heap: *Heap, len: usize) Error!*object.Tuple {
        if (len > limits.elements_max) return error.HeapFull;
        return heap.create(object.Tuple, len * @sizeOf(Value), .{ .len = @intCast(len) });
    }

    pub fn new_tuple(heap: *Heap, items: []const Value) Error!*object.Tuple {
        const tuple = try heap.new_tuple_buffer(items.len);
        for (tuple.slice(), items) |*slot, item| slot.* = item;
        return tuple;
    }
};

test "objects and scratch share one block" {
    var memory: [256]u8 align(Heap.block_alignment) = undefined;
    var heap: Heap = .init(&memory);
    const string = try heap.new_string("abc");
    try std.testing.expectEqualStrings("abc", string.text());
    const mark = heap.scratch_start;
    _ = try heap.allocate_scratch(u8, 100);
    try std.testing.expectError(error.HeapFull, heap.allocate(200));
    heap.release_scratch(mark);
    _ = try heap.allocate(200);
}

test "a freeze covers what exists and nothing after it" {
    var memory: [256]u8 align(Heap.block_alignment) = undefined;
    var heap: Heap = .init(&memory);
    const before = try heap.new_tuple(&.{});
    try std.testing.expect(heap.is_mutable(before));
    heap.freeze();
    const after = try heap.new_tuple(&.{});
    try std.testing.expect(!heap.is_mutable(before));
    try std.testing.expect(heap.is_mutable(after));
    try std.testing.expect(!heap.is_mutable(&heap));
}

test "only the last block grows in place" {
    var memory: [256]u8 align(Heap.block_alignment) = undefined;
    var heap: Heap = .init(&memory);
    const first = @intFromPtr(try heap.allocate(16));
    try std.testing.expect(heap.extend(first + 16, 16));
    _ = try heap.allocate(8);
    try std.testing.expect(!heap.extend(first + 32, 16));
}
