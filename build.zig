//! The build of alondra.
//!
//! - `zig build` installs the program `alondra` in `zig-out/bin`.
//! - `zig build test` runs the tests, the lint and the format check.
//! - `zig build run-file -- <path>` runs one Starlark file.
//! - `zig build alondra -- fmt <path>...` formats Starlark files.
//! - `zig build alondra -- lint <path>...` finds probable mistakes in Starlark files.
//! - `zig build lint` scores cognitive complexity and runs the rules of tools/lint.zig.
//! - `zig build prove -Dsapo` checks the proofs in `src/*_proofs.zig`, for every input inside their bounds.
//! - `zig build lint-commits` checks the commit messages that this branch adds.
//! - `zig build hooks` makes git run .githooks/pre-push before each push.
const std = @import("std");
const commits = @import("build/commits.zig");
const lint = @import("build/lint.zig");
const prove = @import("build/prove.zig");

const Modules = struct {
    alondra: *std.Build.Module,
    stdx: *std.Build.Module,
    target: std.Build.ResolvedTarget,
    optimize: std.builtin.OptimizeMode,

    /// A module with the options of the library, that imports it.
    fn create_user(modules: Modules, b: *std.Build, root: []const u8) *std.Build.Module {
        const module = b.createModule(.{
            .root_source_file = b.path(root),
            .target = modules.target,
            .optimize = modules.optimize,
            .omit_frame_pointer = modules.optimize != .Debug,
        });
        module.addImport("alondra", modules.alondra);
        module.addImport("stdx", modules.stdx);
        return module;
    }
};

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const stdx = b.dependency("stdx", .{ .target = target, .release = optimize != .Debug }).module("stdx");
    const alondra = b.addModule("alondra", .{
        .root_source_file = b.path("src/alondra.zig"),
        .target = target,
        .optimize = optimize,
        // The interpreter's loop needs each register of the CPU.
        .omit_frame_pointer = optimize != .Debug,
    });
    alondra.addImport("stdx", stdx);

    // The steps below are for work on alondra itself. A program that depends on it does not fetch the linters.
    if (b.pkg_hash.len != 0) return;
    const modules: Modules = .{ .alondra = alondra, .stdx = stdx, .target = target, .optimize = optimize };
    const test_step = b.step("test", "Run the tests, the lint and the format check");
    add_tests(b, test_step, modules);
    _ = add_program(b, modules, .{ .name = "run-file", .root = "bench/run_file.zig", .description = "Run a Starlark file" });
    add_commands(b, test_step, modules);
    prove.add(b, @This(), stdx);
    const pepegrillo = b.lazyDependency("pepegrillo", .{}) orelse return;
    const tools = lint.add(b, pepegrillo.module("pepegrillo"));
    commits.add_lint(b, tools.commit_lint);
    commits.add_hooks(b);
    test_step.dependOn(commits.add_hook_check(b, pepegrillo));
    test_step.dependOn(tools.step);
    b.step("pre-push", "Run the quick checks that .githooks/pre-push runs").dependOn(tools.step);
}

fn add_tests(b: *std.Build, step: *std.Build.Step, modules: Modules) void {
    const filters = b.option([]const []const u8, "test-filter", "Run only the tests whose name has this text") orelse &.{};
    const units = b.addTest(.{ .name = "alondra", .root_module = modules.alondra, .filters = filters });
    step.dependOn(&b.addRunArtifact(units).step);
    const suites = [_]struct { []const u8, []const u8 }{
        .{ "library", "test/library_test.zig" },
        .{ "hostile input", "test/hostile_input_test.zig" },
        .{ "table steps", "test/table_steps_test.zig" },
        .{ "scan steps", "test/scan_steps_test.zig" },
        .{ "types", "test/types_test.zig" },
        .{ "type errors", "test/type_errors_test.zig" },
        .{ "failure render", "test/failure_render_test.zig" },
        .{ "failure parts", "test/failure_parts_test.zig" },
        .{ "tokenizer", "test/tokenizer_test.zig" },
        .{ "stack trace", "test/stack_trace_test.zig" },
        .{ "host types", "test/host_types_test.zig" },
        .{ "host module", "test/host_module_test.zig" },
        .{ "host large module", "test/host_large_module_test.zig" },
        .{ "host function module", "test/host_function_module_test.zig" },
        .{ "host enum", "test/host_enum_test.zig" },
        .{ "host union", "test/host_union_test.zig" },
        .{ "host call", "test/host_call_test.zig" },
        .{ "handle", "test/handle_test.zig" },
        .{ "format", "test/format_test.zig" },
        .{ "commands", "command/alondra.zig" },
        .{ "complexity", "test/complexity_test.zig" },
        .{ "lint", "test/lint_test.zig" },
        .{ "math", "test/math_test.zig" },
        .{ "regex", "test/regex_test.zig" },
        .{ "conformance", "test/conformance/conformance.zig" },
    };
    for (suites) |suite| {
        const tests = b.addTest(.{ .name = suite[0], .root_module = modules.create_user(b, suite[1]), .filters = filters });
        step.dependOn(&b.addRunArtifact(tests).step);
    }
    for ([_][]const u8{ "alerts", "language", "references" }) |name| {
        const folder = b.pathJoin(&.{ "examples", name });
        const root = modules.create_user(b, b.pathJoin(&.{ folder, "src/main.zig" }));
        const tests = b.addRunArtifact(b.addTest(.{ .name = name, .root_module = root, .filters = filters }));
        tests.setCwd(b.path(folder));
        // The tests read the Starlark files when they run, so the build does not see when one changes.
        tests.has_side_effects = true;
        step.dependOn(&tests.step);
    }
}

