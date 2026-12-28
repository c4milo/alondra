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
        try show_failure(init, &evaluator.failure);
        std.process.exit(1);
    };
    try print_sites(&evaluator, module);
}

/// Colors the failure when standard error is a terminal and the user did not turn colors off.
fn show_failure(init: std.process.Init, failure: *const alondra.Failure) !void {
    const file: std.Io.File = .stderr();
    var buffer: [1024]u8 = undefined;
    var stderr = file.writer(init.io, &buffer);
    const environment = init.environ_map;
    const mode: std.Io.Terminal.Mode = try .detect(init.io, file, environment.contains("NO_COLOR"), environment.contains("CLICOLOR_FORCE"));
    try failure.render(.{ .writer = &stderr.interface, .mode = mode });
    try stderr.interface.flush();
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
