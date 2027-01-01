//! Tests of the module `regex`: the functions, the errors, the limits, and what the type checker knows.
const std = @import("std");
const alondra = @import("alondra");

const Evaluator = alondra.Evaluator;
const gpa = std.testing.allocator;

fn define(evaluator: *Evaluator) !void {
    try evaluator.define("regex", try alondra.create_regex(evaluator));
    try evaluator.define_type(alondra.RegexMatch);
}

/// The value of `x` after the run, or the message of the failure.
fn evaluate(evaluator: *Evaluator, source: []const u8) ![]const u8 {
    evaluator.reset();
    try define(evaluator);
    const module = evaluator.evaluate("test.star", source) catch return evaluator.failure.message();
    return evaluator.representation_of(module.get("x").?);
}

fn expect_values(cases: []const [2][]const u8) !void {
    var evaluator: Evaluator = undefined;
    // Without the type checker, a wrong argument reaches the function.
    try evaluator.init(gpa, .{ .heap_bytes = 8 << 20, .dialect = .{ .types = .none } });
    defer evaluator.deinit(gpa);
    for (cases) |case| {
        var source: [1024]u8 = undefined;
        const found = try evaluate(&evaluator, try std.fmt.bufPrint(&source, "x = {s}\n", .{case[0]}));
        std.testing.expectEqualStrings(case[1], found) catch |err| {
            std.debug.print("in {s}\n", .{case[0]});
            return err;
        };
    }
}

test "search finds the first match" {
    try expect_values(&.{
        .{ "regex.search(r'\\d+', 'web-12-34').text", "\"12\"" },
        .{ "regex.search(r'\\d+', 'web')", "None" },
        .{ "bool(regex.search('', ''))", "True" },
        .{ "regex.search('', 'ab').end", "0" },
        .{ "regex.search('b*', 'abb').text", "\"\"" },
        // Of two branches that match at one place, the first wins, also when the second is longer.
        .{ "regex.search('a|ab', 'ab').text", "\"a\"" },
        .{ "regex.search('a+?', 'aaa').text", "\"a\"" },
        .{ "regex.search('b', 'abab')", "Match(end = 2, groups = [\"b\"], named = {}, start = 1, text = \"b\")" },
    });
}

test "a match has its groups by number and by name" {
    try expect_values(&.{
        .{ "regex.search(r'(\\w+)-(\\d+)', 'web-12').groups", "[\"web-12\", \"web\", \"12\"]" },
        .{ "regex.search('(a)|(b)', 'b').groups", "[\"b\", None, \"b\"]" },
        .{ "regex.search('(a*)b', 'b').groups", "[\"b\", \"\"]" },
        .{ "regex.search('(?:a|b)+', 'ab').groups", "[\"ab\"]" },
        .{ "regex.search(r'(?P<name>\\w+)-(?<zone>\\w+)', 'web-a').named", "{\"name\": \"web\", \"zone\": \"a\"}" },
        .{ "regex.search('(?P<a>a)|(?P<b>b)', 'b').named", "{\"a\": None, \"b\": \"b\"}" },
        .{ "regex.search('(x)(?P<y>y)', 'xy').named['y']", "\"y\"" },
        // A group in a repeat has its last text.
        .{ "regex.search('(a|b)+', 'ab').groups[1]", "\"b\"" },
    });
}

test "anchors and flags" {
    try expect_values(&.{
        .{ "regex.search('^b', 'a\\nb')", "None" },
        .{ "regex.search('(?m)^b$', 'a\\nb\\nc').start", "2" },
        .{ "regex.search('a$', 'a\\n')", "None" },
        .{ "regex.search(r'\\Aab\\z', 'ab').text", "\"ab\"" },
        .{ "[m.start for m in regex.search_all('^a', 'aaa')]", "[0]" },
        .{ "[m.text for m in regex.search_all(r'\\b\\w', 'ab cd')]", "[\"a\", \"c\"]" },
        .{ "regex.search('(?i)WEB', 'a web').text", "\"web\"" },
        .{ "regex.search('a(?i:B)c', 'abc').text", "\"abc\"" },
        .{ "regex.search('a(?i:B)c', 'aBC')", "None" },
        .{ "regex.search('a.b', 'a\\nb')", "None" },
        .{ "regex.search('(?s)a.b', 'a\\nb').end", "3" },
    });
}

