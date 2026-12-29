# alondra rules

alondra is an interpreter of Starlark, as a library in Zig 0.16. It is a general product: it names no program that
uses it.

## Read before you change behaviour

- `REVIEW.md`, before you review a pull request or ask for a review: who reviews what, and what stops
  a merge.
- `README.md`: what a host can do, and where the language differs from starlark-go.
- `src/value/heap.zig`: how memory works. Nothing is freed, and to freeze a module is to move one address.
- `src/run/dispatch.zig`: how instructions run, and why a slow case has a handler of its own.
- `test/conformance/README.md`: which tests of starlark-go we run, and what we changed in them.

## Non-negotiables

1. **The same input gives the same values.** No clock, no random number, and no address in what a file can see.
2. **No I/O and no thread.** The host gives the source of each module.
3. **No allocation after `Evaluator.init`.** A run that fills its heap fails.
4. **No input ends the process.** Each recursion and each buffer has a limit in `src/limits.zig`, and a file that
   passes it gets a failure with its position.
5. **Faster than starlark-rust.** Run `bench/compare.sh` after a change to the loop, the values or the methods.
6. **The library depends on stdx alone.**

## Conventions

- Use stdx before Zig's `std`.
- A failure has the words of starlark-go where it has a message for the case, because users know them.
- A function and a `test` block have a cognitive complexity of 15 or less. Split it, and never raise the limit.
- An assertion checks what our own code guarantees. It ends the process, so no mistake in a Starlark file may reach
  one. Such a mistake gets a failure with a message.
- A hand-written file has 500 lines or fewer.
- Use the standard term. Before you name a thing, look up its term in the specification or in the literature on
  compilers. Make up a word only when no term exists.
- A name says what the thing is, and does not repeat the module that it is read through.
- An `@import` binds the file's own name, with `_module` after it when code uses the plain name for a value.
- The prose of documents and comments is Simplified Technical English: short sentences, the active voice, no metaphor.
- A commit message is a Conventional Commit, with a subject of 72 columns or fewer and a body of 100 words or
  fewer that says why. It names no AI tool.
- Run `zig build test` before each commit, in Debug and with `-Doptimize=ReleaseSafe`. The loop of
  `src/run/dispatch.zig` differs between the two on x86-64 Linux.
- Run `zig build prove -Dsapo` too after a change to code that a `src/*_proofs.zig` covers.

## Ask before

- You change a limit, a public name or what the language accepts.
- You add a dependency.
- You weaken an assertion or a test.
