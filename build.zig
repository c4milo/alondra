//! The build of alondra.
//!
//! - `zig build test` runs the tests, the lint and the format check.
//! - `zig build run-file -- <path>` runs one Starlark file.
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
    add_runner(b, modules);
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
        .{ "types", "test/types_test.zig" },
        .{ "type errors", "test/type_errors_test.zig" },
        .{ "failure render", "test/failure_render_test.zig" },
        .{ "stack trace", "test/stack_trace_test.zig" },
        .{ "host types", "test/host_types_test.zig" },
        .{ "handle", "test/handle_test.zig" },
        .{ "math", "test/math_test.zig" },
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

fn add_runner(b: *std.Build, modules: Modules) void {
    const program = b.addExecutable(.{ .name = "run-file", .root_module = modules.create_user(b, "bench/run_file.zig") });
    b.installArtifact(program);
    const run = b.addRunArtifact(program);
    if (b.args) |arguments| run.addArgs(arguments);
    b.step("run-file", "Run a Starlark file").dependOn(&run.step);
}
