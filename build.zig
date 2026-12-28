//! The build of alondra.
const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const stdx = b.dependency("stdx", .{ .target = target, .release = optimize != .Debug });
    const alondra = b.addModule("alondra", .{ .root_source_file = b.path("src/alondra.zig"), .target = target, .optimize = optimize, .omit_frame_pointer = optimize != .Debug });
    alondra.addImport("stdx", stdx.module("stdx"));
    const filters = b.option([]const []const u8, "test-filter", "Run only the tests whose name has this text") orelse &.{};
    const units = b.addTest(.{ .name = "alondra", .root_module = alondra, .filters = filters });
    const test_step = b.step("test", "Run the tests");
    test_step.dependOn(&b.addRunArtifact(units).step);
    const conformance = b.addTest(.{ .name = "conformance", .filters = filters, .root_module = b.createModule(.{
        .root_source_file = b.path("test/conformance/conformance.zig"),
        .target = target,
        .optimize = optimize,
    }) });
    conformance.root_module.addImport("alondra", alondra);
    conformance.root_module.addImport("stdx", stdx.module("stdx"));
    test_step.dependOn(&b.addRunArtifact(conformance).step);

    const runner = b.addExecutable(.{ .name = "run-file", .root_module = b.createModule(.{ .root_source_file = b.path("bench/run_file.zig"), .target = target, .optimize = optimize, .omit_frame_pointer = optimize != .Debug }) });
    runner.root_module.addImport("alondra", alondra);
    runner.root_module.addImport("stdx", stdx.module("stdx"));
    b.installArtifact(runner);
    const run = b.addRunArtifact(runner);
    if (b.args) |arguments| run.addArgs(arguments);
    b.step("run-file", "Run a Starlark file").dependOn(&run.step);
}
