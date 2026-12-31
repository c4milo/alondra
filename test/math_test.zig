//! Tests of the module `math`. The conformance tests run those of starlark-go. These compare the last bit of each result,
//! which must be the same on every CPU, and check what the type checker knows.
const std = @import("std");
const alondra = @import("alondra");

const Evaluator = alondra.Evaluator;
const Value = alondra.Value;
const gpa = std.testing.allocator;

const arguments_max = 2;

fn read_float(text: []const u8) !f64 {
    if (std.mem.endsWith(u8, text, "inf")) return if (text[0] == '-') -std.math.inf(f64) else std.math.inf(f64);
    return std.fmt.parseFloat(f64, text);
}

/// Makes the call of one line of `math_values.txt`, and says whether its result is the expected one.
fn is_exact(evaluator: *Evaluator, math: Value, line: []const u8) !bool {
    var words = std.mem.splitScalar(u8, line, ' ');
    const function = try evaluator.attribute(math, words.next().?);
    var numbers: [arguments_max + 1]f64 = undefined;
    var len: usize = 0;
    while (words.next()) |word| : (len += 1) numbers[len] = try read_float(word);
    var arguments: [arguments_max]Value = undefined;
    for (arguments[0 .. len - 1], numbers[0 .. len - 1]) |*argument, number| argument.* = try evaluator.heap.new_float(number);
    const result = try evaluator.call(function, arguments[0 .. len - 1]);
    const found: u64 = @bitCast(result.as(alondra.object.Float).?.number);
    return found == @as(u64, @bitCast(numbers[len - 1]));
}

test "each result is the float nearest to the exact one" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 1 << 20 });
    defer evaluator.deinit(gpa);
    const math = try alondra.create_math(&evaluator);
    var lines = std.mem.tokenizeScalar(u8, @embedFile("math_values.txt"), '\n');
    var wrong: usize = 0;
    while (lines.next()) |line| {
        if (try is_exact(&evaluator, math, line)) continue;
        std.debug.print("wrong: {s}\n", .{line});
        wrong += 1;
    }
    try std.testing.expectEqual(@as(usize, 0), wrong);
}

fn evaluate(evaluator: *Evaluator, source: []const u8) ![]const u8 {
    evaluator.reset();
    try evaluator.define("math", try alondra.create_math(evaluator));
    const module = evaluator.evaluate("test.star", source) catch return evaluator.failure.message();
    return evaluator.representation_of(module.get("x").?);
}

test "the edges of the functions" {
    var evaluator: Evaluator = undefined;
    // Without the type checker, a wrong argument reaches the function.
    try evaluator.init(gpa, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = .none } });
    defer evaluator.deinit(gpa);
    const cases = [_][2][]const u8{
        .{ "math.pow(-8, 1.0 / 3)", "nan" },
        .{ "[math.pow(0.0, -1), math.pow(-0.0, -1), math.pow(-0.0, -2), math.pow(-0.0, 3)]", "[+inf, -inf, +inf, -0.0]" },
        .{ "[math.pow(-1, float('inf')), math.pow(0.5, float('inf')), math.pow(0.5, float('-inf'))]", "[1.0, 0.0, +inf]" },
        .{ "[math.pow(float('-inf'), 3), math.pow(float('-inf'), 0.5), math.pow(float('nan'), 0)]", "[-inf, +inf, 1.0]" },
        .{ "[math.log(8, 2), math.log(1000, 10), math.log(0, 10)]", "[3.0, 3.0, -inf]" },
        .{ "[math.gamma(171), math.gamma(172), math.gamma(-0.0), math.gamma(-184.5), math.gamma(-200.5)]", "[7.257415615307999e+306, +inf, -inf, -0.0, -0.0]" },
        .{ "[math.remainder(5, 2), math.remainder(7, 2), math.remainder(-1, 2), math.remainder(1e308, 1.7e308)]", "[1.0, -1.0, -1.0, -6.999999999999999e+307]" },
        .{ "[math.mod(-5, 3), math.mod(5, -3), math.mod(-4, 2)]", "[-2.0, 2.0, -0.0]" },
        .{ "[math.round(2.5), math.round(-2.5), math.floor(-2.5), math.ceil(-2.5)]", "[3.0, -3.0, -3, -2]" },
        .{ "math.floor(1 << 500) == 1 << 500", "True" },
        // The CPU decides the sign of this NaN.
        .{ "math.copysign(1, float('inf') - float('inf'))", "1.0" },
        .{ "math.sqrt((1 << 512) * (1 << 512) * 2)", "int too large to convert to float" },
        .{ "math.sqrt(True)", "sqrt: for parameter 1: got bool, want float or int" },
        .{ "math.atan2(1)", "atan2: got 1 arguments, want 2" },
        .{ "math.sqr(4)", "struct has no .sqr field or method (did you mean .sqrt?)" },
    };
    for (cases) |case| {
        var source: [256]u8 = undefined;
        try std.testing.expectEqualStrings(case[1], try evaluate(&evaluator, try std.fmt.bufPrint(&source, "x = {s}\n", .{case[0]})));
    }
}

test "the checker knows the types of the functions" {
    var evaluator: Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 1 << 20, .dialect = .{ .types = .required } });
    defer evaluator.deinit(gpa);
    const cases = [_][2][]const u8{
        .{ "x: int = math.ceil(math.sqrt(10) + math.pi)\n", "7" },
        .{ "x: float = math.log(8, 2)\n", "3.0" },
        .{ "x: int = math.sqrt(4)\n", "x: got float, want int" },
        .{ "def f() -> None:\n    math.sqrt(\"4\")\n", "sqrt: for parameter 1: got str, want float | int" },
        .{ "def f() -> None:\n    math.hypot(3)\n", "hypot: got 1 arguments, want at least 2" },
    };
    for (cases) |case| try std.testing.expectEqualStrings(case[1], try evaluate(&evaluator, case[0]));
}
