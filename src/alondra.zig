//! alondra: an interpreter of Starlark, for programs that let their users write configuration as code.
//!
//! ```zig
//! var evaluator: alondra.Evaluator = undefined;
//! try evaluator.init(gpa, .{});
//! defer evaluator.deinit(gpa);
//! const module = evaluator.evaluate("site.star", source) catch {
//!     std.debug.print("{f}", .{evaluator.failure});
//!     return error.InvalidConfiguration;
//! };
//! const answer = module.get("answer").?.small();
//! ```
const std = @import("std");
const arguments = @import("run/arguments.zig");
const code = @import("compile/code.zig");
const evaluator = @import("run/evaluator.zig");
const failure = @import("run/failure.zig");

pub const Evaluator = evaluator.Evaluator;
pub const Error = evaluator.Error;
pub const Options = evaluator.Options;
pub const Dialect = evaluator.Dialect;
pub const Loader = evaluator.Loader;
pub const Printer = evaluator.Printer;
pub const Module = code.Module;
pub const Failure = failure.Failure;
pub const Position = failure.Position;
pub const Arguments = arguments.Arguments;

/// The values of Starlark: one word, and the objects that it can point to.
pub const Value = @import("value/value.zig").Value;
pub const object = @import("value/object.zig");
pub const integer = @import("value/integer.zig");
pub const list = @import("value/list.zig");
pub const keys = @import("value/keys.zig");
/// `struct`, for a host that wants to give it to its files.
pub const struct_constructor = @import("builtin/structures.zig").constructor;
pub const create_struct = @import("builtin/structures.zig").create;
pub const Iterator = @import("value/iteration.zig").Iterator;
pub const Heap = @import("value/heap.zig").Heap;
pub const limits = @import("limits.zig");

test {
    std.testing.refAllDecls(@This());
    _ = @import("builtin/methods.zig");
    _ = @import("builtin/universal.zig");
    _ = @import("run/spelling.zig");
    _ = @import("syntax/scanner.zig");
    _ = @import("syntax/parser.zig");
    _ = @import("syntax/literal.zig");
    _ = @import("syntax/pile.zig");
    _ = @import("value/characters.zig");
    _ = @import("value/float_text.zig");
    _ = @import("value/letters.zig");
    _ = @import("value/range.zig");
    _ = @import("value/table.zig");
    _ = @import("value/text_builder.zig");
}
