//! `zig build run -- <file>` runs one of the Starlark files, and `zig build test` checks all of them.
const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const alondra = b.dependency("alondra", .{ .target = target, .optimize = optimize });
    const module = b.createModule(.{ .root_source_file = b.path("src/main.zig"), .target = target, .optimize = optimize });
    module.addImport("alondra", alondra.module("alondra"));

    const program = b.addExecutable(.{ .name = "language", .root_module = module });
    b.installArtifact(program);
    const run = b.addRunArtifact(program);
    run.setCwd(b.path("."));
    if (b.args) |arguments| run.addArgs(arguments);
    b.step("run", "Run a Starlark file, such as core/strings.star").dependOn(&run.step);

    const tests = b.addRunArtifact(b.addTest(.{ .root_module = module }));
    tests.setCwd(b.path("."));
    // The test reads the Starlark files when it runs, so the build does not see when one changes.
    tests.has_side_effects = true;
    b.step("test", "Compare the output of each file with its `#>` lines").dependOn(&tests.step);
}
