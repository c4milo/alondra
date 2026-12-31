//! Finds the matches of a pattern in a text, for the module `regex`.
//!
//! One search reads each byte once, and does a bounded amount of work for each byte and each instruction of the pattern.
//! It gives the text to the matcher of stdx in pieces, and counts the work of the matcher after each one, so that
//! `steps_max` and `cancel` can stop it.
const std = @import("std");
const stdx = @import("stdx");
const evaluator_module = @import("../run/evaluator.zig");
const limits = @import("../limits.zig");
const pattern_module = @import("regex_pattern.zig");

const Error = evaluator_module.Error;
const Evaluator = evaluator_module.Evaluator;
const Captures = stdx.regex.Captures;
const Matcher = stdx.regex.Matcher;
const Pattern = pattern_module.Pattern;
/// A part of the text. The offsets count bytes, as an index of a string does.
const Span = stdx.regex.Span;

/// The instructions of a pattern that count as one step at the start of a search function. `Matcher.init` clears eight
/// bytes for each one, which `Matcher.work` does not count.
const step_cleared_instructions = 512;

/// Goes through the matches of a text, from the first to the last. The memory of the matcher is scratch, so the caller
/// releases it.
pub const Matches = struct {
    evaluator: *Evaluator,
    pattern: *const Pattern,
    matcher: Matcher,
    text: []const u8,
    /// The bytes that the matcher takes before it counts its steps.
    piece_len: usize,
    /// Where the next search starts. Past the end of the text, there is no other match.
    position: usize = 0,

    /// With the captures `.span`, `group` knows only group 0, and a search takes fewer steps.
    pub fn init(evaluator: *Evaluator, pattern: *const Pattern, text: []const u8, captures: Captures) Error!Matches {
        try evaluator.spend(pattern.program.forward_len / step_cleared_instructions);
        const slots = Matcher.slots_of(&pattern.program, captures);
        const memory = try evaluator.heap.allocate_scratch(u64, Matcher.memory_len(pattern.program.forward_len, slots));
        var matches: Matches = .{
            .evaluator = evaluator,
            .pattern = pattern,
            .matcher = undefined,
            .text = text,
            .piece_len = @max(1, limits.regex_work_max / work_per_byte_max(&pattern.program, slots)),
        };
        matches.matcher.init(&pattern.program, .{ .captures = captures }, memory);
        return matches;
    }

    /// The next match, or null after the last one. An empty match can touch the match before it, as in Python.
    pub fn next(matches: *Matches) Error!?Span {
        if (matches.position > matches.text.len) return null;
        if (!try matches.search()) {
            matches.position = matches.text.len + 1;
            return null;
        }
        const span = matches.group(0).?;
        std.debug.assert(span.start >= matches.position);
        // No match starts inside a character, so one byte is far enough after an empty match.
        matches.position = if (span.start == span.end) span.end + 1 else span.end;
        return span;
    }

    /// What the group matched in the last match, or null when it took no part in it.
    pub fn group(matches: *const Matches, index: u32) ?Span {
        return matches.matcher.group(index);
    }

    /// Whether there is a match that starts at `position` or later.
    fn search(matches: *Matches) Error!bool {
        const from = matches.position;
        matches.matcher.start(if (from == 0) null else matches.text[from - 1], from);
        var rest = matches.text[from..];
        while (rest.len > matches.piece_len) {
            const step = try matches.search_piece(rest[0..matches.piece_len], .more);
            if (step.status != .needs_input) return step.status == .match;
            rest = rest[step.consumed..];
        }
        const step = try matches.search_piece(rest, .last);
        std.debug.assert(step.status != .needs_input);
        return step.status == .match;
    }

    fn search_piece(matches: *Matches, bytes: []const u8, piece: stdx.regex.Piece) Error!stdx.regex.Step {
        const work_before = matches.matcher.work;
        const step = matches.matcher.search(bytes, piece);
        try pattern_module.spend_work(matches.evaluator, matches.matcher.work - work_before);
        return step;
    }
};

/// The most that one byte adds to `Matcher.work`, whose documentation gives this bound.
fn work_per_byte_max(program: *const stdx.regex.Program, slots: u32) usize {
    const nodes: usize = program.forward_nodes;
    return 4 * nodes + 1 + (nodes + 1) * (slots / 8);
}
