//! What the commands of `alondra` share: the options, the walk through folders, the errors and the exit status.
const std = @import("std");
const alondra = @import("alondra");

const Io = std.Io;
const Allocator = std.mem.Allocator;

const heap_bytes = 1 << 30;
const stdin_name = "<stdin>";

pub const File = struct {
    /// The path of the file, or `stdin_name`.
    name: []const u8,
    is_stdin: bool,
    source: []const u8,
};

/// The exit status. A higher one wins.
pub const Status = enum(u8) { success = 0, findings = 1, failure = 2 };

pub const Command = struct {
    /// The first argument of the program, which chooses the command.
    name: []const u8,
    usage: []const u8,
    /// The options that it takes, besides `--help`. One that ends in `=` takes a whole number after it.
    options: []const []const u8 = &.{},
    /// Runs once for each file, after a reset of the evaluator.
    process_file: *const fn (program: *Program, file: File) anyerror!void,
};

/// One run of `alondra`.
pub const Program = struct {
    command: Command = undefined,
    io: Io,
    gpa: Allocator,
    arguments: []const [:0]const u8 = &.{},
    evaluator: alondra.Evaluator = undefined,
    stdout: *Io.Writer,
    stderr: Io.Terminal,
    status: Status = .success,

    pub fn process_path(program: *Program, path: []const u8) !void {
        if (std.mem.eql(u8, path, "-")) return program.process_stdin();
        const stat = Io.Dir.cwd().statFile(program.io, path, .{}) catch |err| return program.report(path, err);
        if (stat.kind == .directory) return program.process_folder(path);
        return program.process_file(path);
    }

    /// Runs the command on the files of a folder. It skips symbolic links, because a link can name a file outside the
    /// folder, and hidden folders, because `.git` and caches hold files that no person writes.
    fn process_folder(program: *Program, path: []const u8) !void {
        var folder = Io.Dir.cwd().openDir(program.io, path, .{ .iterate = true }) catch |err| return program.report(path, err);
        defer folder.close(program.io);
        var walker = try folder.walkSelectively(program.gpa);
        defer walker.deinit();
        while (true) {
            // The rest of the folder does not depend on a folder that cannot be read. The walker leaves it after the error.
            const entry = walker.next(program.io) catch |err| {
                if (err == error.OutOfMemory) return err;
                try program.report(path, err);
                continue;
            };
            try program.process_entry(&walker, path, entry orelse return);
        }
    }

    fn process_entry(program: *Program, walker: *Io.Dir.SelectiveWalker, root: []const u8, found: Io.Dir.Walker.Entry) !void {
        var entry = found;
        const path = try Io.Dir.path.join(program.gpa, &.{ root, entry.path });
        defer program.gpa.free(path);
        entry.kind = find_kind(program.io, entry) catch |err| return program.report(path, err);
        if (entry.kind == .directory) {
            if (entry.basename[0] == '.') return;
            walker.enter(program.io, entry) catch |err| try program.report(path, err);
        } else if (entry.kind == .file and std.mem.endsWith(u8, entry.basename, ".star")) try program.process_file(path);
    }

    fn process_file(program: *Program, path: []const u8) !void {
        const source = Io.Dir.cwd().readFileAlloc(program.io, path, program.gpa, .limited(alondra.limits.source_bytes_max + 1)) catch |err| return program.report(path, err);
        defer program.gpa.free(source);
        return program.run_command(.{ .name = path, .is_stdin = false, .source = source });
    }

    fn process_stdin(program: *Program) !void {
        var stdin = Io.File.stdin().readerStreaming(program.io, &.{});
        const source = stdin.interface.allocRemaining(program.gpa, .limited(alondra.limits.source_bytes_max + 1)) catch |err| return program.report(stdin_name, err);
        defer program.gpa.free(source);
        return program.run_command(.{ .name = stdin_name, .is_stdin = true, .source = source });
    }

    fn run_command(program: *Program, file: File) !void {
        // The limit of steps is for each file.
        program.evaluator.reset();
        return program.command.process_file(program, file);
    }

    /// Shows the failure of the evaluator.
    pub fn report_failure(program: *Program) !void {
        program.raise(.failure);
        try program.evaluator.failure.render(program.stderr);
    }

    pub fn report(program: *Program, path: []const u8, err: anyerror) !void {
        program.raise(.failure);
        try program.stderr.writer.writeAll("alondra: ");
        try write_visible(program.stderr.writer, path);
        try program.stderr.writer.writeAll(": ");
        try write_error(program.stderr.writer, err);
    }

    /// Reports an error that is about no path, such as when the output is closed.
    pub fn report_error(program: *Program, err: anyerror) !void {
        program.raise(.failure);
        try program.stderr.writer.writeAll("alondra: ");
        try write_error(program.stderr.writer, err);
    }

    /// Refuses an argument of the program.
    pub fn refuse(program: *Program, reason: []const u8, argument: []const u8) !void {
        program.raise(.failure);
        try program.stderr.writer.print("alondra: {s}: ", .{reason});
        try write_visible(program.stderr.writer, argument);
        try program.stderr.writer.writeByte('\n');
    }

    pub fn raise(program: *Program, status: Status) void {
        program.status = @enumFromInt(@max(@intFromEnum(program.status), @intFromEnum(status)));
    }

    pub fn has_option(program: *const Program, option: []const u8) bool {
        for (program.arguments) |argument| {
            if (std.mem.eql(u8, argument, option)) return true;
        }
        return false;
    }

    /// The number after an option, from the last argument that has it. `run` has checked each one.
    pub fn number_of(program: *const Program, option: []const u8) ?u64 {
        var number: ?u64 = null;
        for (program.arguments) |argument| {
            const text = std.mem.cutPrefix(u8, argument, option) orelse continue;
            number = std.fmt.parseUnsigned(u64, text, 10) catch unreachable;
        }
        return number;
    }

    /// Runs the command on each path of the arguments.
    pub fn run(program: *Program, command: Command, arguments: []const [:0]const u8) !void {
        program.command = command;
        program.arguments = arguments;
        if (program.has_option("--help")) return program.stdout.writeAll(program.command.usage);
        var paths_len: usize = 0;
        for (program.arguments) |argument| {
            if (!is_option(argument)) {
                paths_len += 1;
            } else if (program.find_mistake(argument)) |mistake| {
                return program.refuse(mistake, argument);
            }
        }
        if (paths_len == 0) {
            program.raise(.failure);
            return program.stderr.writer.writeAll(program.command.usage);
        }
        try program.evaluator.init(program.gpa, .{ .heap_bytes = heap_bytes });
        defer program.evaluator.deinit(program.gpa);
        for (program.arguments) |argument| {
            if (!is_option(argument)) try program.process_path(argument);
        }
    }

    fn is_option(argument: []const u8) bool {
        return argument.len > 1 and argument[0] == '-';
    }

    /// What is wrong with an option, or null when the command takes it.
    fn find_mistake(program: *const Program, argument: []const u8) ?[]const u8 {
        for (program.command.options) |option| {
            if (!std.mem.endsWith(u8, option, "=")) {
                if (std.mem.eql(u8, argument, option)) return null;
            } else if (std.mem.cutPrefix(u8, argument, option)) |number| {
                _ = std.fmt.parseUnsigned(u64, number, 10) catch return "Not a whole number";
                return null;
            }
        }
        return "Unexpected argument";
    }
};

