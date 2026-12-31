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
const cognitive_complexity = @import("lint/cognitive_complexity.zig");
const diagnostic = @import("lint/diagnostic.zig");
const evaluator = @import("run/evaluator.zig");
const failure = @import("run/failure.zig");
const message = @import("run/message.zig");
const stack_trace = @import("run/stack_trace.zig");
const token = @import("syntax/token.zig");
const tokenizer = @import("syntax/tokenizer.zig");

/// One interpreter with its memory. A program starts here.
pub const Evaluator = evaluator.Evaluator;
pub const Error = evaluator.Error;
pub const Options = evaluator.Options;
pub const Dialect = evaluator.Dialect;
pub const Loader = evaluator.Loader;
pub const Printer = evaluator.Printer;
/// A file that has run. `get` returns the value of a global variable.
pub const Module = code.Module;
pub const Failure = failure.Failure;
pub const Position = failure.Position;
pub const TypeError = failure.TypeError;
pub const Call = failure.Call;
/// The function, the parameter and the other parts of a message: the result of `Failure.parts` and `TypeError.parts`.
pub const MessageParts = message.MessageParts;
/// A step from a call to a value in one of its arguments, for `Evaluator.fail_argument`.
pub const PathStep = message.PathStep;
/// Splits any source into tokens, also one with syntax errors.
pub const Tokenizer = tokenizer.Tokenizer;
pub const Token = token.Token;
pub const TokenKind = token.Kind;
/// A part of a source, such as the wrong value of a failure.
pub const Range = token.Range;
/// A function and its score: the result of `Evaluator.measure_cognitive_complexity`.
pub const FunctionComplexity = cognitive_complexity.FunctionComplexity;
/// A probable mistake in a file: the result of `Evaluator.lint_source`.
pub const Diagnostic = diagnostic.Diagnostic;
/// The calls that had not returned at one moment of a run: the result of `Evaluator.capture_trace`.
pub const StackTrace = stack_trace.StackTrace;
/// What a function of the host gets from its caller. `bind` and `expect` check it.
pub const Arguments = arguments.Arguments;

/// A Starlark value: one word, which holds a small integer, a constant, or a pointer to an object.
pub const Value = @import("value/value.zig").Value;
/// The types of the objects. A host makes its own functions with `Builtin`, and its own values with `Native`.
pub const object = @import("value/object.zig");
/// Makes and reads integers of any size, such as with `from_i64` and `to_i64`.
pub const integer = @import("value/integer.zig");
/// Makes and changes lists.
pub const list = @import("value/list.zig");
/// Finds, adds and changes the entries of a dict or a set, through its `table`.
pub const keys = @import("value/keys.zig");
/// The function `struct`, for `Evaluator.define`.
pub const struct_constructor = @import("builtin/structures.zig").constructor;
/// Makes the module `math`, for `Evaluator.define`.
pub const create_math = @import("builtin/math_module.zig").create;
/// Makes the module `regex`, for `Evaluator.define`.
pub const create_regex = @import("builtin/regex_module.zig").create;
/// What `regex.search` returns. `Evaluator.define_type` lets annotations name it, as `Match`.
pub const RegexMatch = @import("builtin/regex_module.zig").Match;
/// Makes a module with functions of the host, for `Evaluator.define`.
pub const create_module = @import("host/function_module.zig").create_module;
/// Makes a struct from Zig.
pub const create_struct = @import("builtin/structures.zig").create;
/// Goes through the elements of a list, a dict or another iterable value.
pub const Iterator = @import("value/iteration.zig").Iterator;
/// A dict in the parameters of a function for `Evaluator.define_function`.
pub const Dict = @import("host/reflection.zig").Dict;
/// Stands for something of the host that a file can pass on but not read, such as a resource that does not exist yet, or
/// a secret.
pub const Handle = @import("host/reflection.zig").Handle;
/// The memory of the values, `Evaluator.heap`. It makes strings, tuples, floats and other objects.
pub const Heap = @import("value/heap.zig").Heap;
pub const limits = @import("limits.zig");

test {
    std.testing.refAllDecls(@This());
    _ = @import("builtin/methods.zig");
    _ = @import("builtin/signatures.zig");
    _ = @import("check/value_type.zig");
    _ = @import("types/operations.zig");
    _ = @import("types/relations.zig");
    _ = @import("types/type.zig");
    _ = @import("builtin/universal.zig");
    _ = @import("format/comments.zig");
    _ = @import("host/reflection.zig");
    _ = @import("run/spelling.zig");
    _ = @import("run/source_excerpt.zig");
    _ = @import("run/type_errors.zig");
    _ = @import("syntax/byte_search.zig");
    _ = @import("syntax/scanner.zig");
    _ = @import("syntax/tokenizer.zig");
    _ = @import("syntax/parser.zig");
    _ = @import("syntax/literal.zig");
    _ = @import("syntax/stack.zig");
    _ = @import("value/characters.zig");
    _ = @import("value/float_text.zig");
    _ = @import("value/letters.zig");
    _ = @import("value/range.zig");
    _ = @import("value/table.zig");
    _ = @import("value/text_builder.zig");
}
