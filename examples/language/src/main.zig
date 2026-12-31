//! Runs one of the Starlark files of this example and prints its output. The test runs all of them and compares
//! their output with the lines that start with `#>`.
const std = @import("std");
const alondra = @import("alondra");

const Io = std.Io;
const Allocator = std.mem.Allocator;

const source_bytes_max = 1 << 20;
const heap_bytes = 4 << 20;
const steps_max = 100_000;
/// What starts a line of expected output.
const output_mark = "#>";

const Folder = struct { name: []const u8, dialect: alondra.Dialect };

/// The files of a folder have the same dialect.
const folders = [_]Folder{
    .{ .name = "core", .dialect = .{} },
    .{ .name = "options", .dialect = .{ .global_reassignment = true, .top_level_control = true } },
    .{ .name = "types", .dialect = .{ .types = .optional } },
    .{ .name = "types_required", .dialect = .{ .types = .required } },
};

fn dialect_of(path: []const u8) ?alondra.Dialect {
    const end = std.mem.findScalar(u8, path, '/') orelse return null;
    for (folders) |folder| {
        if (std.mem.eql(u8, folder.name, path[0..end])) return folder.dialect;
    }
    return null;
}

/// Loads modules and prints for the evaluator.
const Host = struct {
    io: Io,
    /// Keeps each source until the evaluator is done with it.
    arena: Allocator,
    output: *Io.Writer,
    /// The color mode for `Failure.render`. When it is null, a failure has the form `{f}`, as in the `#>` lines.
    mode: ?Io.Terminal.Mode = null,

    fn read(host: *const Host, path: []const u8) ![]const u8 {
        return Io.Dir.cwd().readFileAlloc(host.io, path, host.arena, .limited(source_bytes_max));
    }

    fn find(context: ?*anyopaque, name: []const u8) ?[]const u8 {
        const host: *const Host = @ptrCast(@alignCast(context.?));
        return host.read(name) catch null;
    }

    fn print(context: ?*anyopaque, line: []const u8) void {
        const host: *const Host = @ptrCast(@alignCast(context.?));
        host.output.print("{s}\n", .{line}) catch @panic("cannot write the output");
    }
};

/// Writes what the file prints, and then its failure if it has one. Many of the files fail on purpose, so a failure is
/// output here, and not an error of the program.
fn run_file(gpa: Allocator, host: *Host, path: []const u8, source: []const u8, dialect: alondra.Dialect) !void {
    var evaluator: alondra.Evaluator = undefined;
    try evaluator.init(gpa, .{
        .heap_bytes = heap_bytes,
        .steps_max = steps_max,
        .dialect = dialect,
        .loader = .{ .context = host, .find = Host.find },
        .printer = .{ .context = host, .write = Host.print },
    });
    defer evaluator.deinit(gpa);
    try evaluator.define("struct", alondra.struct_constructor());
    try evaluator.define("math", try alondra.create_math(&evaluator));
    try evaluator.define("regex", try alondra.create_regex(&evaluator));
    try evaluator.define_type(alondra.RegexMatch);

    _ = evaluator.evaluate(path, source) catch {
        const mode = host.mode orelse return host.output.print("{f}", .{evaluator.failure});
        try evaluator.failure.render(.{ .writer = host.output, .mode = mode });
    };
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const arguments = try init.minimal.args.toSlice(arena);
    const path = if (arguments.len == 2) arguments[1] else "";
    const dialect = dialect_of(path) orelse {
        std.debug.print("usage: zig build run -- <file>, such as core/strings.star\n", .{});
        std.process.exit(2);
    };

    var buffer: [4096]u8 = undefined;
    var stdout = Io.File.stdout().writer(init.io, &buffer);
    const environment = init.environ_map;
    const mode: Io.Terminal.Mode = try .detect(init.io, .stdout(), environment.contains("NO_COLOR"), environment.contains("CLICOLOR_FORCE"));
    var host: Host = .{ .io = init.io, .arena = arena, .output = &stdout.interface, .mode = mode };
    try run_file(init.gpa, &host, path, try host.read(path), dialect);
    try stdout.interface.flush();
}

/// The text after each `#>`, one line for each.
fn expected_output(arena: Allocator, source: []const u8) ![]const u8 {
    var expected: Io.Writer.Allocating = .init(arena);
    var lines = std.mem.splitScalar(u8, source, '\n');
    while (lines.next()) |line| {
        const text = std.mem.cutPrefix(u8, line, output_mark) orelse continue;
        try expected.writer.print("{s}\n", .{std.mem.cutPrefix(u8, text, " ") orelse text});
    }
    return expected.written();
}

fn check_file(arena: Allocator, path: []const u8, dialect: alondra.Dialect) !void {
    errdefer std.debug.print("in the file {s}\n", .{path});
    var output: Io.Writer.Allocating = .init(arena);
    var host: Host = .{ .io = std.testing.io, .arena = arena, .output = &output.writer };
    const source = try host.read(path);
    try run_file(std.testing.allocator, &host, path, source, dialect);
    try std.testing.expectEqualStrings(try expected_output(arena, source), output.written());
}

test "each file has the output that it shows" {
    var arena: std.heap.ArenaAllocator = .init(std.testing.allocator);
    defer arena.deinit();
    for (folders) |folder| {
        var directory = try Io.Dir.cwd().openDir(std.testing.io, folder.name, .{ .iterate = true });
        defer directory.close(std.testing.io);
        var walker = try directory.walk(std.testing.allocator);
        defer walker.deinit();
        while (try walker.next(std.testing.io)) |entry| {
            if (entry.kind != .file) continue;
            try check_file(arena.allocator(), try std.fmt.allocPrint(arena.allocator(), "{s}/{s}", .{ folder.name, entry.path }), folder.dialect);
        }
    }
}