/// The program `alondra`. `zig build test` checks the Starlark files in `examples` and `bench/scripts` with it, and tests
/// its arguments, output and exit status.
fn add_commands(b: *std.Build, test_step: *std.Build.Step, modules: Modules) void {
    const program = add_program(b, modules, .{ .name = "alondra", .root = "command/alondra.zig", .description = "Run the program `alondra`" });
    for ([_][]const []const u8{ &.{ "fmt", "--check" }, &.{"lint"} }) |command| {
        const check = b.addRunArtifact(program);
        check.addArgs(command);
        check.addArgs(&.{ "examples", "bench/scripts" });
        check.setCwd(b.path("."));
        // The program reads the files when it runs, so the build does not see when one changes.
        check.has_side_effects = true;
        test_step.dependOn(&check.step);
    }

    const cases = [_]struct { arguments: []const []const u8, input: []const u8 = "", output: []const u8 = "", message: []const u8 = "", status: u8 }{
        .{ .arguments = &.{ "fmt", "-" }, .input = "x=1\n", .output = "x = 1\n", .status = 0 },
        .{ .arguments = &.{ "fmt", "--check", "-" }, .input = "x = 1\n", .status = 0 },
        .{ .arguments = &.{ "fmt", "--check", "-" }, .input = "x=1\n", .output = "<stdin>\n", .status = 1 },
        .{ .arguments = &.{ "fmt", "-" }, .input = "x = = 1\n", .message = "<stdin>:1:5", .status = 2 },
        .{ .arguments = &.{ "fmt", "--chekc", "-" }, .message = "Unexpected argument: --chekc", .status = 2 },
        .{ .arguments = &.{ "fmt", "missing.star" }, .message = "missing.star: No such file or directory", .status = 2 },
        .{ .arguments = &.{"fmt"}, .message = "Usage: alondra fmt", .status = 2 },
        .{ .arguments = &.{ "lint", "-" }, .input = "def f(a):\n" ++ "    if a:\n        pass\n" ** 16, .output = "<stdin>:1:1: f has a cognitive complexity of 16, and the threshold is 15 [complexity]\n", .status = 1 },
        .{ .arguments = &.{ "lint", "--threshold=16", "-" }, .input = "def f(a):\n" ++ "    if a:\n        pass\n" ** 16, .status = 0 },
        .{ .arguments = &.{ "lint", "-" }, .input = "load(\"a.star\", \"b\")\n", .output = "<stdin>:1:16: b is never used [unused-name]\n", .status = 1 },
        .{ .arguments = &.{ "lint", "--threshold", "16", "-" }, .message = "Unexpected argument: --threshold", .status = 2 },
        .{ .arguments = &.{ "lint", "--threshold=high", "-" }, .message = "Not a whole number: --threshold=high", .status = 2 },
        .{ .arguments = &.{ "lint", "--threshold=-1", "-" }, .message = "Not a whole number: --threshold=-1", .status = 2 },
        .{ .arguments = &.{ "format", "-" }, .message = "Unknown command: format", .status = 2 },
        .{ .arguments = &.{}, .message = "Usage: alondra <command>", .status = 2 },
    };
    for (cases) |case| {
        const run = b.addRunArtifact(program);
        run.addArgs(case.arguments);
        run.setStdIn(.{ .bytes = case.input });
        // `expectStdOutEqual` expects status 0 when no status is set before it.
        run.expectExitCode(case.status);
        run.expectStdOutEqual(case.output);
        run.addCheck(.{ .expect_stderr_match = case.message });
        test_step.dependOn(&run.step);
    }
}

const Program = struct { name: []const u8, root: []const u8, description: []const u8 };

/// Installs a program, and adds a step with its name that runs it.
fn add_program(b: *std.Build, modules: Modules, options: Program) *std.Build.Step.Compile {
    const program = b.addExecutable(.{ .name = options.name, .root_module = modules.create_user(b, options.root) });
    b.installArtifact(program);
    const run = b.addRunArtifact(program);
    if (b.args) |arguments| run.addArgs(arguments);
    b.step(options.name, options.description).dependOn(&run.step);
    return program;
}