test "search_all finds every match" {
    try expect_values(&.{
        .{ "[m.text for m in regex.search_all('[a-z]+', 'ab 1 cd')]", "[\"ab\", \"cd\"]" },
        .{ "regex.search_all('x', 'ab')", "[]" },
        .{ "[(m.start, m.end) for m in regex.search_all('', 'ab')]", "[(0, 0), (1, 1), (2, 2)]" },
        // An empty match can touch the match before it, as in Python.
        .{ "[(m.start, m.end) for m in regex.search_all('x*', 'axb')]", "[(0, 0), (1, 2), (2, 2), (3, 3)]" },
        // After an empty match, the search goes on at the next character. Python tries this one again.
        .{ "[m.text for m in regex.search_all('a*?', 'aa')]", "[\"\", \"\", \"\"]" },
        .{ "[m.text for m in regex.search_all('aa', 'aaaaa')]", "[\"aa\", \"aa\"]" },
    });
}

test "sub replaces every match" {
    try expect_values(&.{
        .{ "regex.sub(r'\\s+', ' ', 'a  b\\t c')", "\"a b c\"" },
        .{ "regex.sub('x', 'y', 'ab')", "\"ab\"" },
        .{ "regex.sub('x*', '-', 'abxd')", "\"-a-b--d-\"" },
        .{ "regex.sub('', '-', '')", "\"-\"" },
        .{ "regex.sub(r'(\\w+)@(\\w+)', r'\\2: \\1', 'ana@web, bo@db')", "\"web: ana, db: bo\"" },
        .{ "regex.sub('(?P<a>a)', r'[\\g<a>\\g<1>0\\g<0>]', 'ab')", "\"[aa0a]b\"" },
        .{ "regex.sub('a', r'\\\\1', 'a')", "\"\\\\1\"" },
        .{ "regex.sub('(a)|b', r'[\\1]', 'ab')", "\"[a][]\"" },
        .{ "regex.sub('(?P<a>a)(b)', '-', 'abc')", "\"-c\"" },
        // A number is always the number of a group, also when a group has it as a name.
        .{ "regex.sub('(?P<2>a)(b)', r'\\2', 'ab')", "\"b\"" },
        .{ "regex.sub('a', '$0', 'a')", "\"$0\"" },
        .{ "regex.sub('(((((((((((k)))))))))))', r'<\\11>', 'k')", "\"<k>\"" },
    });
}

test "split cuts the text at each match" {
    try expect_values(&.{
        .{ "regex.split(r',\\s*', 'a, b,c')", "[\"a\", \"b\", \"c\"]" },
        .{ "regex.split(',', '')", "[\"\"]" },
        .{ "regex.split(',', ',a,')", "[\"\", \"a\", \"\"]" },
        .{ "regex.split('', 'ab')", "[\"\", \"a\", \"b\", \"\"]" },
        .{ "regex.split('x*', 'axbc')", "[\"\", \"a\", \"\", \"b\", \"c\", \"\"]" },
        .{ "regex.split('(?:,|;)', 'a;b')", "[\"a\", \"b\"]" },
        .{ "regex.split('(,)', 'a,b')", "split: the pattern has a group: write \"(?:\" in place of \"(\" or \"(?P<name>\"" },
    });
}

