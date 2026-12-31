//! `Evaluator.format_source` changes the layout of a file and nothing else, and it leaves a formatted file as it is.
const std = @import("std");
const alondra = @import("alondra");
const chunk_module = @import("conformance/chunk.zig");

const Io = std.Io;
const Evaluator = alondra.Evaluator;
const gpa = std.testing.allocator;

const source_bytes_max = 1 << 20;

/// The caller frees the result.
fn format(evaluator: *Evaluator, source: []const u8) ![]u8 {
    var output: Io.Writer.Allocating = .init(gpa);
    defer output.deinit();
    evaluator.reset();
    try evaluator.format_source("test.star", source, &output.writer);
    return output.toOwnedSlice();
}

/// Formats the source, and expects that the result does not change when it is formatted again. The caller frees it.
fn format_twice(evaluator: *Evaluator, source: []const u8) ![]u8 {
    const once = try format(evaluator, source);
    errdefer gpa.free(once);
    const twice = try format(evaluator, once);
    defer gpa.free(twice);
    try std.testing.expectEqualStrings(once, twice);
    return once;
}

fn expect_format(source: []const u8, expected: []const u8) !void {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 1 << 20 });
    defer evaluator.deinit(gpa);
    const formatted = try format_twice(&evaluator, source);
    defer gpa.free(formatted);
    try std.testing.expectEqualStrings(expected, formatted);
}

fn expect_unchanged(source: []const u8) !void {
    try expect_format(source, source);
}

test "spaces stand around operators and after commas" {
    try expect_format("x=1+2*-y\n", "x = 1 + 2 * -y\n");
    try expect_format("x = f( a,b , c = - 1 )[ 0 ] . d\n", "x = f(a, b, c = -1)[0].d\n");
    try expect_format("x = a [ 1 : -1 : 2 ] + a[ : ]\n", "x = a[1:-1:2] + a[:]\n");
    try expect_format("x={'a' :1,\"b\":[ ]}\n", "x = {\"a\": 1, \"b\": []}\n");
    try expect_format("f(* a,** b)\nx = not(a)\ny = lambda  * a,b=1 : a\n", "f(*a, **b)\nx = not (a)\ny = lambda *a, b = 1: a\n");
    // Without its space, `1 .x` would start with a float.
    try expect_format("x = 1  .x\n", "x = 1 .x\n");
    try expect_format("x = a not   in b\nx += ~ 1\n", "x = a not in b\nx += ~1\n");
    try expect_format("load ( 'a.star','b',c='d' )\n", "load(\"a.star\", \"b\", c = \"d\")\n");
}

test "a string gets double quotes unless it holds one" {
    try expect_format("x = ['a', r'\\d', b'a', rb'\\d', '''a'b''', '', '''''']\n", "x = [\"a\", r\"\\d\", b\"a\", rb\"\\d\", \"\"\"a'b\"\"\", \"\", \"\"\"\"\"\"]\n");
    try expect_format("x = 'it\\'s'\n", "x = \"it\\'s\"\n");
    try expect_unchanged("x = ['\"', 'a\\\"', '''\"''']\n");
}

test "each statement has a line, in blocks of four spaces" {
    try expect_format("a=1;b=2;\nif a: f(); g()\nelif b:\n  pass\nelse: h()", "a = 1\nb = 2\nif a:\n    f()\n    g()\nelif b:\n    pass\nelse:\n    h()\n");
    try expect_format("for x in y:\n  if x:\n        continue\n  break\n", "for x in y:\n    if x:\n        continue\n    break\n");
    try expect_format("x = 1\r\ny = 2 \r\n", "x = 1\ny = 2\n");
    try expect_format("", "");
    try expect_format("\n\n  \n", "");
    try expect_format("\n# only a comment  ", "# only a comment\n");
}

