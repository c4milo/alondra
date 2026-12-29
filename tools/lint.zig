//! The rules of this project that a linter can check. The rules are pepegrillo's, and this file holds their
//! configuration. `zig build lint` runs them.
const std = @import("std");
const pepegrillo = @import("pepegrillo");
const lint = pepegrillo.lint;
const rules = lint.rules;

const library: lint.Scope = .{
    .extensions = &.{".zig"},
    .include_directories = &.{"src"},
    .exclude_directories = &.{"examples"},
};

const our_code: lint.Scope = .{
    .extensions = &.{".zig"},
    .include_directories = &.{ "bench", "build", "command", "examples", "src", "test", "tools" },
};

const heap_names = [_][]const u8{"std.heap"};
const io_names = [_][]const u8{ "std.posix", "std.fs", "std.Io.net", "std.Io.File", "std.Io.Dir", "std.process" };
const thread_names = [_][]const u8{
    "std.Thread",   "std.atomic.Mutex", "std.Io.Threaded", "std.Io.Group",     "std.Io.Select", "std.Io.Queue",
    "std.Io.Mutex", "std.Io.Condition", "std.Io.RwLock",   "std.Io.Semaphore", "std.Io.Event",
};
const clock_names = [_][]const u8{ "std.time", "std.Random" };

// A name that Zig moved would make its entry check nothing, so the build stops here.
comptime {
    lint.assert_all_resolve(std, "std", &(heap_names ++ io_names ++ thread_names ++ clock_names));
}

const heap = rules.forbidden_references.Rule(.{
    .name = "heap",
    .scope = library,
    .prefixes = &heap_names,
    .reason = "the caller gives `init` its allocator, and nothing else allocates",
});

const io = rules.forbidden_references.Rule(.{
    .name = "io",
    .scope = library,
    .prefixes = &(io_names ++ thread_names),
    .reason = "the library does no I/O, starts no thread and waits for none",
});

const determinism = rules.forbidden_references.Rule(.{
    .name = "determinism",
    .scope = library,
    .prefixes = &clock_names,
    .reason = "the caller gives the time and the seed",
});

const unbounded_loop = rules.unbounded_loop.Rule(.{
    .scope = library,
    .forever = .unless_bounded_break,
    .length_read = false,
    .bound = .{ .segments = &.{"limits"}, .last_segment_suffixes = &.{"_max"} },
    .length_reader_names = &.{},
    .messages = .{
        .forever_without_break = "while (true) has no break, so nothing ends the loop",
        .forever_without_bound = "while (true) breaks on no named limit",
        .length_read = "",
    },
});

const file_length = rules.file_length.Rule(.{
    .scope = our_code,
    .lines_max = 500,
    .message_suffix = "; split the file",
});

const markdown = rules.markdown.Rule(.{
    .scope = .{ .extensions = &.{".md"} },
    .pseudo_list_item = true,
    .pseudo_list_letters = .any,
    .pseudo_list_column = .first,
    .fence_language = true,
    .table_columns = true,
    .trailing_whitespace = true,
    .messages = .{
        .pseudo_list_item = "bare \"{[marker]s}\" folds into the paragraph above on GitHub",
        .fence_language = "fenced code block opened with no language",
        .table_columns = "table row holds {[columns]d} columns; its header holds {[header_columns]d}",
        .trailing_whitespace = "trailing whitespace",
    },
});

/// A name uses the term that programmers already know. The rule holds the made-up words to refuse.
const standard_terms = rules.standard_terms.Rule(.{ .scope = .{ .extensions = &.{".zig"} } });

/// The scope leaves out `src/limits.zig`, which gives the limits their names, and the proofs. It also leaves out the
/// directories where most numbers are code points, ASCII bytes, number bases, bit widths and coefficients.
const magic_numbers = rules.magic_numbers.Rule(.{
    .scope = .{
        .extensions = &.{".zig"},
        .include_directories = &.{"src"},
        .exclude_directories = &.{ "examples", "src/builtin", "src/math", "src/syntax", "src/value" },
        .exclude_paths = &.{"src/limits.zig"},
        .exclude_basename_suffixes = &.{"_proofs.zig"},
    },
    // A small count, such as the words of a call or the half of a limit, needs no name.
    .literal_max = 4,
});

const global_state = rules.global_state.Rule(.{
    .scope = .{
        .extensions = &.{".zig"},
        .include_directories = &.{"src"},
        .exclude_directories = &.{"examples"},
        // Nothing writes to its one variable, which hides a handler from LLVM.
        .exclude_paths = &.{"src/run/dispatch.zig"},
    },
});

const defer_order = rules.defer_order.Rule(.{ .scope = our_code });
const slow_std = rules.slow_std.Rule(.{ .scope = our_code });

pub fn main(init: std.process.Init) !void {
    return lint.Linter(.{
        heap,
        io,
        determinism,
        unbounded_loop,
        file_length,
        markdown,
        standard_terms,
        magic_numbers,
        global_state,
        defer_order,
        slow_std,
    }).main(init);
}