test "an offset counts bytes, and a match holds whole characters" {
    try expect_values(&.{
        // "é" has two bytes in UTF-8.
        .{ "(regex.search('b', 'éb').start, len('é'))", "(2, 2)" },
        .{ "[t[m.start:m.end] == m.text for t in ['aéb→c'] for m in regex.search_all('.', t)]", "[True, True, True, True, True]" },
        .{ "[m.start for m in regex.search_all('', 'é→')]", "[0, 2, 5]" },
        .{ "regex.search('[é→]+', 'a→é').text", "\"→é\"" },
        .{ "regex.search('(?i)É', 'é').text", "\"é\"" },
        .{ "regex.search(r'\\p{Greek}+', 'ab λμ').text", "\"λμ\"" },
        // `\\w` and `\\d` have ASCII characters alone.
        .{ "regex.search(r'\\w+', 'éa').text", "\"a\"" },
        .{ "regex.sub('→', 'é', '→a→')", "\"éaé\"" },
        .{ "regex.split('é', 'aéb')", "[\"a\", \"b\"]" },
        // An escape with three digits is a character, and `\\\\` starts no other escape.
        .{ "regex.search(r'\\101\\\\10', 'A\\\\10').end", "4" },
        // Inside brackets, an escape with two digits is a character too.
        .{ "regex.search(r'[\\11\\12]+', 'a\\t\\n').start", "1" },
        .{ "regex.search(r'[]\\10]+', 'a]\\x08').end", "3" },
        .{ "regex.search(r'[^]\\10]+', ']a').start", "1" },
        .{ "regex.search(r'[[:digit:]\\]\\10]+', 'a1]\\x08').end", "4" },
        // A slice can cut a character. `.` does not match what is left of it.
        .{ "regex.search('.', 'é'[1:])", "None" },
        .{ "regex.search('.b', 'é'[1:] + 'ab').start", "1" },
    });
}

