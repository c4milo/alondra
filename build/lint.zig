//! `zig build lint`: the score of cognitive complexity, the rules of tools/lint.zig, and the format.
//!
//! A clean tree cannot show that a check works. So the scorer and the linter each read a second input that
//! breaks their rules, and the build fails when they find nothing there.
const std = @import("std");

/// Never raise it: split the function.
const cognitive_complexity_max = "15";
const source_paths = [_][]const u8{ "build", "command", "src", "test", "tools" } ++ example_paths("/src");
const source_files = [_][]const u8{ "build.zig", "bench/run_file.zig" } ++ example_paths("/build.zig");
const examples = [_][]const u8{ "alerts", "language", "references", "sites" };
const document_paths = [_][]const u8{ "README.md", "CONTRIBUTING.md", "SECURITY.md", "CODE_OF_CONDUCT.md", "CLAUDE.md", "REVIEW.md", "examples/README.md", "test/conformance/README.md", ".github/pull_request_template.md" };

/// One `if` over the limit: five nested ones score 15, and the last scores 1.
const complex_source =
    \\pub fn canary(a: bool, b: bool, c: bool) u32 {
    \\    if (a) {
    \\        if (b) {
    \\            if (c) {
    \\                if (a) {
    \\                    if (b) return 5;
    \\                }
    \\            }
    \\        }
    \\    }
    \\    if (c) return 1;
    \\    return 0;
    \\}
    \\
;

/// One fault for each rule of `rule_names` that reads Zig, and more lines than a file may have.
const faulty_source =
    \\const std = @import("std");
    \\pub fn canary() void {
    \\    _ = std.heap;
    \\    _ = std.posix;
    \\    _ = std.time;
    \\    while (true) {}
    \\    const silence_ns = 1;
    \\    try may_fail();
    \\    defer release();
    \\    std.mem.copyForwards(u8, shared[0..1234], shared[1..]);
    \\}
    \\var shared: []u8 = &.{};
    \\
++ "//\n" ** 500;

const rule_names = [_][]const u8{ "heap", "io", "determinism", "unbounded-loop", "file-length", "markdown", "standard-terms", "magic-numbers", "global-state", "defer-order", "slow-std" };

/// The path in each example. The folder of an example can also hold packages that Zig fetched, which are not ours.
fn example_paths(comptime path: []const u8) [examples.len][]const u8 {
    comptime var paths: [examples.len][]const u8 = undefined;
    inline for (&paths, examples) |*made, name| made.* = "examples/" ++ name ++ path;
    const known = paths;
    return known;
}

pub const Tools = struct {
    step: *std.Build.Step,
    commit_lint: *std.Build.Module,
};

pub fn add(b: *std.Build, pepegrillo: *std.Build.Module) Tools {
    const step = b.step("lint", "Check the complexity, the rules, the documents and the format");
    add_complexity(b, step, tool(b, pepegrillo, "tools/cognitive_complexity.zig"));
    add_rules(b, step, tool(b, pepegrillo, "tools/lint.zig"));
    step.dependOn(&b.addFmt(.{ .paths = &(source_paths ++ source_files ++ .{"build.zig.zon"}), .check = true }).step);
    const commit_lint = tool(b, pepegrillo, "tools/commit_lint.zig");
    // A clone with no `origin/main` cannot run this tool, so the lint at least compiles it.
    step.dependOn(&b.addExecutable(.{ .name = "commit_lint", .root_module = commit_lint }).step);
    return .{ .step = step, .commit_lint = commit_lint };
}

fn add_complexity(b: *std.Build, step: *std.Build.Step, module: *std.Build.Module) void {
    const program = b.addExecutable(.{ .name = "cognitive_complexity", .root_module = module });
    const score = b.addRunArtifact(program);
    score.addArgs(&.{ "--max", cognitive_complexity_max });
    for (source_files) |path| score.addFileArg(b.path(path));
    for (source_paths) |path| score.addDirectoryArg(b.path(path));
    step.dependOn(&score.step);

    const canary = b.addRunArtifact(program);
    canary.addArgs(&.{ "--max", cognitive_complexity_max });
    canary.addFileArg(b.addWriteFiles().add("canary.zig", complex_source));
    canary.expectExitCode(1);
    canary.addCheck(.{ .expect_stdout_match = "scored 16 (max 15)" });
    step.dependOn(&canary.step);
}

fn add_rules(b: *std.Build, step: *std.Build.Step, module: *std.Build.Module) void {
    const program = b.addExecutable(.{ .name = "lint", .root_module = module });
    const rules = b.addRunArtifact(program);
    for (source_paths) |path| rules.addDirectoryArg(b.path(path));
    for (document_paths) |path| rules.addFileArg(b.path(path));
    step.dependOn(&rules.step);

    const tree = b.addWriteFiles();
    _ = tree.add("src/canary.zig", faulty_source);
    _ = tree.add("canary.md", "# canary\n\n```\ncode\n```\n");
    const canary = b.addRunArtifact(program);
    canary.addDirectoryArg(tree.getDirectory());
    canary.expectExitCode(1);
    for (rule_names) |name| canary.addCheck(.{ .expect_stdout_match = b.fmt("[{s}]", .{name}) });
    step.dependOn(&canary.step);
}

fn tool(b: *std.Build, pepegrillo: *std.Build.Module, root: []const u8) *std.Build.Module {
    const module = b.createModule(.{ .root_source_file = b.path(root), .target = b.graph.host, .optimize = .Debug });
    module.addImport("pepegrillo", pepegrillo);
    return module;
}
