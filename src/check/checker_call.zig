//! The checker's half for calls: which argument goes to which parameter, and the type of the result.
const std = @import("std");
const ast = @import("../syntax/ast.zig");
const checker_expression = @import("checker_expression.zig");
const checker_module = @import("checker.zig");
const evaluator_module = @import("../run/evaluator.zig");
const failure = @import("../run/failure.zig");
const message = @import("../run/message.zig");
const operations = @import("../types/operations.zig");
const relations = @import("../types/relations.zig");
const type_module = @import("../types/type.zig");

const Checker = checker_module.Checker;
const Error = evaluator_module.Error;
const Expression = ast.Expression;
const Parameter = type_module.Parameter;
const Signature = type_module.Signature;
const Type = type_module.Type;
const Place = failure.Place;

pub fn check(checker: *Checker, expression: *const Expression, call: *const ast.Call) Error!Type {
    const function = try checker_expression.infer(checker, call.function);
    const mark = checker.types.len;
    defer checker.types.len = mark;
    const outer = checker.call;
    checker.call = expression.range();
    defer checker.call = outer;
    try infer_arguments(checker, call, if (function == .function) function.function else null);
    const found = checker.types.items[mark..checker.types.len];
    if (function == .function) return check_signature(checker, expression, call, function.function, found);
    if (function == .one_of and function.is_certain()) return check_each(checker, expression, call, function, found);
    if (!can_call(function)) return checker.fail(name_place(checker, expression), "invalid call of non-function ({f})", .{function});
    return .any;
}

/// The place of an error in the call itself: the name of the function. To find it reads the source, so only an error does.
fn name_place(checker: *const Checker, expression: *const Expression) Place {
    const name = ast.name_range(expression.data.call.function, checker.evaluator.source());
    return .{ .offset = expression.position, .range = name, .call = expression.range() };
}

/// Adds the types of the arguments to `types`, in the order of the call. They are read once, also for several
/// functions, because calls nest.
fn infer_arguments(checker: *Checker, call: *const ast.Call, signature: ?*const Signature) Error!void {
    for (call.positional, 0..) |argument, place| {
        const parameter = if (signature) |known| find_positional(known, place) else null;
        try infer_argument(checker, argument, parameter);
    }
    for (call.named) |argument| {
        const parameter = if (signature) |known| try search_named(checker, known, argument.symbol.text()) else null;
        try infer_argument(checker, argument.value, parameter);
    }
    try check_unpacked(checker, call);
}

fn infer_argument(checker: *Checker, argument: *const Expression, parameter: ?*const Parameter) Error!void {
    const wanted = if (parameter) |known| known.type else null;
    try checker.types.push(checker.heap, try checker_expression.check(checker, argument, wanted));
}

/// A call of a value that can be any one of several functions.
fn check_each(checker: *Checker, expression: *const Expression, call: *const ast.Call, function: Type, found: []const Type) Error!Type {
    var joined: Type = .never;
    const errors_before = checker.count_errors();
    for (function.members()) |member| {
        const result: Type = switch (member) {
            .function => |signature| try check_signature(checker, expression, call, signature, found),
            .callable => .any,
            else => return checker.fail(name_place(checker, expression), "invalid call of non-function ({f})", .{function}),
        };
        // The next function would refuse the same argument again.
        if (checker.count_errors() > errors_before) return .any;
        joined = try checker.join(joined, result);
    }
    return joined;
}

fn can_call(function: Type) bool {
    for (function.members()) |member| {
        const is_function = member == .function or member == .callable or operations.is_open(member);
        if (is_function != function.is_certain()) return is_function;
    }
    return function.is_certain();
}

/// The `*rest` and the `**options` of a call.
fn check_unpacked(checker: *Checker, call: *const ast.Call) Error!void {
    if (call.rest) |rest| {
        _ = try checker_expression.item_of(checker, rest.place(), try checker_expression.infer(checker, rest));
    }
    if (call.options) |options| {
        const found = try checker_expression.infer(checker, options);
        const wanted: Type = .{ .dict = &.{ .key = .string, .value = .any } };
        if (!relations.fits(found, wanted)) try checker.report(options.place(), "argument after ** must be a mapping, not {f}", .{found});
    }
}

