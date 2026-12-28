//! The methods of a bytes value.
const arguments_module = @import("../run/arguments.zig");
const evaluator_module = @import("../run/evaluator.zig");
const object = @import("../value/object.zig");
const value_module = @import("../value/value.zig");

const Arguments = arguments_module.Arguments;
const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Value = value_module.Value;

pub const methods = struct {
    /// The bytes as integers.
    pub fn elems(evaluator: *Evaluator, arguments: *const Arguments) Error!Value {
        try arguments.expect(evaluator, 0, 0);
        const view = try evaluator.heap.create(object.StringView, 0, .{
            .unit = .byte,
            .is_ordinal = true,
            .len = arguments.receiver.cast(object.Bytes).len,
            .source = arguments.receiver,
        });
        return .from_object(view);
    }
};