test "one blank line is the most, and a function at the top has one on each side" {
    try expect_format("a = 1\n\n\n\nb = 2\n", "a = 1\n\nb = 2\n");
    try expect_format("a = 1\ndef f():\n\n    pass\n\nb = 2\n", "a = 1\n\ndef f():\n    pass\n\nb = 2\n");
    try expect_format("def f(): pass\ndef g(): pass\na = 1\n", "def f():\n    pass\n\ndef g():\n    pass\n\na = 1\n");
    // The comments directly above a function belong to it.
    try expect_format("a = 1\n# one\n# two\ndef f(): pass\n# three\na = 1\n", "a = 1\n\n# one\n# two\ndef f():\n    pass\n\n# three\na = 1\n");
    try expect_format("a = 1\n# one\n\n# two\ndef f(): pass\n", "a = 1\n# one\n\n# two\ndef f():\n    pass\n");
    try expect_format("a = 1\n# one\n\ndef f(): pass\n", "a = 1\n# one\n\ndef f():\n    pass\n");
    try expect_format("if a:\n\n    b()\n\nelse:\n    c()\n", "if a:\n    b()\nelse:\n    c()\n");
    try expect_unchanged("def f():\n    a = 1\n    def g():\n        pass\n    return g\n");
}

test "a comment between statements stays in its block" {
    try expect_format("def f():\n  a()\n  # in f\n# after f\nb()\n", "def f():\n    a()\n    # in f\n\n# after f\nb()\n");
    try expect_format("if a:\n    # first\n    b()\n    # last\n  # odd\nelse:\n    c()# end\n", "if a:\n    # first\n    b()\n    # last\n# odd\nelse:\n    c()  # end\n");
    try expect_format("if a:\n    if b:\n        c()\n    # in a\n        # in a too\n", "if a:\n    if b:\n        c()\n    # in a\n    # in a too\n");
    try expect_format("a = 1; # one\nif a: f(); # two\n", "a = 1  # one\nif a:\n    f()  # two\n");
    try expect_format("if a:  # why\n    b()\n    # the end", "if a:  # why\n    b()\n    # the end\n");
}

test "a comma before the closing bracket puts each item on a line" {
    try expect_format("f(a, b,)\n", "f(\n    a,\n    b,\n)\n");
    try expect_format("x = [\n  1, 2\n]\n", "x = [1, 2]\n");
    try expect_format("def f(a,): pass\n", "def f(\n    a,\n):\n    pass\n");
    // This comma makes a tuple.
    try expect_format("x = (\n  1,\n)\ny = x[1,]\n", "x = (1,)\ny = x[1,]\n");
    try expect_format("x = f({'a': [1,],})\n", "x = f({\n    \"a\": [\n        1,\n    ],\n})\n");
}

test "a line that is too long breaks inside its last brackets" {
    const long = "a" ** 45;
    // The first line has 100 columns, and the second has one more.
    try expect_unchanged("x = f(" ++ long ++ ", b" ++ long ++ ")\n");
    try expect_format("xy = f(" ++ long ++ ", b" ++ long ++ ")\n", "xy = f(\n    " ++ long ++ ",\n    b" ++ long ++ ",\n)\n");
    try expect_format("x = f(a, b).g(" ++ long ++ ", c = " ++ long ++ ")\n", "x = f(a, b).g(\n    " ++ long ++ ",\n    c = " ++ long ++ ",\n)\n");
    try expect_format("def f(a: " ++ long ++ ", b: " ++ long ++ ") -> list[int]:\n    pass\n", "def f(\n    a: " ++ long ++ ",\n    b: " ++ long ++ ",\n) -> list[int]:\n    pass\n");
    // Each code point is one column.
    try expect_unchanged("x = f(\"" ++ "é" ** 91 ++ "\")\n");
}

test "brackets that a comment breaks do not make the brackets before them break" {
    const long = "d" ** 84;
    try expect_format("x = f(a, b)[g(" ++ long ++ "  # c\n)]\n", "x = f(a, b)[g(\n    " ++ long ++ ",  # c\n)]\n");
}

test "a line without a good place to break stays" {
    const long = "a" ** 100;
    try expect_unchanged("x = \"" ++ long ++ "\"\n");
    try expect_unchanged("print(\"" ++ long ++ "\")\n");
    try expect_unchanged("f(a, b).c = " ++ long ++ "\n");
    try expect_unchanged("x: list[int] = " ++ long ++ "\n");
}

test "brackets around one value share its lines" {
    const long = "a" ** 45;
    try expect_format("x.append(f(" ++ long ++ ", b = " ++ long ++ "))\n", "x.append(f(\n    " ++ long ++ ",\n    b = " ++ long ++ ",\n))\n");
    try expect_unchanged("f(\"\"\"\ntext\n\"\"\")\nx = [\"\"\"\ntext\n\"\"\" % (1, 2)]\n");
    try expect_format("f('''\ntext\n''', 1)\n", "f(\n    \"\"\"\ntext\n\"\"\",\n    1,\n)\n");
}

