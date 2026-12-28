//! `zig build run` reads sites.star and prints its sites.
const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const alondra = b.dependency("alondra", .{ .target = target, .optimize = optimize });
    const module = b.createModule(.{ .root_source_file = b.path("src/main.zig"), .target = target, .optimize = optimize });
    module.addImport("alondra", alondra.module("alondra"));
    const program = b.addExecutable(.{ .name = "sites", .root_module = module });
    b.installArtifact(program);
    const run = b.addRunArtifact(program);
    run.setCwd(b.path("."));
    b.step("run", "Print the sites of sites.star").dependOn(&run.step);
}
