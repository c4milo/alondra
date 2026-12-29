//! Stack traces: the calls that have not returned, which a host can keep and show after the run.
const std = @import("std");
const code_module = @import("../compile/code.zig");
const dispatch = @import("dispatch.zig");
const evaluator_module = @import("evaluator.zig");
const failure = @import("failure.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;

/// The calls that had not returned when `Evaluator.capture_trace` ran. It stays valid until `reset` or `deinit`.
pub const StackTrace = struct {
    entries: []const Entry = &.{},

    /// It has an offset and not a line, because the search for a line reads the source, and most traces are never
    /// shown.
    const Entry = struct { code: *const code_module.Code, offset: u32 };

    pub fn len(trace: StackTrace) usize {
        return trace.entries.len;
    }

    /// One of the calls. The innermost is at zero. This reads the source up to the position, to count its lines.
    pub fn call(trace: StackTrace, index: usize) failure.Call {
        const entry = trace.entries[index];
        const module = entry.code.module;
        return .{ .function = entry.code.name.text(), .position = .find(module.name, module.source, entry.offset) };
    }
};

pub fn capture(evaluator: *Evaluator) Error!StackTrace {
    const depth = evaluator.frame - evaluator.frames.ptr;
    try evaluator.spend(depth);
    const entries = try evaluator.heap.allocate_array(StackTrace.Entry, depth);
    var ip = evaluator.ip;
    var reentries = evaluator.reentries;
    for (entries, 0..) |*entry, distance| {
        const frame = &(evaluator.frame - distance)[0];
        entry.* = .{ .code = frame.code, .offset = frame.code.position_of(ip) };
        if (frame.ip != &dispatch.halt_code) {
            // The `ip` of the caller is the instruction after its call.
            ip = frame.ip - 1;
        } else if (reentries > 0) {
            // Zig made this call, so the frame has no `ip` of a caller. When the host made it outside a run, the loop
            // ends here.
            reentries -= 1;
            ip = evaluator.reentry_ips[reentries];
        } else std.debug.assert(distance == depth - 1);
    }
    return .{ .entries = entries };
}
