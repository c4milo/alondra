//! Tests of a module with many types. Zig must have the time to compile it, and the checker must know each function.
const std = @import("std");
const alondra = @import("alondra");

const Dict = alondra.Dict;
/// A type of many parts. Together, the types of the module have more than the checker follows in a struct that it
/// inferred.
const Nested = Dict([]const u8, Dict([]const u8, Dict([]const u8, Dict([]const u8, []const []const u8))));

const large = struct {
    pub const Setting00 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting01 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting02 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting03 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting04 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting05 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting06 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting07 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting08 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting09 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting10 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting11 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting12 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting13 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting14 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting15 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting16 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting17 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting18 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting19 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting20 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting21 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting22 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting23 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting24 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting25 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting26 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting27 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting28 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting29 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting30 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting31 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting32 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting33 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting34 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting35 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting36 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting37 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting38 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting39 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting40 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting41 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting42 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting43 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting44 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting45 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting46 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting47 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting48 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting49 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting50 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting51 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting52 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting53 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting54 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting55 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting56 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting57 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting58 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
    pub const Setting59 = struct {
        value: ?Nested = null,
        pub const starlark_module = "large";
    };
};

const types = blk: {
    const declarations = std.meta.declarations(large);
    var made: [declarations.len]type = undefined;
    for (&made, declarations) |*Setting, declaration| Setting.* = @field(large, declaration.name);
    const known = made;
    break :blk known;
};

test "the checker knows every function of a large module" {
    var evaluator: alondra.Evaluator = undefined;
    try evaluator.init(std.testing.allocator, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = .required } });
    defer evaluator.deinit(std.testing.allocator);
    try evaluator.define_module("large", types);
    // The checker stops the file before `fail` can run.
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", "fail(\"ran\")\nlarge.Setting59(value = 1)\n"));
    try std.testing.expectEqualStrings("Setting59: for parameter value: got int, want dict[str, dict[str, dict[str, dict[str, list[str]]]]] | None", evaluator.failure.message());
}