test "a long expression in brackets breaks before the operators that bind least" {
    const long = "a" ** 35;
    try expect_format("x = (" ++ long ++ " and b*c == " ++ long ++ " and " ++ long ++ ")\n", "x = (\n    " ++ long ++ "\n    and b * c == " ++ long ++ "\n    and " ++ long ++ "\n)\n");
    try expect_format("f(x = " ++ long ++ " if " ++ long ++ " else " ++ long ++ ")\n", "f(\n    x = " ++ long ++ "\n        if " ++ long ++ "\n        else " ++ long ++ ",\n)\n");
    try expect_format("x = [f(x) for x, y in " ++ long ++ " if " ++ long ++ " not in " ++ long ++ "]\n", "x = [\n    f(x)\n    for x, y in " ++ long ++ "\n    if " ++ long ++ " not in " ++ long ++ "\n]\n");
    // The operator inside the first brackets is not one of the item.
    try expect_format("f((a*b)(c,) // d, 1)\n", "f(\n    (a * b)(\n        c,\n    )\n        // d,\n    1,\n)\n");
    // The list at the end breaks when all before it fits on the line.
    try expect_format("f(x = a + [1,], y = 1)\n", "f(\n    x = a + [\n        1,\n    ],\n    y = 1,\n)\n");
}

test "the values of items on lines of their own start in one column" {
    try expect_format("f(b, a = 1, long_name = [1,], c = -2,)\n", "f(\n    b,\n    a         = 1,\n    long_name = [\n        1,\n    ],\n    c         = -2,\n)\n");
    try expect_format("x = {'a': 1, 'long' + 'er': lambda: 2, f(1): 3,}\n", "x = {\n    \"a\":           1,\n    \"long\" + \"er\": lambda: 2,\n    f(1):          3,\n}\n");
    // Each code point is one column.
    try expect_format("x = {'é': 1, 'ab': 2,}\n", "x = {\n    \"é\":  1,\n    \"ab\": 2,\n}\n");
    // On one line, nothing moves.
    try expect_unchanged("f(a = 1, long_name = 2)\n");
    // The parameters of a `def` can have types, so their values stay where they are.
    try expect_unchanged("def f(\n    a = 1,\n    long_name: int = 2,\n    long = 3,\n):\n    pass\n");
}

test "a blank line starts a new column, and a comment does not" {
    try expect_format("f(\n  a = 1,\n  # one\n  bcd = 2, # two\n\n  # three\n  long_name = 3,\n  e = 4,\n)\n", "f(\n    a   = 1,\n    # one\n    bcd = 2,  # two\n\n    # three\n    long_name = 3,\n    e         = 4,\n)\n");
    // A comment inside an item leaves the item out.
    try expect_format("f(a # why\n = 1, bcd = 2, e = # why\n 3)\n", "f(\n    a  # why\n        = 1,\n    bcd = 2,\n    e =  # why\n        3,\n)\n");
}

test "a value that no longer fits behind its spaces breaks" {
    const long = "a" ** 38;
    try expect_format("f(b = g(" ++ long ++ ", " ++ long ++ "), long_name = 1,)\n", "f(\n    b         = g(" ++ long ++ ", " ++ long ++ "),\n    long_name = 1,\n)\n");
    try expect_format("f(b = g(" ++ long ++ ", " ++ long ++ "), very_long_name = 1,)\n", "f(\n    b              = g(\n        " ++ long ++ ",\n        " ++ long ++ ",\n    ),\n    very_long_name = 1,\n)\n");
}

test "the values keep one space when a value that cannot break would not fit in their column" {
    const text = "\"" ++ "a" ** 84 ++ "\"";
    // The first line has 100 columns, with its comma.
    try expect_format("f(b = " ++ text ++ ", long_n = 1,)\n", "f(\n    b      = " ++ text ++ ",\n    long_n = 1,\n)\n");
    // It would have 101 columns.
    try expect_unchanged("f(\n    b = " ++ text ++ ",\n    long_na = 1,\n\n    c  = 1,\n    de = 2,\n)\n");
}