test "a wrong pattern fails with what is wrong" {
    try expect_values(&.{
        .{ "regex.search('a(?=b)', '')", "search: at byte 1: a lookahead or a lookbehind, such as \"(?=a)\" or \"(?<!a)\", is not supported in the pattern \"a(?=b)\"" },
        .{ "regex.search('(?<!a)b', '')", "search: at byte 0: a lookahead or a lookbehind, such as \"(?=a)\" or \"(?<!a)\", is not supported in the pattern \"(?<!a)b\"" },
        .{ "regex.sub(r'(a)\\1', '', '')", "sub: at byte 3: a backreference, such as \"\\1\" or \"(?P=name)\", is not supported in the pattern \"(a)\\\\1\"" },
        .{ "regex.split('(?P<a>a)(?P=a)', '')", "split: at byte 8: a backreference, such as \"\\1\" or \"(?P=name)\", is not supported in the pattern \"(?P<a>a)(?P=a)\"" },
        .{ "regex.search(r'(a)\\10', '')", "search: at byte 3: a backreference, such as \"\\10\", is not supported (write a character in a form such as \"\\x08\") in the pattern \"(a)\\\\10\"" },
        .{ "regex.search(r'(a)\\\\\\118', '')", "search: at byte 5: a backreference, such as \"\\10\", is not supported (write a character in a form such as \"\\x08\") in the pattern \"(a)\\\\\\\\\\\\118\"" },
        .{ "regex.search(r'[]a]\\10', '')", "search: at byte 4: a backreference, such as \"\\10\", is not supported (write a character in a form such as \"\\x08\") in the pattern \"[]a]\\\\10\"" },
        .{ "regex.search('(?P<a', '')", "search: at byte 4: a group needs a name of ASCII letters, digits and \"_\", and a \">\" after it, in the pattern \"(?P<a\"" },
        .{ "regex.search('[[:foo:]]', '')", "search: at byte 1: a \"[\" inside brackets needs a \"\\\" before it, or a known class after it, such as \"[:alpha:]\", in the pattern \"[[:foo:]]\"" },
        .{ "regex.search_all('é(', '')", "search_all: at byte 2: a \"(\" has no \")\" in the pattern \"é(\"" },
        .{ "regex.search('a)', '')", "search: at byte 1: a \")\" closes no group in the pattern \"a)\"" },
        .{ "regex.search('[a', '')", "search: at byte 0: a \"[\" has no \"]\" in the pattern \"[a\"" },
        .{ "regex.search('[a[b]', '')", "search: at byte 2: a \"[\" inside brackets needs a \"\\\" before it, or a known class after it, such as \"[:alpha:]\", in the pattern \"[a[b]\"" },
        .{ "regex.search('[b-a]', '')", "search: at byte 1: a range inside brackets needs a lower and then a higher character, as in \"a-z\", in the pattern \"[b-a]\"" },
        .{ "regex.search('*a', '')", "search: at byte 0: a repeat has nothing to repeat in the pattern \"*a\"" },
        .{ "regex.search('a*+', '')", "search: at byte 2: a repeat follows another repeat, as in \"a**\" or \"a*+\", in the pattern \"a*+\"" },
        .{ "regex.search('a{2', '')", "search: at byte 1: a \"{\" needs a \"\\\" before it, or a valid repeat after it, such as \"{2}\" or \"{2,5}\", in the pattern \"a{2\"" },
        .{ "regex.search(r'a\\Z', '')", "search: at byte 1: a \"\\\" starts no valid escape, such as \"\\d\", \"\\.\" or \"\\\\\", in the pattern \"a\\\\Z\"" },
        .{ "regex.search(r'\\x{110000}', '')", "search: at byte 0: a \"\\x\" names no Unicode character in the pattern \"\\\\x{110000}\"" },
        .{ "regex.search(r'\\p{No}\\p{Nope}', '')", "search: at byte 6: a \"\\p\" names no property of Unicode in the pattern \"\\\\p{No}\\\\p{Nope}\"" },
        .{ "regex.search('(?>a)', '')", "search: at byte 0: a \"(?\" starts no group that is supported in the pattern \"(?>a)\"" },
        .{ "regex.search('(?P<a b>a)', '')", "search: at byte 4: a group needs a name of ASCII letters, digits and \"_\", and a \">\" after it, in the pattern \"(?P<a b>a)\"" },
        .{ "regex.search('(?P<a>a)(?P<a>a)', '')", "search: at byte 12: two groups have the same name in the pattern \"(?P<a>a)(?P<a>a)\"" },
        .{ "regex.search('a]', '')", "search: at byte 1: a \"]\" or a \"}\" needs a \"\\\" before it in the pattern \"a]\"" },
        .{ "regex.search(r'\\Qa\\E', '')", "search: at byte 0: a \"\\\" starts no valid escape, such as \"\\d\", \"\\.\" or \"\\\\\", in the pattern \"\\\\Qa\\\\E\"" },
        .{ "regex.search(r'\\C', '')", "search: at byte 0: a \"\\\" starts no valid escape, such as \"\\d\", \"\\.\" or \"\\\\\", in the pattern \"\\\\C\"" },
        .{ "regex.search('é'[1:], '')", "search: at byte 0: there are bytes that are not UTF-8 in the pattern \"\\xa9\"" },
    });
}

