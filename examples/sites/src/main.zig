//! Reads `sites.star` and prints the sites that it declares.
const std = @import("std");
const alondra = @import("alondra");

const source_bytes_max = 1 << 20;

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, "sites.star", gpa, .limited(source_bytes_max));
    defer gpa.free(source);

    var evaluator: alondra.Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 16 << 20 });
    defer evaluator.deinit(gpa);
    try evaluator.define("struct", alondra.struct_constructor());

    const module = evaluator.evaluate("sites.star", source) catch {
        std.debug.print("{f}", .{evaluator.failure});
        return error.InvalidConfiguration;
    };
    try print_sites(&evaluator, module);
}

fn print_sites(evaluator: *alondra.Evaluator, module: *alondra.Module) !void {
    const sites = module.get("sites") orelse return error.MissingSites;
    var iterator: alondra.Iterator = try .init(evaluator, sites, "sites");
    defer iterator.end();
    while (try iterator.next()) |site| {
        const name = try evaluator.attribute(site, "name");
        const copies = try evaluator.attribute(site, "copies");
        std.debug.print("{s} runs {d} times\n", .{
            name.text() orelse return error.InvalidName,
            copies.to_i64() orelse return error.InvalidCopies,
        });
    }
}
