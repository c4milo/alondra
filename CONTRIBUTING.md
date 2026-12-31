# Contributing

Bug reports, questions and pull requests are welcome.

## Before you write code

- **A small fix** needs no issue. Open the pull request.
- **A change of a public name, a limit, the language or a dependency** needs an issue first.
- **A security bug** goes through the private route of [SECURITY.md](SECURITY.md), not an issue or a pull request.

## Check a change

You need Zig 0.16.0 and git. The first build fetches the other tools.

```sh
zig build test
zig build test -Doptimize=ReleaseSafe
(cd examples/sites && zig build run)
(cd examples/alerts && zig build run)
(cd examples/references && zig build run)
(cd examples/language && zig build test)
```

The first command runs the tests, the lint and the format check. It also checks the output of the `alerts`,
`language` and `references` [examples](examples/README.md), and runs `alondra fmt --check` and `alondra lint` on the
Starlark files in `examples` and `bench/scripts`. To format these files, run
`zig build alondra -- fmt examples bench/scripts`.

The second command matters because the interpreter's loop can differ. On x86-64 Linux, Zig's Debug mode uses a compiler
backend without tail calls, so a plain loop starts each instruction. The last four commands build each example as a
program that depends on alondra.

`zig build test -Dtest-filter="limits"` runs only the tests with that text in their name.

After a change to code that a `src/*_proofs.zig` covers, run `zig build prove -Dsapo`. It fetches sapo and a model
checker, and takes a few minutes. `zig build prove -Dsapo -- heap_proofs` runs the proofs of one file.

After a change to speed, compare with the commit before it. `bench/compare.sh` measures against starlark-rust and needs
cargo. `zig build run-file -Doptimize=ReleaseSafe -- --times 5 <file>` measures one file.

## What a change needs

- **A test that fails without it.** A change of the language goes into the conformance tests, and a change of the Zig
  API into [test/library_test.zig](test/library_test.zig). A change of the type checker goes into
  [test/types_test.zig](test/types_test.zig), or into [test/type_errors_test.zig](test/type_errors_test.zig) when it
  is about several errors in one run. A change of `Failure.render` goes into
  [test/failure_render_test.zig](test/failure_render_test.zig), a change of the parts or the range of a failure into
  [test/failure_parts_test.zig](test/failure_parts_test.zig), and a change of `Tokenizer` into
  [test/tokenizer_test.zig](test/tokenizer_test.zig). A change of `capture_trace` goes into
  [test/stack_trace_test.zig](test/stack_trace_test.zig). A change of `define_function` or `define_type` goes into
  [test/host_types_test.zig](test/host_types_test.zig), one of `create_module` into
  [test/host_function_module_test.zig](test/host_function_module_test.zig), a change of how a host uses tagged unions into
  [test/host_union_test.zig](test/host_union_test.zig), one of `evaluate_and_call` into
  [test/host_call_test.zig](test/host_call_test.zig), and a change of `Handle` into
  [test/handle_test.zig](test/handle_test.zig). A change of the steps of the hash table goes into
  [test/table_steps_test.zig](test/table_steps_test.zig), and a change of the steps for the entries that an operation
  reads into [test/scan_steps_test.zig](test/scan_steps_test.zig). A change of a function of `math` goes into
  [test/math_test.zig](test/math_test.zig), one of `regex` into
  [test/regex_test.zig](test/regex_test.zig), a change of the formatter into
  [test/format_test.zig](test/format_test.zig), a change of the cognitive complexity scores into
  [test/complexity_test.zig](test/complexity_test.zig), and a change of the other rules of the linter into
  [test/lint_test.zig](test/lint_test.zig). [test/math_values.py](test/math_values.py)
  calculates the exact results that `test/math_test.zig` compares with, and says how to run it.
- **No I/O, no clock and no thread** in `src/`, and no allocation outside `Evaluator.init`. The lint refuses the parts
  of Zig's `std` for these.
- **A limit with a name** in [src/limits.zig](src/limits.zig) for each recursion and each buffer.
- **Assertions** where a function relies on what other code of alondra did. They stay on in `ReleaseSafe`. A failed one
  ends the process, so a mistake in a Starlark file gets a failure with a message instead.
- **Small pieces.** A function scores 15 or less on cognitive complexity, and a file has 500 lines or fewer.
  Split it, and do not raise the limit.

## Commits

- The subject is `type: description` or `type(scope): description`, in 72 columns or fewer, such as
  `fix: refuse a float in the base of int`.
- The type is `feat`, `fix`, `docs`, `test`, `refactor`, `perf`, `build`, `ci` or `chore`.
- The body says why.
- A message names no AI tool, and it has no `Co-Authored-By` line.
- `zig build hooks` makes git check the messages and run the lint before each push.

## Where things are

A Starlark file passes through the parser in `src/syntax/`, the resolver in `src/compile/`, the type checker in
`src/check/` unless `Dialect.types` is `.none`, the compiler in `src/compile/`, and `src/run/`:

| Path | Holds |
| --- | --- |
| [src/syntax/](src/syntax) | The tokenizer, the scanner and the parser, which make a syntax tree |
| [src/compile/](src/compile) | The resolver, which finds the variable of each name, and the compiler to instructions |
| [src/types/](src/types) | The types, the reader of annotations, and what operators do with types |
| [src/check/](src/check) | The type checker, which reads the syntax tree |
| [src/host/](src/host) | The conversion between Zig values and Starlark values, for `define_function`, `define_type` and `evaluate_and_call` |
| [src/run/](src/run) | The evaluator, the handler of each instruction, and the operators |
| [src/format/](src/format) | The formatter, which works on the tokens of a file and not on its syntax tree |
| [src/lint/](src/lint) | The linter and the score of cognitive complexity, which read the syntax tree |
| [src/builtin/](src/builtin) | The global functions and the methods of the types |
| [src/math/](src/math) | The functions of `math`, which use no math library of the system |
| [src/value/](src/value) | The values, the heap that holds them, and the hash table of dicts and sets |
| `src/*_proofs.zig` | The proofs, for `zig build prove -Dsapo` |
| [command/](command) | The program `alondra`, with a file for each command |
| [test/](test) | The conformance tests, and the tests of the Zig API |
| [bench/](bench) | The files that measure speed, and the comparison with starlark-rust |
| [build/](build) and [tools/](tools) | The steps of the build, the linters, and the script that installs Zig in CI |
| [examples/](examples) | Programs that use alondra, and Starlark files that show the language and the types |
