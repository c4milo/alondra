//! The fixed limits of alondra. A file that passes one fails with a message. The limits that a host chooses,
//! such as the size of the heap, are in `Options`.

/// The bytes of one source file.
pub const source_bytes_max: usize = 16 << 20;
/// How deep expressions, blocks and functions nest in the source. The parser, the resolver and the compiler
/// call themselves for each level, so this also bounds the stack of the host.
pub const nesting_max: usize = 256;
/// How high the tree of one expression is. Each operator of `a + b + c` adds a level, and so does each
/// clause of a comprehension.
pub const expression_height_max: usize = 1000;
/// The open blocks that the scanner tracks. Each one is a level of indentation.
pub const indentation_max: usize = nesting_max;
/// The parameters of one function, the arguments that the source of one call has, and the variables that a
/// function shares with the functions around it.
pub const parameters_max: usize = 255;
/// The columns of a line that the formatter writes. A comment, or a line without a place to break, can go past them.
pub const line_columns_max: usize = 100;
/// The registers of one function: its variables and the values of its unfinished expressions.
pub const registers_max: usize = 1 << 15;
/// The global variables of one module. The code of a module keeps them in its registers.
pub const globals_max: usize = 1 << 14;
/// The constants of one function, and the functions nested in it.
pub const constants_max: usize = 1 << 22;
/// The instructions of one function. A jump has a signed offset of 24 bits.
pub const instructions_max: usize = 1 << 22;

/// How deep Starlark functions call each other.
pub const frames_max: usize = 256;
/// The registers of all the calls that have not returned.
pub const stack_registers_max: usize = 1 << 17;
/// How deep a built-in function, such as `sorted` with a key, calls back into Starlark.
pub const reentries_max: usize = 16;

/// The bits of one integer.
pub const integer_bits_max: usize = 1 << 15;
/// The left operand of `<<` moves by at most this many bits.
pub const shift_max: usize = 512;
/// How deep values nest when they are compared, hashed or printed.
pub const value_depth_max: usize = 128;
/// The bytes of one string, or of one bytes value.
pub const string_bytes_max: usize = 1 << 30;
/// The elements of one list, tuple, dict or set.
pub const elements_max: usize = 1 << 28;

/// The bytes of one regular expression.
pub const regex_pattern_bytes_max: usize = 4096;
/// The instructions of one compiled regular expression. A repeat such as `x{100}` compiles to 100 copies of `x`,
/// and `\p{L}` to about 1,250 instructions.
pub const regex_instructions_max: usize = 1 << 15;
/// The groups of one regular expression. `\99` is the last one that a replacement can name with two digits.
pub const regex_groups_max: usize = 99;
/// The work that a search does before it counts its steps and looks for a `cancel`, in the units of `Matcher.work` of
/// stdx. With a large pattern, the work for one byte can be more.
pub const regex_work_max: usize = 1 << 16;

/// The bytes of the message of a failure. A longer one is cut.
pub const message_bytes_max: usize = 1024;
/// The texts of an enum that a failure lists. It counts the others.
pub const choice_texts_max: usize = 10;
/// The type errors that a failure lists. It counts the others.
pub const type_errors_max: usize = 64;
/// The calls that a failure lists.
pub const backtrace_max: usize = 32;

/// The parts of one type. `list[int | None]` has four: the list, the union, `int` and `None`. The checker uses
/// `typing.Any` in place of a larger type. An annotation can have half as many names.
pub const type_parts_max: usize = 512;
/// The types of a union that the checker makes. It takes `typing.Any` for a variable that can have more.
pub const union_members_max: usize = 16;
/// The pairs of types that it tries for an operator with a union on each side, before it takes `typing.Any` for the
/// result.
pub const union_pairs_max: usize = 64;
/// How many fields and elements can follow a variable, as in `a.b[0].c`, for a condition to tell the checker its type.
pub const access_path_max: usize = 8;
/// How often the checker reads the body of a loop to find the types that its variables have after some iterations.
pub const loop_passes_max: usize = 4;
/// How deep the loops nest that it follows. The passes over nested loops multiply.
pub const loop_depth_max: usize = 5;

/// The modules that load each other, one inside the other.
pub const load_depth_max: usize = 64;

comptime {
    if (globals_max >= registers_max) @compileError("the globals of a module are registers of its code");
    if (stack_registers_max < 2 * registers_max) @compileError("the stack must hold a call between the two largest functions");
}