/// `found` has the types of the arguments.
fn check_signature(checker: *Checker, expression: *const Expression, call: *const ast.Call, signature: *const Signature, found: []const Type) Error!Type {
    // How failures name the function.
    const name = signature.full_name orelse call.function.name() orelse "function";
    const is_matched = try check_arguments(checker, name, call, signature, found);
    // When an argument has no parameter, its name is often misspelled. A second error for the missing parameter would
    // not help.
    if (is_matched and call.rest == null and call.options == null) try check_missing(checker, expression, name, call, signature);
    var result = signature.result;
    if (signature.is_generic) {
        if (!is_matched) return .any;
        const replacements: Replacements = .{ .call = call, .found = found };
        try check_functions(checker, name, call, signature, found, replacements);
        result = try substitute(checker, result, replacements);
    }
    return if (checker.is_strict or signature.is_from_file) result else loosen(checker, result);
}

/// Checks each argument with its parameter. Returns whether each one has a parameter.
fn check_arguments(checker: *Checker, name: []const u8, call: *const ast.Call, signature: *const Signature, found: []const Type) Error!bool {
    var is_matched = true;
    for (call.positional, 0..) |argument, index| {
        const parameter = find_positional(signature, index) orelse {
            try report_positional(checker, checker.argument_place(argument.position, argument.range()), name, call, signature, index);
            is_matched = false;
            break;
        };
        try expect_argument(checker, name, argument, found[index], parameter.type, parameter, index);
    }
    for (call.named, found[call.positional.len..]) |*argument, given| {
        const parameter = try find_free(checker, name, call, signature, argument) orelse {
            is_matched = false;
            continue;
        };
        try expect_argument(checker, name, argument.value, given, parameter.type, parameter, 0);
    }
    return is_matched;
}

fn expect_argument(checker: *Checker, function: []const u8, argument: *const Expression, found: Type, wanted: Type, parameter: *const Parameter, index: usize) Error!void {
    _ = try checker.expect(checker.argument_place(argument.position, argument.range()), found, wanted, .{ .parameter = .{ .function = function, .name = parameter.name, .index = index } });
}

fn report_positional(checker: *Checker, place: Place, name: []const u8, call: *const ast.Call, signature: *const Signature, count_max: usize) Error!void {
    if (count_max == 0 and signature.find_kind(.named) != null) return checker.report(place, "{f}: takes named arguments only", .{message.function(name)});
    return checker.report(place, "{f}: got {d} arguments, want at most {d}", .{ message.function(name), call.positional.len, count_max });
}

/// Checks the functions among the arguments, such as `key`, now that the types of the other arguments are known.
fn check_functions(checker: *Checker, name: []const u8, call: *const ast.Call, signature: *const Signature, found: []const Type, replacements: Replacements) Error!void {
    if (checker.is_quiet) return;
    for (found, 0..) |given, i| {
        if (given != .function) continue;
        const named = if (i < call.positional.len) null else call.named[i - call.positional.len];
        const parameter = (if (named) |argument| try search_named(checker, signature, argument.symbol.text()) else find_positional(signature, i)).?;
        // `check_arguments` has reported this one.
        if (!try checker.fits(given, parameter.type)) continue;
        const argument = if (named) |known| known.value else call.positional[i];
        try expect_argument(checker, name, argument, given, try substitute(checker, parameter.type, replacements), parameter, i);
    }
}

fn find_positional(signature: *const Signature, place: usize) ?*const Parameter {
    if (place < signature.parameters.len and relations.is_positional(signature.parameters[place])) return &signature.parameters[place];
    return signature.find_kind(.rest);
}

/// The parameter with this name, or `**options`.
pub fn find_named(signature: *const Signature, name: []const u8) ?*const Parameter {
    for (signature.parameters) |*parameter| {
        if ((parameter.kind == .plain or parameter.kind == .named) and std.mem.eql(u8, parameter.name, name)) return parameter;
    }
    return signature.find_kind(.options);
}

/// `find_named`, which takes steps for a long name.
fn search_named(checker: *Checker, signature: *const Signature, name: []const u8) Error!?*const Parameter {
    try checker.spend_names(signature.parameters.len, name);
    return find_named(signature, name);
}

