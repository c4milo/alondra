//! Writes the tokens of a statement, and breaks a line that is too long. A line breaks only inside brackets: after each
//! comma, before the operators that bind least, or before the clauses of a comprehension.
const std = @import("std");
const formatter_module = @import("formatter.zig");
const layout = @import("layout.zig");
const limits = @import("../limits.zig");

const Error = formatter_module.Error;
const Formatter = formatter_module.Formatter;
const Token = layout.Token;

const indent_columns = formatter_module.indent_columns;

/// The tokens from `first` to before `end`, and the line that they start on.
const Range = struct {
    first: usize,
    end: usize,
    /// The columns of what must follow on the same line, such as a comma.
    tail: usize = 0,
    /// The indentation of the line.
    indent: u32,
};

pub fn write_line(formatter: *Formatter, first: usize, end: usize, indent: u32) Error!void {
    formatter.hanging_indent = indent + indent_columns;
    try write_inline(formatter, .{ .first = first, .end = end, .indent = indent });
}

/// Writes tokens that break at no operator of their own, only inside their brackets.
fn write_inline(formatter: *Formatter, line: Range) Error!void {
    var range = line;
    var index = range.first;
    while (index < range.end) {
        try formatter.write_comments(index);
        // The line after a comment or a backslash has an indentation of its own.
        if (formatter.line_break) |line_break| range.indent = line_break.indent;
        if (formatter.follows_backslash(index)) range.indent = formatter.hanging_indent;
        if (formatter.tokens[index].bracket == .none) {
            try formatter.write_text(index);
            index += 1;
        } else {
            try write_brackets(formatter, index, range);
            index = formatter.tokens[index].match + 1;
        }
    }
}

/// Writes one item inside brackets. When it is too long, it breaks inside its last brackets, or before its operators,
/// which then start the next lines at `operator_indent`.
fn write_item(formatter: *Formatter, item: Range, operator_indent: u32) Error!void {
    const outer = formatter.hanging_indent;
    formatter.hanging_indent = operator_indent;
    defer formatter.hanging_indent = outer;
    if (fits(formatter, item)) return formatter.write_tokens(item.first, item.end);
    const operators = Operators.find(formatter.tokens, item.first, item.end) orelse return write_inline(formatter, item);
    if (!prefers_operators(formatter, item, operators, operator_indent)) return write_inline(formatter, item);
    const tokens = formatter.tokens;
    var first = item.first;
    var indent = item.indent;
    while (operators.next(tokens, first, item.end)) |operator| {
        try write_inline(formatter, .{ .first = first, .end = operator, .indent = indent });
        formatter.line_break = .{ .indent = operator_indent };
        first = operator;
        indent = operator_indent;
    }
    try write_inline(formatter, .{ .first = first, .end = item.end, .tail = item.tail, .indent = indent });
}

/// The operators of an item that bind least, outside its brackets.
const Operators = struct {
    /// Where the value starts, after a name and `=` or after a key and its colon.
    start: usize,
    precedence: u8,

    fn find(tokens: []const Token, first: usize, end: usize) ?Operators {
        var found: ?Operators = null;
        var start = first;
        var index = first;
        while (index < end) : (index = after(tokens, index)) {
            const token = &tokens[index];
            // What follows is the body of the lambda.
            if (token.kind == .keyword_lambda) break;
            if (token.kind == .equal or token.kind == .colon) {
                start = index + 1;
                found = null;
            }
            const precedence = token.precedence() orelse continue;
            if (found == null or precedence < found.?.precedence) found = .{ .start = start, .precedence = precedence };
        }
        return found;
    }

    /// The first of the operators behind the operand or the operator at `first`, before `end`.
    fn next(operators: Operators, tokens: []const Token, first: usize, end: usize) ?usize {
        var index = @max(after(tokens, first), operators.start);
        while (index < end) : (index = after(tokens, index)) {
            if (tokens[index].kind == .keyword_lambda) return null;
            if (tokens[index].precedence() == operators.precedence) return index;
        }
        return null;
    }
};

