//! `alondra` is the program for people who write Starlark files. Each command has a file in this folder,
//! and `program.zig` holds what they share.
const std = @import("std");
const format = @import("format.zig");
const lint = @import("lint.zig");
const program_module = @import("program.zig");
const stdx = @import("stdx");

const Io = std.Io;
const Program = program_module.Program;

comptime {
    // Zig 0.16's own `memset` writes byte by byte.
    if (@import("builtin").mode != .Debug) @export(&stdx.platform.memset, .{ .name = "memset", .linkage = .strong });
}

const commands = [_]program_module.Command{ format.command, lint.command };

const usage =
    \\Usage: alondra <command> [options] <path>...
    \\
    \\Commands:
    \\  fmt   Format Starlark files
    \\  lint  Find probable mistakes and functions that are too complex
    \\
    \\`alondra <command> --help` describes a command.
    \\
;

pub fn main(init: std.process.Init) !void {
    const arguments = try init.minimal.args.toSlice(init.arena.allocator());
    var stdout_buffer: [4096]u8 = undefined;
    var stdout = Io.File.stdout().writerStreaming(init.io, &stdout_buffer);
    var stderr_buffer: [4096]u8 = undefined;
    var stderr = Io.File.stderr().writerStreaming(init.io, &stderr_buffer);
    const environment = init.environ_map;
    const mode: Io.Terminal.Mode = try .detect(init.io, .stderr(), environment.contains("NO_COLOR"), environment.contains("CLICOLOR_FORCE"));
    var program: Program = .{ .io = init.io, .gpa = init.gpa, .stdout = &stdout.interface, .stderr = .{ .writer = &stderr.interface, .mode = mode } };
    run(&program, arguments[1..]) catch |err| try program.report_error(err);
    stdout.interface.flush() catch |err| try program.report_error(err);
    try stderr.interface.flush();
    std.process.exit(@intFromEnum(program.status));
}

fn run(program: *Program, arguments: []const [:0]const u8) !void {
    if (arguments.len == 0) {
        program.raise(.failure);
        return program.stderr.writer.writeAll(usage);
    }
    if (std.mem.eql(u8, arguments[0], "--help")) return program.stdout.writeAll(usage);
    for (commands) |command| {
        if (std.mem.eql(u8, arguments[0], command.name)) return program.run(command, arguments[1..]);
    }
    return program.refuse("Unknown command", arguments[0]);
}

test {
    _ = format;
    _ = lint;
    _ = program_module;
}