test "a key that does not fit before its value breaks inside its brackets" {
    const long = "a" ** 45;
    try expect_format("x = {f(" ++ long ++ ", " ++ long ++ "): 1}\n", "x = {\n    f(\n        " ++ long ++ ",\n        " ++ long ++ ",\n    ): 1,\n}\n");
}

test "a comment in brackets breaks them" {
    try expect_format("x = [1, # one\n2 # two\n, 3]\n", "x = [\n    1,  # one\n    2,  # two\n    3,\n]\n");
    try expect_format("x = [ # first\n\n  # one\n  1,\n\n\n  # two\n  2\n\n  # last\n\n]\n", "x = [  # first\n\n    # one\n    1,\n\n    # two\n    2,\n\n    # last\n]\n");
    try expect_format("x = f( # nothing\n)\n", "x = f(  # nothing\n)\n");
    // A comment after an operator moves in front of it, to stay on the line of its operand.
    try expect_format("x = (a and # one\n  b not in # two\n  c)\n", "x = (\n    a  # one\n    and b  # two\n    not in c\n)\n");
    try expect_format("x = f(a = # why\n 1)\n", "x = f(\n    a =  # why\n        1,\n)\n");
}

test "a backslash stays outside brackets" {
    try expect_format("x = a+ \\\n  b\ny = (a+ \\\n  b)\n", "x = a + \\\n    b\ny = (a + b)\n");
    try expect_format("x = a and \\\n  (b)\n", "x = a and \\\n    (b)\n");
    try expect_format("x = (a \\\n  )\n", "x = (a)\n");
    // A line with only a backslash is no statement.
    try expect_format("def f(): pass\n\\\n\nx = 1\n", "def f():\n    pass\n\nx = 1\n");
    try expect_format("x = 1\n\\\n  # one\ny = 2\n", "x = 1\n# one\ny = 2\n");
}

test "a file that is no Starlark writes nothing" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 1 << 20 });
    defer evaluator.deinit(gpa);
    var storage: [16]u8 = undefined;
    var writer: Io.Writer = .fixed(&storage);
    try std.testing.expectError(error.Failed, evaluator.format_source("test.star", "x = 1\ny = = 2\n", &writer));
    try std.testing.expectEqual(@as(usize, 0), writer.end);
    var text: [100]u8 = undefined;
    try std.testing.expectEqualStrings("test.star:2:5: got '=', want primary expression\n", try std.fmt.bufPrint(&text, "{f}", .{evaluator.failure}));
    try std.testing.expectError(error.WriteFailed, evaluator.format_source("test.star", "a_long_name = another_name\n", &writer));
}

test "annotations need no types from the host" {
    try expect_format("def f(a:Vpc|None,b:typing.Callable[[int],list[Subnet]])->tuple[int,...]: pass\nx:Vpc=1\n", "def f(a: Vpc | None, b: typing.Callable[[int], list[Subnet]]) -> tuple[int, ...]:\n    pass\n\nx: Vpc = 1\n");
}

test "the formatter gives its memory back, and counts its steps" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 1 << 20, .steps_max = 100 });
    defer evaluator.deinit(gpa);
    const module = try evaluator.evaluate("first.star", "name = \"value\"\n");
    const used = evaluator.heap.used_bytes();
    var output: Io.Writer.Discarding = .init(&.{});
    try evaluator.format_source("test.star", "name = [\"value\", \"other\"]\nlast = name\n", &output.writer);
    try std.testing.expectEqual(used, evaluator.heap.used_bytes());
    try std.testing.expectEqualStrings("\"value\"", try evaluator.representation_of(module.get("name").?));
    _ = try evaluator.evaluate("second.star", "load(\"first.star\", \"name\")\nother = name + \"value\"\n");
    var buffer: [64]u8 = undefined;
    var writer: Io.Writer = .fixed(&buffer);
    try std.testing.expectError(error.Failed, evaluator.format_source("test.star", "x = 1\n" ** 100, &writer));
    try std.testing.expectEqual(.step_limit, evaluator.failure.kind);
    try std.testing.expectEqualStrings("", writer.buffered());
}

