//! `alondra fmt` writes Starlark files in the format of alondra, with `Evaluator.format_source`.
const std = @import("std");
const alondra = @import("alondra");
const program_module = @import("program.zig");

const Io = std.Io;
const Program = program_module.Program;

const usage =
    \\Usage: alondra fmt [--check] <path>...
    \\
    \\Formats Starlark files in place, and prints the name of each file that it changes. In a folder, it formats each
    \\file whose name ends in .star, and it skips symbolic links and hidden folders. The path - reads standard input and
    \\writes to standard output.
    \\
    \\  --check  Change nothing, and print the name of each file that is not formatted
    \\  --help   Show this text
    \\
    \\Exit status: 0 for success, 1 when --check finds a file that is not formatted, and 2 for an error.
    \\
;

pub const command: program_module.Command = .{ .name = "fmt", .usage = usage, .options = &.{"--check"}, .process_file = format_file };

fn format_file(program: *Program, file: program_module.File) !void {
    const formatted = try format(program, file) orelse return;
    defer program.gpa.free(formatted);
    const is_check = program.has_option("--check");
    if (file.is_stdin and !is_check) return program.stdout.writeAll(formatted);
    if (std.mem.eql(u8, file.source, formatted)) return;
    if (is_check) {
        program.raise(.findings);
    } else rewrite(program.io, file.name, file.source, formatted) catch |err| return program.report(file.name, err);
    try program_module.write_visible(program.stdout, file.name);
    try program.stdout.writeByte('\n');
}

/// The formatted source, or null after it has shown an error.
fn format(program: *Program, file: program_module.File) !?[]u8 {
    var formatted: Io.Writer.Allocating = .init(program.gpa);
    defer formatted.deinit();
    program.evaluator.format_source(file.name, file.source, &formatted.writer) catch |err| switch (err) {
        error.WriteFailed => return error.OutOfMemory,
        error.Failed => {
            try program.report_failure();
            return null;
        },
    };
    if (formatted.written().len > alondra.limits.source_bytes_max) {
        try program.report(file.name, error.FormattedFileTooLong);
        return null;
    }
    return try formatted.toOwnedSlice();
}

/// Writes into the file itself and not into a new one, so its owner, its permissions and its links stay. A file that
/// is read-only gives an error. When a write fails, such as on a full disk, it tries to write the source back.
fn rewrite(io: Io, path: []const u8, source: []const u8, formatted: []const u8) !void {
    const file = try Io.Dir.cwd().openFile(io, path, .{ .mode = .write_only });
    defer file.close(io);
    errdefer write_content(io, file, source) catch {};
    try write_content(io, file, formatted);
}

fn write_content(io: Io, file: Io.File, content: []const u8) !void {
    try file.writePositionalAll(io, content, 0);
    try file.setLength(io, content.len);
}

const testing = std.testing;

fn expect_file(folder: Io.Dir, path: []const u8, content: []const u8) !void {
    var buffer: [256]u8 = undefined;
    try testing.expectEqualStrings(content, try folder.readFile(testing.io, path, &buffer));
}

test "a folder has its files formatted, but not its hidden folders and links" {
    var temporary = testing.tmpDir(.{});
    defer temporary.cleanup();
    try temporary.dir.createDirPath(testing.io, "sites/deep");
    try temporary.dir.writeFile(testing.io, .{ .sub_path = "outside.star", .data = "x=1\n" });
    try temporary.dir.writeFile(testing.io, .{ .sub_path = "sites/deep/a.star", .data = "x=1\n" });
    try temporary.dir.writeFile(testing.io, .{ .sub_path = "sites/a.txt", .data = "x=1\n" });
    try temporary.dir.createDirPath(testing.io, "sites/.git");
    try temporary.dir.writeFile(testing.io, .{ .sub_path = "sites/.git/b.star", .data = "x=1\n" });
    try temporary.dir.symLink(testing.io, "../outside.star", "sites/link.star", .{});
    try program_module.expect_run(command, &temporary, "sites", .success, "{folder}/sites/deep/a.star\n");
    try expect_file(temporary.dir, "sites/deep/a.star", "x = 1\n");
    try expect_file(temporary.dir, "sites/a.txt", "x=1\n");
    try expect_file(temporary.dir, "sites/.git/b.star", "x=1\n");
    try expect_file(temporary.dir, "outside.star", "x=1\n");
    // A link that the user names is followed, and stays a link.
    try program_module.expect_run(command, &temporary, "sites/link.star", .success, "{folder}/sites/link.star\n");
    try expect_file(temporary.dir, "outside.star", "x = 1\n");
    const link = try temporary.dir.statFile(testing.io, "sites/link.star", .{ .follow_symlinks = false });
    try testing.expectEqual(.sym_link, link.kind);
}

test "a formatted file keeps its permissions and its links" {
    if (!Io.File.Permissions.has_executable_bit) return error.SkipZigTest;
    var temporary = testing.tmpDir(.{});
    defer temporary.cleanup();
    // The formatted file is shorter.
    try temporary.dir.writeFile(testing.io, .{ .sub_path = "a.star", .data = "x  =  1\n" });
    try temporary.dir.hardLink("a.star", temporary.dir, "b.star", testing.io, .{});
    // The usual umask would remove two of these bits from a new file.
    try temporary.dir.setFilePermissions(testing.io, "a.star", .fromMode(0o666), .{});
    try program_module.expect_run(command, &temporary, "a.star", .success, "{folder}/a.star\n");
    try expect_file(temporary.dir, "b.star", "x = 1\n");
    const stat = try temporary.dir.statFile(testing.io, "a.star", .{});
    try testing.expectEqual(0o666, stat.permissions.toMode() & 0o777);
}
