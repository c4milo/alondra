//! Counts the steps of an operation that goes through the entries of a dict or a set. `keys.zig` counts those of a
//! lookup or an insertion.
const evaluator_module = @import("../run/evaluator.zig");
const table_module = @import("table.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Table = table_module.Table;

/// The removed entries that count as one step. To pass one takes far less time than to read an element.
const step_removed = 8;

/// Counts every entry of the table: a step for each one in use, and the removed ones.
pub fn spend_entries(evaluator: *Evaluator, table: *const Table) Error!void {
    try evaluator.spend(table.count);
    try spend_removed(evaluator, table.len - table.count);
}

/// Counts the removed entries that an operation passes.
pub inline fn spend_removed(evaluator: *Evaluator, removed: usize) Error!void {
    if (removed >= step_removed) try evaluator.spend(removed / step_removed);
}