/// The parameter that a named argument gives. Null, after a report, when there is none or when a positional argument
/// gives it already.
fn find_free(checker: *Checker, name: []const u8, call: *const ast.Call, signature: *const Signature, argument: *const ast.Call.Named) Error!?*const Parameter {
    const wanted = argument.symbol.text();
    if (try search_named(checker, signature, wanted)) |parameter| {
        const place = parameter - signature.parameters.ptr;
        if (parameter.kind != .plain or place >= call.positional.len) return parameter;
        try checker.report(checker.argument_place(argument.position, argument.name_range()), "{f}: got multiple values for parameter {f}", .{ message.function(name), message.argument_name(wanted) });
        return null;
    }
    var near: evaluator_module.Nearest = .init(wanted);
    if (checker.keeps_message()) {
        for (signature.parameters) |parameter| {
            if (parameter.kind == .plain or parameter.kind == .named) near.consider(parameter.name);
        }
    }
    if (near.found) |found| {
        try checker.report(checker.argument_place(argument.position, argument.name_range()), "{f}: unexpected keyword argument {f} (did you mean {f}?)", .{ message.function(name), message.argument_name(wanted), message.suggestion(found) });
    } else try checker.report(checker.argument_place(argument.position, argument.name_range()), "{f}: unexpected keyword argument {f}", .{ message.function(name), message.argument_name(wanted) });
    return null;
}

fn check_missing(checker: *Checker, expression: *const Expression, name: []const u8, call: *const ast.Call, signature: *const Signature) Error!void {
    for (signature.parameters, 0..) |parameter, index| {
        if (index >= call.positional.len) try check_absent(checker, expression, name, index, parameter);
        if (!parameter.is_required) continue;
        if (relations.is_positional(parameter) and index < call.positional.len) continue;
        if (parameter.name.len == 0) return checker.report(name_place(checker, expression), "{f}: got {d} arguments, want at least {d}", .{ message.function(name), call.positional.len, count_required(signature) });
        try checker.spend_names(call.named.len, parameter.name);
        if (!is_named(call, parameter.name)) try checker.report(name_place(checker, expression), "{f}: missing argument for {f}", .{ message.function(name), message.parameter(parameter.name) });
    }
}

fn check_absent(checker: *Checker, expression: *const Expression, name: []const u8, index: usize, parameter: Parameter) Error!void {
    const used = parameter.absent orelse return;
    if (!checker.is_strict or relations.fits(used, parameter.type)) return;
    try checker.report(name_place(checker, expression), "{f}: without argument {d} it uses {f}, want {f}", .{ message.function(name), index + 1, used, parameter.type });
}

fn count_required(signature: *const Signature) usize {
    var count: usize = 0;
    for (signature.parameters) |parameter| count += @intFromBool(parameter.is_required and relations.is_positional(parameter));
    return count;
}

fn is_named(call: *const ast.Call, name: []const u8) bool {
    for (call.named) |argument| {
        if (std.mem.eql(u8, argument.symbol.text(), name)) return true;
    }
    return false;
}

// Built-in functions whose types depend on the call.

/// Where the types for the placeholders of a signature come from.
const Replacements = struct {
    /// The value before the dot of a method.
    receiver: ?Type = null,
    call: ?*const ast.Call = null,
    /// The types of the arguments of the call.
    found: []const Type = &.{},
};

/// The signature of a method for this receiver.
pub fn bind_receiver(checker: *Checker, signature: *const Signature, receiver: Type) Error!*const Signature {
    return substitute_all(checker, signature, .{ .receiver = receiver });
}

/// The type for the placeholder, or the placeholder itself when only the call can give it.
fn replace(checker: *Checker, placeholder: type_module.Placeholder, replacements: Replacements) Error!Type {
    switch (placeholder) {
        .item, .key, .value => return replace_part(replacements.receiver.?, placeholder),
        else => {},
    }
    const call = replacements.call orelse return .{ .placeholder = placeholder };
    // A call with `*rest` or `**options` can have more arguments.
    if (call.rest != null or call.options != null) return if (placeholder == .fields) .structure else .any;
    const positional = replacements.found[0..call.positional.len];
    const second = if (positional.len > 1) positional[1] else null;
    return switch (placeholder) {
        .item, .key, .value => unreachable,
        .fields => create_structure(checker, call, replacements.found[positional.len..]),
        .second => second orelse .never,
        .second_or_none => second orelse .none,
        .row => create_row(checker, positional),
        .first_item => first_item_of(checker, positional),
        .chosen => choose(checker, positional),
    };
}

