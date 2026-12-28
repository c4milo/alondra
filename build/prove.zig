//! `zig build prove -Dsapo [-- <part of a name>]`: the proofs of `src/`, which sapo checks for every input
//! inside their bounds. It is not part of `zig build test`, because it fetches sapo and CBMC.
const std = @import("std");

const proof_files = [_][]const u8{
    "src/byte_search_proofs.zig",
    "src/characters_proofs.zig",
    "src/heap_proofs.zig",
    "src/instruction_proofs.zig",
    "src/list_proofs.zig",
    "src/range_proofs.zig",
    "src/small_integers_proofs.zig",
    "src/subscript_proofs.zig",
    "src/table_proofs.zig",
    "src/value_proofs.zig",
};

/// The most memory of a proof whose options set no limit, in MiB. The default of sapo, 4096, lets fewer proofs run at
/// the same time.
const memory_mib = 1024;

/// `build_file` is `build.zig` itself, whose manifest names sapo.
pub fn add(b: *std.Build, comptime build_file: type, stdx: *std.Build.Module) void {
    const is_wanted = b.option(bool, "sapo", "Fetch sapo and CBMC, for the step prove") orelse false;
    const step = b.step("prove", "Check the proofs of src/*_proofs.zig (needs -Dsapo)");
    if (!is_wanted) return step.dependOn(&b.addFail("this step fetches sapo and CBMC, so it needs -Dsapo").step);
    const sapo = b.lazyImport(build_file, "sapo") orelse return;
    const dependency = b.lazyDependency("sapo", .{}) orelse return;
    for (proof_files) |file| {
        step.dependOn(&sapo.add_proofs(b, dependency, .{
            .root_source_file = b.path(file),
            .imports = &.{.{ .name = "stdx", .module = stdx }},
            .memory_mib = memory_mib,
        }).step);
    }
}