test "a wrong replacement or argument fails" {
    try expect_values(&.{
        .{ "regex.sub('a', r'\\1', 'a')", "sub: the pattern has no group \"1\"" },
        .{ "regex.sub('(?P<5>a)', r'\\5', 'a')", "sub: the pattern has no group \"5\"" },
        .{ "regex.sub('(a)', r'\\g<b>', '')", "sub: the pattern has no group \"b\"" },
        .{ "regex.sub('(a)', r'\\g<>', '')", "sub: the pattern has no group \"\"" },
        .{ "regex.sub('(a)', r'\\g<99999999999>', '')", "sub: the pattern has no group \"99999999999\"" },
        .{ "regex.sub('(a)', r'\\g', '')", "sub: a \"\\g\" in the replacement needs a group after it, such as \"\\g<1>\"" },
        .{ "regex.sub('(a)', r'\\g<1', '')", "sub: a \"\\g\" in the replacement needs a group after it, such as \"\\g<1>\"" },
        .{ "regex.sub('(a)', r'\\123', '')", "sub: a group in the replacement has more than two digits: write \"\\g<1>\" before a digit" },
        .{ "regex.sub('a', r'\\n', '')", "sub: a \"\\\" in the replacement starts no group: write \"\\\\\" for the character itself, \"\\1\" or \"\\g<name>\" for a group, or \"\\g<0>\" for the whole match" },
        .{ "regex.sub('a', 'b\\\\', '')", "sub: a \"\\\" ends the replacement: write \"\\\\\" for the character itself" },
        .{ "regex.search('a')", "search: got 1 arguments, want 2" },
        .{ "regex.search(1, 'a')", "search: for parameter 1: got int, want string" },
        .{ "regex.search('a', b'a')", "search: for parameter 2: got bytes, want string" },
        .{ "regex.findall('a', 'a')", "struct has no .findall field or method" },
    });
}

test "a failure has the position of the call" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 1 << 20 });
    defer evaluator.deinit(gpa);
    _ = try evaluate(&evaluator, "x = 1\ny = regex.search(\"é(?=b)\", \"\")\n");
    try std.testing.expectEqual(@as(u32, 2), evaluator.failure.position.line);
}

test "the limits of a pattern" {
    const instructions = std.fmt.comptimePrint("{d}", .{alondra.limits.regex_instructions_max});
    try expect_values(&.{
        .{ "len(regex.search('a' * 4096, 'a' * 4096).text)", "4096" },
        .{ "regex.search('a' * 4097, '')", "search: the pattern has 4097 bytes, and the limit is 4096" },
        .{ "regex.search('(?:a{100}){11}', '')", "search: at byte 10: a part repeats more than 1000 times in the pattern \"(?:a{100}){11}\"" },
        .{ "regex.search('.{1000}' * 9, '')", "search: the repeats and the classes such as \"\\p{L}\" are too large (more than " ++ instructions ++ " instructions) in the pattern \"" ++ ".{1000}" ** 9 ++ "\"" },
        // Ordinary patterns with large classes are within the limit.
        .{ "regex.search(r'^\\p{L}{1,20}$', 'é' * 20).end", "40" },
        .{ "regex.search('^.{500}$', 'é' * 500).end", "1000" },
        .{ "len(regex.search('()' * 99, '').groups)", "100" },
        .{ "regex.search('()' * 100, '')", "search: there are more than 99 groups (\"(?:\" in place of \"(\" makes none) in the pattern \"" ++ "()" ** 100 ++ "\"" },
        .{ "regex.search('(' * 97 + ')' * 97, '')", "search: at byte 96: groups nest more than 96 deep in the pattern \"" ++ "(" ** 97 ++ ")" ** 97 ++ "\"" },
        .{ "regex.search('(?P<' + 'a' * 65 + '>a)', '')", "search: at byte 4: the name of a group has more than 64 bytes in the pattern \"(?P<" ++ "a" ** 65 ++ ">a)\"" },
    });
}

test "too many groups with a name fail without a place" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 4 << 20 });
    defer evaluator.deinit(gpa);
    const message = try evaluate(&evaluator, "x = regex.search(\"\".join([\"(?P<n%d>)\" % n for n in range(129)]), \"\")\n");
    try std.testing.expectStringStartsWith(message, "search: there are more than 99 groups");
}

test "a long text takes many steps, and nested repeats do not" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 16 << 20, .steps_max = 100_000 });
    defer evaluator.deinit(gpa);
    try std.testing.expectEqualStrings("None", try evaluate(&evaluator, "x = regex.search(\"(a*)*b\", \"a\" * 10000)\n"));
    const long = [_][]const u8{
        "x = regex.search(\"b\", \"a\" * 4000000)\n",
        "x = regex.sub(\"b\", \"\", \"a\" * 4000000)\n",
        // Each search reads to the end of the text, and matches one character.
        "x = regex.split(\"a|a.*z\", \"a\" * 10000)\n",
        "x = regex.search_all(\"\", \"a\" * 200000)\n",
    };
    for (long) |source| {
        _ = try evaluate(&evaluator, source);
        try std.testing.expectEqual(.step_limit, evaluator.failure.kind);
    }
}

