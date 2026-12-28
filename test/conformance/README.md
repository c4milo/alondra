# Conformance tests

`starlark_go/` holds test files of [starlark-go](https://github.com/google/starlark-go), at version
`v0.0.0-20261221180255-43101ead1d42`. `conformance.zig` splits each one at its `---` lines and runs the parts. A
comment `### "regex"` says that its line fails with a message that matches.

## What we changed

- `assert` is `verify`, because `assert` is a reserved word in the specification.
- Where our message has other words, the comment has them.
- Sets have no order in the specification. The files expected `set >= set` to work, and now expect it to fail.
- An element of a bytes value is an integer, as in the specification.
- A range can be the key of a dict.
- `x == x` is true for a list that holds itself, and `len` works for `"".codepoints()`.
- `sorted` takes `key = None`.
- The tests of host types that starlark-go defines in Go, `hasfields` and `fibonacci`, are gone. So is the file about
  its `module` type.
- The tests of a second `load` of one name, and of `load` after a use of its names, are gone. Alondra runs each `load`
  first.

`conformance.zig` skips the parts with the options `while`, `recursion` and `loadbindsglobally`, which Alondra does not
have.
