//! `alondra lint` refuses functions that are too complex, with `Evaluator.measure_cognitive_complexity`.
const std = @import("std");
const program_module = @import("program.zig");

/// The highest cognitive complexity that the linter accepts without the option `--threshold=`.
const threshold_default = 15;

const usage = std.fmt.comptimePrint(
    \\Usage: alondra lint [--threshold=<number>] <path>...
    \\
    \\Prints each function that has a cognitive complexity of more than the threshold. In a folder, it reads each file
    \\whose name ends in .star, and it skips symbolic links and hidden folders. The path - reads standard input.
    \\
    \\  --threshold=<number>  The highest complexity to accept, {d} by default
    \\  --help                Show this text
    \\
    \\Exit status: 0 for success, 1 when it prints a function, and 2 for an error.
    \\
, .{threshold_default});

pub const command: program_module.Command = .{ .name = "lint", .usage = usage, .options = &.{"--threshold="}, .process_file = lint_file };

fn lint_file(program: *program_module.Program, file: program_module.File) !void {
    const functions = program.evaluator.measure_cognitive_complexity(file.name, file.source) catch return program.report_failure();
    const threshold = program.number_of("--threshold=") orelse threshold_default;
    for (functions) |function| {
        if (function.score <= threshold) continue;
        program.raise(.findings);
        const position = function.position;
        try program_module.write_visible(program.stdout, position.file);
        try program.stdout.print(":{d}:{d}: {s} has a cognitive complexity of {d}, and the threshold is {d}\n", .{ position.line, position.column, function.name, function.score, threshold });
    }
}

test "each function over the threshold in a folder is printed" {
    var temporary = std.testing.tmpDir(.{});
    defer temporary.cleanup();
    const header = "def f(a):\n    pass\n\ndef g(a):\n";
    const branch = "    if a:\n        pass\n";
    try temporary.dir.writeFile(std.testing.io, .{ .sub_path = "allowed.star", .data = header ++ branch ** 15 });
    try temporary.dir.writeFile(std.testing.io, .{ .sub_path = "refused.star", .data = header ++ branch ** 16 });
    try program_module.expect_run(command, &temporary, "allowed.star", .success, "");
    try program_module.expect_run(command, &temporary, "", .findings, "{folder}/refused.star:4:1: g has a cognitive complexity of 16, and the threshold is 15\n");
}

test "a file with a syntax error has no scores" {
    var temporary = std.testing.tmpDir(.{});
    defer temporary.cleanup();
    try temporary.dir.writeFile(std.testing.io, .{ .sub_path = "a.star", .data = "def f(:\n" });
    try program_module.expect_run(command, &temporary, "a.star", .failure, "");
}