/// The steps that the source takes without the type checker, also when it fails.
fn count_steps(source: []const u8) !u64 {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 16 << 20, .dialect = .{ .types = .none } });
    defer evaluator.deinit(gpa);
    _ = try evaluate(&evaluator, source);
    return evaluator.options.steps_max.? - evaluator.steps_left;
}

/// The steps that `pattern` takes to compile. The second of two equal searches does not compile it.
fn count_compile_steps(comptime pattern: []const u8) !u64 {
    const search = "regex.search(" ++ pattern ++ ", \"\")\n";
    const again = try count_steps("x = " ++ search ++ "y = " ++ search) - try count_steps("x = " ++ search);
    return try count_steps("x = " ++ search) - again - try count_steps("x = 1\n");
}

test "a search takes the steps of the instructions that it tries" {
    // At each byte, the search tries only the first instruction of the 1,000.
    const missed = try count_steps("x = regex.search(\"a{1000}\", \"b\" * 10000)\n");
    try std.testing.expect(missed > 5_000 and missed < 6_000);
    // Here it tries up to 900 of them at each byte.
    const tried = try count_steps("x = regex.search(\"a{1000}\", \"a\" * 900)\n");
    try std.testing.expect(tried > 100_000);
    // For each of them, it copies the offsets of 80 groups.
    const copied = try count_steps("x = regex.search(\"()\" * 80 + \"a{1000}\", \"a\" * 900)\n");
    try std.testing.expect(copied > 5 * tried);
}

test "each part of a replacement takes a step, also without a match" {
    const steps = try count_steps("x = regex.sub(\"(a)\", r\"\\1\" * 10000, \"b\")\n");
    try std.testing.expect(steps > 10_000);
}

test "each use of a large pattern takes steps, also for a short text" {
    // To start a search, the matcher clears memory for each of the 30,000 instructions.
    const steps = try count_steps("p = \"a{1000}\" * 30\nx = [regex.search(p, \"b\") for _ in range(1000)]\n");
    try std.testing.expect(steps > 1000 * 30_000 / 512);
}

test "a pattern takes the steps of its compile" {
    // One step for the call, and one for eight units of the work that stdx counts: 9 for "abc", and 6,308 for "\\pL".
    try std.testing.expectEqual(1 + 9 / 8, try count_compile_steps("\"abc\""));
    try std.testing.expectEqual(1 + 6308 / 8, try count_compile_steps("r\"\\pL\""));
    // The work counts also when nothing is left of it, and when the pattern is wrong.
    try std.testing.expect(try count_compile_steps("r\"(?:\\pL){0}\"") >= 6308 / 8);
    try std.testing.expect(try count_steps("x = regex.search(r\"\\pL)\", \"\")\n") >= 6308 / 8);
}

test "the limit of steps stops a compile and a search, and no step is left" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 16 << 20, .steps_max = 10_000 });
    defer evaluator.deinit(gpa);
    // The compile does not reach the mistake at the end of the pattern.
    try std.testing.expectEqualStrings("the limit of 10000 steps was reached", try evaluate(&evaluator, "x = regex.search(r\"(?:\\pL){0}\" * 300 + \")\", \"\")\n"));
    try std.testing.expectEqual(.step_limit, evaluator.failure.kind);
    // The work is done, so a host that calls again does not get it again.
    try std.testing.expectEqual(0, evaluator.steps_left);
    _ = try evaluate(&evaluator, "t = \"a\" * 1000000\nx = regex.search(\"b\", t)\n");
    try std.testing.expectEqual(0, evaluator.steps_left);
    // A long pattern of plain characters needs few steps.
    try std.testing.expectEqualStrings("None", try evaluate(&evaluator, "x = regex.search(\"a\" * 4096, \"\")\n"));
}