/// Writes an error in the words of other programs, when it is a common one.
fn write_error(writer: *Io.Writer, err: anyerror) !void {
    const bytes_max = alondra.limits.source_bytes_max;
    try switch (err) {
        error.FileNotFound => writer.writeAll("No such file or directory\n"),
        error.AccessDenied, error.PermissionDenied => writer.writeAll("Permission denied\n"),
        error.StreamTooLong => writer.print("The file has more than {d} bytes\n", .{bytes_max}),
        error.FormattedFileTooLong => writer.print("The formatted file has more than {d} bytes\n", .{bytes_max}),
        error.NotDir => writer.writeAll("Not a directory\n"),
        error.WriteFailed => writer.writeAll("Cannot write to standard output\n"),
        else => writer.print("{t}\n", .{err}),
    };
}

/// Writes the name of a file or an argument, with `?` for each control character. In a terminal or a CI log, such a
/// character could give a command or start a line of its own.
pub fn write_visible(writer: *Io.Writer, name: []const u8) !void {
    for (name, 0..) |byte, index| {
        // In UTF-8, the control characters after ASCII are 0xc2 and one of these bytes.
        const is_control = std.ascii.isControl(byte) or (byte >= 0x80 and byte < 0xa0 and index > 0 and name[index - 1] == 0xc2);
        try writer.writeByte(if (is_control) '?' else byte);
    }
}

/// The kind of an entry, which some file systems do not give with its name.
fn find_kind(io: Io, entry: Io.Dir.Walker.Entry) !Io.File.Kind {
    if (entry.kind != .unknown) return entry.kind;
    return (try entry.dir.statFile(io, entry.basename, .{ .follow_symlinks = false })).kind;
}

/// Runs a command in a test on a path in the folder, and expects this status and this output. In `output`, `{folder}`
/// stands for the path of the folder.
pub fn expect_run(command: Command, folder: *const std.testing.TmpDir, path: []const u8, status: Status, output: []const u8) !void {
    const gpa = std.testing.allocator;
    const root = try std.fmt.allocPrint(gpa, ".zig-cache/tmp/{s}", .{folder.sub_path});
    defer gpa.free(root);
    const full_path = try Io.Dir.path.join(gpa, &.{ root, path });
    defer gpa.free(full_path);
    const expected = try std.mem.replaceOwned(u8, gpa, output, "{folder}", root);
    defer gpa.free(expected);
    var stdout: Io.Writer.Allocating = .init(gpa);
    defer stdout.deinit();
    var stderr: Io.Writer.Allocating = .init(gpa);
    defer stderr.deinit();
    var program: Program = .{ .command = command, .io = std.testing.io, .gpa = gpa, .stdout = &stdout.writer, .stderr = .{ .writer = &stderr.writer, .mode = .no_color } };
    try program.evaluator.init(gpa, .{ .heap_bytes = 1 << 20 });
    defer program.evaluator.deinit(gpa);
    try program.process_path(full_path);
    try std.testing.expectEqual(status, program.status);
    try std.testing.expectEqualStrings(expected, stdout.written());
}

test "a control character is not shown" {
    var buffer: [64]u8 = undefined;
    var writer: Io.Writer = .fixed(&buffer);
    try write_visible(&writer, "a\x1b[31m\nb\u{9b}.star caf\u{e9} \u{4e80}");
    try std.testing.expectEqualStrings("a?[31m?b\xc2?.star caf\u{e9} \u{4e80}", writer.buffered());
}