/// Whether an item that is too long breaks before its operators, and not inside the brackets of its last operand. In
/// `names + [a, b]`, the list can break when all before it fits on the line, and when the list is too long for a line
/// of its own.
fn prefers_operators(formatter: *const Formatter, item: Range, operators: Operators, operator_indent: u32) bool {
    const tokens = formatter.tokens;
    var first = item.first;
    var column: usize = formatter.column_of(first);
    while (operators.next(tokens, first, item.end)) |operator| {
        if (!fits_at(tokens, column, first, operator, 0)) return true;
        first = operator;
        column = operator_indent;
    }
    if (fits_at(tokens, column, first, item.end, item.tail)) return true;
    const opener = find_last_brackets(tokens, first, item.end) orelse return true;
    return !fits_at(tokens, formatter.column_of(item.first), item.first, opener + 1, 0);
}

/// The last brackets, outside other brackets, that are a good place to break.
fn find_last_brackets(tokens: []const Token, first: usize, end: usize) ?usize {
    var found: ?usize = null;
    var index = first;
    while (index < end) : (index = after(tokens, index)) {
        if (tokens[index].can_break(index)) found = index;
    }
    return found;
}

/// Whether a comment, a comma or a string of several lines breaks the brackets at the index, whatever their width.
fn must_break(tokens: []const Token, index: usize) bool {
    if (tokens[index].bracket == .none) return false;
    return tokens[tokens[index].match].breaks_after != tokens[index].breaks_before;
}

/// The index after the token, or after the brackets that it opens.
fn after(tokens: []const Token, index: usize) usize {
    return if (tokens[index].bracket == .none) index + 1 else tokens[index].match + 1;
}

fn fits(formatter: *const Formatter, range: Range) bool {
    return fits_at(formatter.tokens, formatter.column_of(range.first), range.first, range.end, range.tail);
}

/// Whether the tokens fit on one line from this column. The comments before the first one do not count.
fn fits_at(tokens: []const Token, column: usize, first: usize, end: usize, tail: usize) bool {
    if (tokens[end - 1].breaks_after != tokens[first].breaks_before) return false;
    return column + columns_between(tokens, first, end) + tail <= limits.line_columns_max;
}

fn columns_between(tokens: []const Token, first: usize, end: usize) usize {
    return tokens[end - 1].flat_end - tokens[first].flat_start;
}

/// Writes the brackets that open at `opener`, which lie in `range`. The comments before them are already written.
fn write_brackets(formatter: *Formatter, opener: usize, range: Range) Error!void {
    const closer = formatter.tokens[opener].match;
    const rest = columns_after(formatter.tokens, closer, range);
    if (stays_on_line(formatter, opener, rest, range.indent)) {
        try formatter.write_text(opener);
        return formatter.write_tokens(opener + 1, closer + 1);
    }
    if (!holds_one_value(formatter, opener)) return write_broken(formatter, opener, range.indent);
    // The brackets inside break, as in `items.append(item(`.
    try formatter.write_text(opener);
    try write_inline(formatter, .{ .first = opener + 1, .end = closer, .tail = 1 + rest, .indent = range.indent });
    try formatter.write_token(closer);
}

/// The columns after the closing bracket up to the next place where the line can break. They end at the start of a
/// subscript that holds such a place, because a break there adds a comma, and that must not change the result of a
/// second run.
fn columns_after(tokens: []const Token, closer: usize, range: Range) usize {
    var index = closer + 1;
    while (index < range.end) : (index = after(tokens, index)) {
        const token = &tokens[index];
        if (token.is_continued) return tokens[index - 1].flat_end - tokens[closer].flat_end;
        const columns = token.flat_end - tokens[closer].flat_end;
        // With more columns than a line has, the exact number does not matter. This bounds the loop for each bracket.
        if (columns > limits.line_columns_max) return columns;
        if (token.holds_break or must_break(tokens, index) or token.is_multiline()) return columns;
    }
    return tokens[range.end - 1].flat_end - tokens[closer].flat_end + range.tail;
}

fn stays_on_line(formatter: *const Formatter, opener: usize, rest: usize, indent: u32) bool {
    const tokens = formatter.tokens;
    const closer = tokens[opener].match;
    if (must_break(tokens, opener)) return false;
    if (closer == opener + 1) return true;
    const end_column = formatter.column_of(opener) + columns_between(tokens, opener, closer + 1);
    // The rest of the line breaks somewhere else, and not inside an index or a type.
    const rest_columns = if (tokens[opener].bracket == .subscript) 0 else rest;
    if (end_column + rest_columns <= limits.line_columns_max) return true;
    // A line that is too long on its own, such as one long string, gains nothing from a break.
    if (closer == opener + 2) return indent + indent_columns + columns_between(tokens, opener + 1, closer) + 1 > limits.line_columns_max;
    return end_column <= limits.line_columns_max and indent + 1 + rest > limits.line_columns_max;
}