test "a cancel stops a search in the middle of a text" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 32 << 20, .steps_max = null });
    defer evaluator.deinit(gpa);
    try define(&evaluator);
    const Canceller = struct {
        fn run(target: *Evaluator) void {
            std.testing.io.sleep(.fromMilliseconds(50), .awake) catch {};
            target.cancel();
        }
    };
    const thread = try std.Thread.spawn(.{}, Canceller.run, .{&evaluator});
    defer thread.join();
    // This one search takes minutes.
    const source = "x = regex.search(\"(?:a?){1000}$\", \"a\" * 10000000 + \"b\")\n";
    try std.testing.expectError(error.Failed, evaluator.evaluate("test.star", source));
    try std.testing.expectEqual(.cancelled, evaluator.failure.kind);
}

test "a full heap fails" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 1 << 18 });
    defer evaluator.deinit(gpa);
    for ([_][]const u8{
        "x = regex.search_all(\"\", \"a\" * 10000)\n",
        "x = regex.sub(\"a\", \"b\" * 1000, \"a\" * 1000)\n",
        "x = [regex.search(\"a\" * n, \"\") for n in range(1000)]\n",
        "x = regex.search(\"()\" * 90 + \"a{1000}\", \"\")\n",
    }) |source| {
        _ = try evaluate(&evaluator, source);
        try std.testing.expectEqual(.heap_full, evaluator.failure.kind);
    }
}

test "a pattern compiles once, also for several functions and files" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 1 << 20 });
    defer evaluator.deinit(gpa);
    try define(&evaluator);
    // The program of this pattern takes more than 14 KiB, and one of these files takes much less.
    for ([_][]const u8{
        "x = [regex.search(\"a{900}\", \"b\") for _ in range(300)]\n",
        "x = regex.split(\"a{900}\", \"b\")\n",
        "x = regex.sub(\"a{900}\", \"\", \"b\")\n",
        "x = regex.search_all(\"a{900}\", \"b\")\n",
    }, 0..) |source, index| {
        const used = evaluator.heap.used_bytes();
        _ = evaluator.evaluate("test.star", source) catch return error.TestUnexpectedResult;
        const added = evaluator.heap.used_bytes() - used;
        try std.testing.expect(if (index == 0) added > 14 << 10 else added < 8 << 10);
    }
}

test "the checker knows the types of the functions" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = .required } });
    defer evaluator.deinit(gpa);
    const cases = [_][2][]const u8{
        .{ "def port(m: Match) -> int:\n    return m.start\nx: list[int] = [port(m) for m in regex.search_all(\"a\", \"aba\")]\n", "[0, 2]" },
        .{ "x: list[str] = regex.split(\",\", regex.sub(\"a\", \"b\", \"a,c\"))\n", "[\"b\", \"c\"]" },
        .{ "x: Match = regex.search(\"a\", \"a\")\n", "x: got Match | None, want Match" },
        .{ "x: str = regex.search_all(\"a\", \"a\")[0].groups[0]\n", "x: got str | None, want str" },
        .{ "x: str = regex.search_all(\"a\", \"a\")[0].named[\"a\"]\n", "x: got str | None, want str" },
        .{ "x: int = regex.search_all(\"a\", \"a\")[0].text\n", "x: got str, want int" },
        .{ "x: int = regex.search_all(\"a\", \"a\")[0].begin\n", "Match has no .begin field or method" },
        .{ "x: str = regex.sub(\"a\", 1, \"a\")\n", "sub: for parameter 2: got int, want str" },
        .{ "x: list[str] = regex.split(\"a\")\n", "split: got 1 arguments, want at least 2" },
    };
    for (cases) |case| try std.testing.expectEqualStrings(case[1], try evaluate(&evaluator, case[0]));
}
