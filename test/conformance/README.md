# Conformance tests

`starlark_go/` holds test files of [starlark-go](https://github.com/google/starlark-go), at version
`v0.0.0-20261221180255-43101ead1d42`. `conformance.zig` splits each file at its `---` lines and runs the parts. A
comment `### "regex"` means that its line must fail with a message that matches.

## What we changed

"The specification" is that of [bazelbuild/starlark](https://github.com/bazelbuild/starlark/blob/master/spec.md).

- `assert` is `verify`, because `assert` is a reserved word in the specification.
- Where our message has other words, the test expects ours.
- The specification gives sets no order. The files expected `set >= set` to work, and now expect it to fail.
- An element of a bytes value is an integer, as in the specification.
- A range can be the key of a dict. `[] in {}` fails, because a list cannot be a key.
- `x == x` is true for a list that holds itself, and `len` works for `"".codepoints()`.
- `sorted` takes `key = None`, and `1 << 512` works.
- A tab in the indentation is an error.
- The parser stops at the first wrong parameter of a function, so some tests expect one error where they expected
  several, or none.
- The tests of `hasfields` and `fibonacci`, two types that starlark-go's test program defines in Go, are gone or use
  `struct`.
- The files about starlark-go's own modules and types, such as `json.star`, `time.star` and `module.star`, are not here.
  `math.star` is here, because Alondra has that module.
- An integer that is too large for a float is an error for each function of `math` except `ceil` and `floor`. In
  starlark-go, the function reads it as infinity.
- The tests of a second `load` of one name, and of `load` after a use of its names, are gone. Alondra runs each `load`
  first.

`conformance.zig` skips the parts with the options `while`, `recursion` and `loadbindsglobally`, which Alondra does not
have.

`conformance.zig` first runs each file with `Dialect.types` as `.none`, because starlark-go has no type checker. It
checks the files of `starlark_go/starlark/` a second time with `.optional`, the default. The checker may refuse only a
line that must fail. `failing_code` in `conformance.zig` lists how to recognize one.
