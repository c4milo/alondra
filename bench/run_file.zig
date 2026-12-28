//! Runs one Starlark file and shows its output: `zig build run-file -- <path>`. With `--times <n>` it runs
//! the file that many times, each in an empty evaluator, and writes the shortest time to standard error.
const std = @import("std");
const alondra = @import("alondra");
const stdx = @import("stdx");

comptime {
    // Zig 0.16's own `memset` writes byte by byte.
    if (@import("builtin").mode != .Debug) @export(&stdx.platform.memset, .{ .name = "memset", .linkage = .strong });
}

const source_bytes_max = 16 << 20;
const heap_bytes = 1 << 30;

/// The memory of the evaluator. It is static, because a profiler such as valgrind does not serve every `mmap`
/// of `page_allocator`.
var memory: [heap_bytes + (16 << 20)]u8 align(16) = undefined;

const Output = struct {
    writer: *std.Io.Writer,

    fn write(context: ?*anyopaque, line: []const u8) void {
        const output: *Output = @ptrCast(@alignCast(context.?));
        output.writer.print("{s}\n", .{line}) catch @panic("cannot write the output");
    }
};

pub fn main(init: std.process.Init) !void {
    const arguments = try init.minimal.args.toSlice(init.arena.allocator());
    var path: ?[]const u8 = null;
    var times: usize = 1;
    var next: usize = 1;
    while (next < arguments.len) : (next += 1) {
        if (std.mem.eql(u8, arguments[next], "--times") and next + 1 < arguments.len) {
            next += 1;
            times = try std.fmt.parseInt(usize, arguments[next], 10);
        } else path = arguments[next];
    }
    const known = path orelse return error.MissingPath;
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, known, init.arena.allocator(), .limited(source_bytes_max));

    var buffer: [4096]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(init.io, &buffer);
    var output: Output = .{ .writer = &stdout.interface };
    var fixed: std.heap.FixedBufferAllocator = .init(&memory);
    var evaluator: alondra.Evaluator = undefined;
    try evaluator.init(fixed.allocator(), .{
        .heap_bytes = heap_bytes,
        .dialect = .{ .types = .optional, .global_reassignment = true, .top_level_control = true },
        .printer = .{ .context = &output, .write = Output.write },
    });
    defer evaluator.deinit(fixed.allocator());

    var shortest: i96 = std.math.maxInt(i96);
    for (0..times) |_| {
        evaluator.reset();
        const start = std.Io.Timestamp.now(init.io, .awake);
        _ = evaluator.evaluate(known, source) catch {
            try stdout.interface.print("{f}", .{evaluator.failure});
            try stdout.interface.flush();
            std.process.exit(1);
        };
        shortest = @min(shortest, start.durationTo(.now(init.io, .awake)).nanoseconds);
    }
    try stdout.interface.flush();
    if (times > 1) std.debug.print("{d} ns\n", .{shortest});
}