/// Whether the brackets hold one value that breaks itself: a call, a collection, or an expression that starts with a
/// string of several lines. Then the brackets need no lines of their own.
fn holds_one_value(formatter: *const Formatter, opener: usize) bool {
    const tokens = formatter.tokens;
    const closer = tokens[opener].match;
    if (tokens[opener].bracket == .comprehension or closer == opener + 1) return false;
    if (tokens[opener + 1].breaks_before != tokens[opener].breaks_after or tokens[closer].breaks_before != tokens[closer - 1].breaks_after) return false;
    if (tokens[opener + 1].is_multiline()) return !has_separator(tokens, opener + 1, closer);
    if (!is_operand(tokens, opener + 1, closer)) return false;
    const last = find_last_brackets(tokens, opener + 1, closer) orelse return false;
    if (tokens[last].match != closer - 1) return false;
    return fits_at(tokens, formatter.column_of(opener), opener, last + 1, 0);
}

fn has_separator(tokens: []const Token, first: usize, end: usize) bool {
    var index = first;
    while (index < end) : (index = after(tokens, index)) {
        if (tokens[index].role == .separator) return true;
    }
    return false;
}

/// Whether the tokens are one name, string or collection, with the calls, fields and subscripts after it.
fn is_operand(tokens: []const Token, first: usize, end: usize) bool {
    var index = first;
    while (index < end) : (index = after(tokens, index)) {
        switch (tokens[index].kind) {
            .identifier, .dot, .string, .bytes, .left_parenthesis, .left_bracket, .left_brace => {},
            else => return false,
        }
    }
    return true;
}

/// Writes brackets with their content on lines of its own.
fn write_broken(formatter: *Formatter, opener: usize, indent: u32) Error!void {
    const closer = formatter.tokens[opener].match;
    std.debug.assert(closer > opener);
    const content: Range = .{ .first = opener + 1, .end = closer, .indent = indent + indent_columns };
    try formatter.write_text(opener);
    switch (formatter.tokens[opener].bracket) {
        .group => {
            formatter.line_break = .{ .indent = content.indent };
            try write_item(formatter, content, content.indent);
        },
        .comprehension => try write_clauses(formatter, content),
        .items, .subscript => try write_items(formatter, content, formatter.tokens[opener].bracket == .items),
        .none => unreachable,
    }
    formatter.line_break = .{ .indent = content.indent, .keeps_blank_line = content.first < content.end };
    try formatter.write_comments(closer);
    formatter.line_break = .{ .indent = indent };
    try formatter.write_text(closer);
}

/// Writes the value of a comprehension and each of its clauses on a line of its own.
fn write_clauses(formatter: *Formatter, content: Range) Error!void {
    const tokens = formatter.tokens;
    var first = content.first;
    var index = content.first;
    while (index < content.end) {
        index = after(tokens, index);
        if (index < content.end and tokens[index].role != .clause) continue;
        formatter.line_break = .{ .indent = content.indent };
        try write_item(formatter, .{ .first = first, .end = index, .indent = content.indent }, content.indent + indent_columns);
        first = index;
    }
    std.debug.assert(first == content.end);
}

/// Writes each item on a line of its own, with a comma after it. An index gets no comma after its last item, because
/// that would make it a tuple.
fn write_items(formatter: *Formatter, content: Range, ends_with_comma: bool) Error!void {
    const tokens = formatter.tokens;
    var first = content.first;
    var group: Group = .{ .end = first };
    while (first < content.end) {
        if (first == group.end) group = .find(formatter, content, first);
        const end = item_end(tokens, first, content.end);
        formatter.line_break = .{ .indent = content.indent, .keeps_blank_line = first != content.first };
        const operator_indent = content.indent + indent_columns;
        var item: Range = .{ .first = first, .end = end, .tail = 1, .indent = content.indent };
        if (Label.find(tokens, content, first, end)) |label| {
            try write_label(formatter, first, label, group.label_columns);
            item.first = label.value;
        }
        try write_item(formatter, item, operator_indent);
        if (end < content.end) {
            try formatter.write_token(end);
        } else if (ends_with_comma) try formatter.write(",");
        first = end + 1;
    }
}