/// The elements of a list or of a set, or the keys or the values of a dict.
fn replace_part(receiver: Type, placeholder: type_module.Placeholder) Type {
    return switch (receiver) {
        .list, .set => |item| item.*,
        .dict => |entry| if (placeholder == .key) entry.key else entry.value,
        else => unreachable,
    };
}

fn first_item_of(checker: *Checker, positional: []const Type) Error!Type {
    if (positional.len == 0) return .any;
    return try find_item(checker, positional[0]) orelse .any;
}

fn choose(checker: *Checker, positional: []const Type) Error!Type {
    if (positional.len == 0) return .any;
    if (positional.len == 1) return try find_item(checker, positional[0]) orelse positional[0];
    var joined: Type = .never;
    for (positional) |argument| joined = try checker.join(joined, argument);
    return joined;
}

fn substitute_all(checker: *Checker, signature: *const Signature, replacements: Replacements) Error!*const Signature {
    const parameters = try checker.heap.allocate_array(Parameter, signature.parameters.len);
    for (parameters, signature.parameters) |*parameter, known| {
        parameter.* = known;
        parameter.type = try substitute(checker, known.type, replacements);
    }
    var bound = signature.*;
    bound.parameters = parameters;
    bound.result = try substitute(checker, signature.result, replacements);
    return checker.heap.create(Signature, 0, bound);
}

fn find_item(checker: *Checker, iterable: Type) Error!?Type {
    var joined: ?Type = null;
    for (iterable.members()) |member| {
        try checker.spend_items(member);
        const item = try operations.item_of(checker.heap, member, checker.is_strict) orelse continue;
        joined = try checker.join(joined orelse .never, item);
    }
    return joined;
}

fn create_row(checker: *Checker, columns: []const Type) Error!Type {
    const items = try checker.heap.allocate_array(Type, columns.len);
    for (items, columns) |*item, column| item.* = try find_item(checker, column) orelse .any;
    return type_module.bounded(.{ .tuple = items });
}

fn create_structure(checker: *Checker, call: *const ast.Call, found: []const Type) Error!Type {
    const fields = try checker.heap.allocate_array(type_module.Record.Field, found.len);
    for (fields, call.named, found) |*field, argument, field_type| field.* = .{ .name = argument.symbol.text(), .type = field_type };
    return relations.structure(checker.heap, fields);
}

fn substitute(checker: *Checker, self: Type, replacements: Replacements) Error!Type {
    const heap = checker.heap;
    return switch (self) {
        .placeholder => |placeholder| replace(checker, placeholder, replacements),
        inline .list, .set, .iterable, .sequence => |item, tag| relations.collection(heap, tag, try substitute(checker, item.*, replacements)),
        .dict => |entry| relations.dict(heap, try substitute(checker, entry.key, replacements), try substitute(checker, entry.value, replacements)),
        .tuple => |items| {
            const changed = try heap.allocate_array(Type, items.len);
            for (changed, items) |*slot, item| slot.* = try substitute(checker, item, replacements);
            return type_module.bounded(.{ .tuple = changed });
        },
        .one_of => |found| substitute_union(checker, found, replacements),
        .function => |signature| .{ .function = if (signature.is_generic) try substitute_all(checker, signature, replacements) else signature },
        else => self,
    };
}

fn substitute_union(checker: *Checker, self: *const type_module.Union, replacements: Replacements) Error!Type {
    var joined: Type = .never;
    for (self.members) |member| joined = try checker.join(joined, try substitute(checker, member, replacements));
    return joined;
}

/// The result of a built-in function without what it says about the elements of a new collection, because the code
/// can add others to it.
fn loosen(checker: *Checker, self: Type) Error!Type {
    return switch (self) {
        .list => .{ .list = &relations.any },
        .set => .{ .set = &relations.any },
        .dict => .{ .dict = &relations.any_entry },
        .one_of => |found| {
            var joined: Type = .never;
            for (found.members) |member| joined = try checker.join(joined, try loosen(checker, member));
            return joined;
        },
        else => self,
    };
}