// This is many times slower when the formatter reads the content of each bracket again for the brackets before it.
test "deeply nested brackets with many items" {
    const source = "x = " ++ ("x" ++ "()" ** 48 ++ "[") ** 100 ++ "0," ** 100_000 ++ "0" ++ "]" ** 100 ++ "\n";
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 256 << 20 });
    defer evaluator.deinit(gpa);
    var output: Io.Writer.Discarding = .init(&.{});
    try evaluator.format_source("test.star", source, &output.writer);
}

test "annotations nest as deep as `evaluate` accepts" {
    const source = "x: " ++ "list[" ** 250 ++ "int" ++ "]" ** 250 ++ " = []\n";
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = .optional } });
    defer evaluator.deinit(gpa);
    _ = try evaluator.evaluate("test.star", source);
    const formatted = try format(&evaluator, source);
    defer gpa.free(formatted);
}

// This is many times slower when the formatter reads the rest of the line again for each call.
test "a long line with many calls" {
    const source = "x = " ++ "f(), " ** 100_000 ++ "1\n";
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 256 << 20 });
    defer evaluator.deinit(gpa);
    const formatted = try format(&evaluator, source);
    defer gpa.free(formatted);
    try std.testing.expectEqualStrings(source, formatted);
}

/// The text without what the formatter can change: space, backslashes, commas, semicolons, and the kind of the quotes.
fn remove_layout(text: []const u8) ![]u8 {
    var kept: std.ArrayList(u8) = .empty;
    for (text) |byte| switch (byte) {
        ' ', '\t', '\r', '\n', '\\', ',', ';' => {},
        '\'' => try kept.append(gpa, '"'),
        else => try kept.append(gpa, byte),
    };
    return kept.toOwnedSlice(gpa);
}

test "brackets after a backslash are laid out from their own line" {
    const long = "a" ** 45;
    const half = "a" ** 25;
    try expect_unchanged("x = " ++ long ++ long ++ " + \\\n    [" ++ half ++ ", " ++ half ++ "]\n");
    try expect_format("x = a + \\\n  f(" ++ long ++ ", b" ++ long ++ half ++ ")\n", "x = a + \\\n    f(\n        " ++ long ++ ",\n        b" ++ long ++ half ++ ",\n    )\n");
}

test "a backslash after a colon goes away" {
    try expect_format("if a: \\\n  f(1, # c\n)\n", "if a:\n    f(\n        1,  # c\n    )\n");
}

test "brackets after a comment are laid out from their own line" {
    try expect_format("f(a = # why\ng(1, # c\n2))\n", "f(\n    a =  # why\n        g(\n            1,  # c\n            2,\n        ),\n)\n");
}

test "a long subscript does not break the brackets before it" {
    const long = "a" ** 45;
    try expect_format("x = (config)[g(" ++ long ++ ", " ++ long ++ ")]\n", "x = (config)[g(\n    " ++ long ++ ",\n    " ++ long ++ ",\n)]\n");
}

fn expect_same_code(evaluator: *Evaluator, source: []const u8) !void {
    const formatted = try format_twice(evaluator, source);
    defer gpa.free(formatted);
    const before = try remove_layout(source);
    defer gpa.free(before);
    const after = try remove_layout(formatted);
    defer gpa.free(after);
    try std.testing.expectEqualStrings(before, after);
}

test "the test files of starlark-go keep their code" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 8 << 20 });
    defer evaluator.deinit(gpa);
    var folder = try Io.Dir.cwd().openDir(std.testing.io, "test/conformance/starlark_go", .{ .iterate = true });
    defer folder.close(std.testing.io);
    var walker = try folder.walk(gpa);
    defer walker.deinit();
    var formatted: usize = 0;
    while (try walker.next(std.testing.io)) |entry| {
        if (!std.mem.endsWith(u8, entry.basename, ".star")) continue;
        const source = try folder.readFileAlloc(std.testing.io, entry.path, gpa, .limited(source_bytes_max));
        defer gpa.free(source);
        var chunks: chunk_module.Chunks = .init(source);
        while (chunks.next()) |chunk| {
            // Some of the chunks have a syntax error on purpose.
            expect_same_code(&evaluator, chunk.text) catch |err| if (err == error.Failed) continue else return err;
            formatted += 1;
        }
    }
    try std.testing.expect(formatted > 100);
}
