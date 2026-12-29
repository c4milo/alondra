//! `alondra lint` prints probable mistakes, with `Evaluator.lint_source`, and functions that are too complex, with
//! `Evaluator.measure_cognitive_complexity`.
const std = @import("std");
const alondra = @import("alondra");
const program_module = @import("program.zig");

/// The highest cognitive complexity that the linter accepts without the option `--threshold=`.
const threshold_default = 15;

const usage = std.fmt.comptimePrint(
    \\Usage: alondra lint [--threshold=<number>] <path>...
    \\
    \\Prints names that are never used, code that never runs, and expressions whose result is not used. It also prints
    \\each function that has a cognitive complexity of more than the threshold. In a folder, it reads each file whose
    \\name ends in .star, and it skips symbolic links and hidden folders. The path - reads standard input.
    \\
    \\To disable a rule for one statement, write a comment at the end of its line, or alone on the line before:
    \\# alondra: disable=<rule> -- <reason>
    \\
    \\  --threshold=<number>  The highest complexity to accept, {d} by default
    \\  --help                Show this text
    \\
    \\Exit status: 0 for success, 1 when it finds something, and 2 for an error.
    \\
, .{threshold_default});

pub const command: program_module.Command = .{ .name = "lint", .usage = usage, .options = &.{"--threshold="}, .process_file = lint_file };

fn lint_file(program: *program_module.Program, file: program_module.File) !void {
    const diagnostics = program.evaluator.lint_source(file.name, file.source) catch return program.report_failure();
    const functions = program.evaluator.measure_cognitive_complexity(file.name, file.source) catch return program.report_failure();
    const threshold = program.number_of("--threshold=") orelse threshold_default;
    var printed: usize = 0;
    for (functions) |function| {
        const is_complex = function.score > threshold;
        if (is_complex == function.is_suppressed) continue;
        while (printed < diagnostics.len and is_before(diagnostics[printed].position, function.position)) : (printed += 1) {
            try print_finding(program, diagnostics[printed].position, "{f}", .{diagnostics[printed]});
        }
        const ending = if (is_complex) " [complexity]" else ", so remove the rule complexity from the comment";
        try print_finding(program, function.position, "{s} has a cognitive complexity of {d}, and the threshold is {d}{s}", .{ function.name, function.score, threshold, ending });
    }
    for (diagnostics[printed..]) |diagnostic| try print_finding(program, diagnostic.position, "{f}", .{diagnostic});
}

fn is_before(left: alondra.Position, right: alondra.Position) bool {
    return if (left.line == right.line) left.column < right.column else left.line < right.line;
}

fn print_finding(program: *program_module.Program, position: alondra.Position, comptime format: []const u8, arguments: anytype) !void {
    program.raise(.findings);
    try program_module.write_visible(program.stdout, position.file);
    try program.stdout.print(":{d}:{d}: " ++ format ++ "\n", .{ position.line, position.column } ++ arguments);
}

test "each function over the threshold in a folder is printed" {
    var temporary = std.testing.tmpDir(.{});
    defer temporary.cleanup();
    const header = "def f(_a):\n    pass\n\ndef g(a):\n";
    const branch = "    if a:\n        pass\n";
    try temporary.dir.writeFile(std.testing.io, .{ .sub_path = "allowed.star", .data = header ++ branch ** 15 });
    try temporary.dir.writeFile(std.testing.io, .{ .sub_path = "refused.star", .data = header ++ branch ** 16 });
    try program_module.expect_run(command, &temporary, "allowed.star", .success, "");
    try program_module.expect_run(command, &temporary, "", .findings, "{folder}/refused.star:4:1: g has a cognitive complexity of 16, and the threshold is 15 [complexity]\n");
}

test "a comment accepts a function over the threshold, and no other function" {
    var temporary = std.testing.tmpDir(.{});
    defer temporary.cleanup();
    const comment = "  # alondra: disable=complexity -- why\n";
    try temporary.dir.writeFile(std.testing.io, .{ .sub_path = "a.star", .data = "def f(a):" ++ comment ++ "    if a:\n        pass\n" ** 16 });
    try program_module.expect_run(command, &temporary, "a.star", .success, "");
    try temporary.dir.writeFile(std.testing.io, .{ .sub_path = "a.star", .data = "def f(a):" ++ comment ++ "    if a:\n        pass\n" ** 15 });
    try program_module.expect_run(command, &temporary, "a.star", .findings, "{folder}/a.star:1:1: f has a cognitive complexity of 15, and the threshold is 15, so remove the rule complexity from the comment\n");
}

test "a file with a syntax error has no scores" {
    var temporary = std.testing.tmpDir(.{});
    defer temporary.cleanup();
    try temporary.dir.writeFile(std.testing.io, .{ .sub_path = "a.star", .data = "def f(:\n" });
    try program_module.expect_run(command, &temporary, "a.star", .failure, "");
}

test "the findings of a file are in the order of the file" {
    var temporary = std.testing.tmpDir(.{});
    defer temporary.cleanup();
    const complex = "def f(a):\n" ++ "    if a:\n        pass\n" ** 16;
    try temporary.dir.writeFile(std.testing.io, .{ .sub_path = "a.star", .data = "def _f():\n    1\n" ++ complex ++ "def _g(): pass\n" });
    try program_module.expect_run(command, &temporary, "a.star", .findings,
        \\{folder}/a.star:1:1: _f is never used [unused-name]
        \\{folder}/a.star:2:5: the result of this expression is not used [unused-expression]
        \\{folder}/a.star:3:1: f has a cognitive complexity of 16, and the threshold is 15 [complexity]
        \\{folder}/a.star:36:1: _g is never used [unused-name]
        \\
    );
}