/// The index after the item, which is that of its comma or of the closing bracket.
fn item_end(tokens: []const Token, first: usize, end: usize) usize {
    var index = first;
    while (index < end and tokens[index].role != .separator) index = after(tokens, index);
    return index;
}

/// The name of an argument with its `=`, or the key of a dict with its colon.
const Label = struct {
    /// The index of the `=` or the colon.
    sign: usize,
    /// The index of the first token of the value.
    value: usize,
    /// The columns of the name or the key.
    columns: usize,

    /// Null for an item without a label, for a parameter of a `def`, and for a key that must break inside its brackets.
    fn find(tokens: []const Token, content: Range, first: usize, end: usize) ?Label {
        const opener = content.first - 1;
        const sign = switch (tokens[opener].kind) {
            .left_parenthesis => if (is_parameter_list(tokens, opener)) return null else first + 1,
            .left_brace => find_colon(tokens, first, end) orelse return null,
            else => return null,
        };
        if (sign >= end or tokens[sign].kind != .equal and tokens[sign].kind != .colon) return null;
        // A comment or a string of several lines needs line ends inside the label, or before the value.
        if (tokens[sign + 1].breaks_before != tokens[first].breaks_before) return null;
        const columns = columns_between(tokens, first, sign);
        // The key, its colon, the space and the first token of the value.
        const start_columns = columns_between(tokens, first, sign + 2);
        if (content.indent + start_columns > limits.line_columns_max and find_last_brackets(tokens, first, sign) != null) return null;
        return .{ .sign = sign, .value = sign + 1, .columns = columns };
    }

    fn find_colon(tokens: []const Token, first: usize, end: usize) ?usize {
        var index = first;
        while (index < end) : (index = after(tokens, index)) {
            // Its colon is not that of the dict.
            if (tokens[index].kind == .keyword_lambda) return null;
            if (tokens[index].kind == .colon) return index;
        }
        return null;
    }
};

/// Whether the brackets hold the parameters of a `def`.
fn is_parameter_list(tokens: []const Token, opener: usize) bool {
    return opener >= 2 and tokens[opener - 2].kind == .keyword_def;
}

/// Items without a blank line between them. Their values start in one column, unless the spaces for it would make a
/// line too long.
const Group = struct {
    /// The index of the first token after the group.
    end: usize,
    /// The columns of the longest label, or 0 when the group has no column for its values.
    label_columns: usize = 0,

    fn find(formatter: *const Formatter, content: Range, start: usize) Group {
        const tokens = formatter.tokens;
        var group: Group = .{ .end = start };
        var label_columns_max: usize = std.math.maxInt(usize);
        while (group.end < content.end) {
            const first = group.end;
            if (first != start and formatter.has_blank_line_before(first)) break;
            const end = item_end(tokens, first, content.end);
            if (Label.find(tokens, content, first, end)) |label| {
                group.label_columns = @max(group.label_columns, label.columns);
                // The comma takes a column.
                const columns = content.indent + columns_between(tokens, first, end) + 1;
                if (columns <= limits.line_columns_max and !can_break(tokens, label.value, end)) {
                    label_columns_max = @min(label_columns_max, label.columns + limits.line_columns_max - columns);
                }
            }
            group.end = end + 1;
        }
        if (group.label_columns > label_columns_max) group.label_columns = 0;
        return group;
    }
};

/// Whether the value has a place to break: an operator, or brackets that are not empty.
fn can_break(tokens: []const Token, first: usize, end: usize) bool {
    if (Operators.find(tokens, first, end) != null) return true;
    var index = first;
    while (index < end) : (index = after(tokens, index)) {
        if (tokens[index].bracket != .none and tokens[index].match > index + 1) return true;
    }
    return false;
}

/// Writes the name or the key, and the spaces that put the value in the column of its group.
fn write_label(formatter: *Formatter, first: usize, label: Label, columns: usize) Error!void {
    const padding = columns -| label.columns;
    try formatter.write_tokens(first, label.sign);
    // `name   = value`, and `"key":   value`.
    if (formatter.tokens[label.sign].kind == .equal) try formatter.write_spaces(padding);
    try formatter.write_token(label.sign);
    if (formatter.tokens[label.sign].kind == .colon) try formatter.write_spaces(padding);
}
