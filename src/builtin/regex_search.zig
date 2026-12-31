//! Finds the matches of a pattern in a text, for the module `regex`.
//!
//! One search reads each byte once, and does a bounded amount of work for each byte and each instruction of the pattern.
//! It counts the bytes times the instructions, also when it tries fewer. It gives the text to the matcher of stdx in
//! pieces, and counts the steps after each one, so that `steps_max` and `cancel` can stop it.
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

/// The instructions tried that count as one step. In the slowest search that we measured on an Apple M5 Pro, one step
/// took 170 ns: `(?:a?a?a?a?a?a?a?a?a?a?a?a?a?a?){1000}$` after 50 groups.
const step_work = 8;
/// The groups whose copy takes about as long as one instruction, from the same measurements. The matcher copies the
/// offsets of all groups for each instruction.
const groups_per_instruction = 16;

/// Goes through the matches of a text, from the first to the last. The memory of the matcher is scratch, so the caller
/// releases it.
pub const Matches = struct {
    evaluator: *Evaluator,
    pattern: *const Pattern,
    matcher: Matcher,
    text: []const u8,
    /// The instructions that count for one byte.
    work_per_byte: usize,
    /// Where the next search starts. Past the end of the text, there is no other match.
    position: usize = 0,

    /// With the captures `.span`, `group` knows only group 0, and a search takes fewer steps.
    pub fn init(evaluator: *Evaluator, pattern: *const Pattern, text: []const u8, captures: Captures) Error!Matches {
        const slots = Matcher.slots_of(&pattern.program, captures);
        const groups = if (captures == .groups) pattern.group_count() else 0;
        const memory = try evaluator.heap.allocate_scratch(u64, Matcher.memory_len(pattern.program.forward_len, slots));
        var matches: Matches = .{
            .evaluator = evaluator,
            .pattern = pattern,
            .matcher = undefined,
            .text = text,
            // A node is an instruction with all of its ranges, which the matcher tries as one.
            .work_per_byte = pattern.program.forward_nodes * (groups_per_instruction + groups) / groups_per_instruction,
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
        const piece_len = @max(1, limits.regex_work_max / matches.work_per_byte);
        matches.matcher.start(if (from == 0) null else matches.text[from - 1], from);
        var rest = matches.text[from..];
        while (rest.len > piece_len) {
            const step = try matches.search_piece(rest[0..piece_len], .more);
            if (step.status != .needs_input) return step.status == .match;
            rest = rest[step.consumed..];
        }
        const step = try matches.search_piece(rest, .last);
        std.debug.assert(step.status != .needs_input);
        return step.status == .match;
    }

    fn search_piece(matches: *Matches, bytes: []const u8, piece: stdx.regex.Piece) Error!stdx.regex.Step {
        const step = matches.matcher.search(bytes, piece);
        // The matcher also tries instructions before the first byte.
        try matches.evaluator.spend(1 + (step.consumed + 1) * matches.work_per_byte / step_work);
        return step;
    }
};
