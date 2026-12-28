# Alondra

[![CI](https://github.com/c4milo/alondra/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/c4milo/alondra/actions/workflows/ci.yml?query=branch%3Amain)
[![Zig 0.16.0](https://img.shields.io/badge/zig-0.16.0-f7a41d.svg)](https://ziglang.org/download/)
[![License: Apache 2.0](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)

Alondra is a [Starlark](https://github.com/bazelbuild/starlark) interpreter for Zig programs. Starlark is a small
language with the syntax of Python, made for configuration. The users of your program write files like this one:

```python
def site(name, region, copies = 2):
    if copies < 1:
        fail("site %s has no copies" % name)
    return struct(name = name, region = region, copies = copies)

regions = ["us-east", "eu-west"]

sites = [site("shop-" + region, region) for region in regions]
sites.append(site("docs", "us-east", copies = 1))
```

A Starlark file cannot open a file, reach the network, read the clock or start a thread. Functions cannot call
themselves, and there is no `while`. The same file and the same loaded modules always give the same values.

> [!WARNING]
> Alondra is new. Until version 1.0, names in its Zig API can change.

## Use it

```sh
zig fetch --save git+https://github.com/c4milo/alondra
```

In `build.zig`:

```zig
const alondra = b.dependency("alondra", .{ .target = target, .optimize = optimize });
exe.root_module.addImport("alondra", alondra.module("alondra"));
```

Then run a file and read its global variables:

```zig
var evaluator: alondra.Evaluator = undefined;
try evaluator.init(gpa, .{ .heap_bytes = 16 << 20 });
defer evaluator.deinit(gpa);
try evaluator.define("struct", alondra.struct_constructor());

const module = evaluator.evaluate("sites.star", source) catch {
    std.debug.print("{f}", .{evaluator.failure});
    return error.InvalidConfiguration;
};
const sites = module.get("sites") orelse return error.MissingSites;
```

[examples/sites](examples/sites) is the whole program. With `copies = 0` in the last line of the file, it prints:

```text
sites.star:3:13: fail: site docs has no copies
  sites.star:3:13: in site
  sites.star:9:18: in <toplevel>
```

## What a host can do

| To | Use |
| --- | --- |
| Give files a name of your own, such as `struct` or a function in Zig | `evaluator.define` |
| Let files `load` other files | `Options.loader`, which returns the source of a module |
| Take the output of `print` | `Options.printer` |
| Stop a run that takes too long | `Options.steps_max` counts calls, loop turns and the elements that built-in functions read |
| Limit the memory of a run | `Options.heap_bytes` |
| Call a function that a file defines | `evaluator.call` |
| Run many files, each with nothing left from the last | `evaluator.reset`, which removes the names of `define` too |

Alondra allocates memory in `Evaluator.init` and never again. The values of a run fill one block, which nothing
frees until `reset` or `deinit`. This makes allocation cheap, but a loop that builds and drops many large values
needs a large block. A run that fills its block fails with a message, as it does at every other limit.

## The language

Alondra follows the [specification of starlark-go](https://github.com/google/starlark-go/blob/master/doc/spec.md),
with sets and floats. Three options of `Options.dialect` are off by default:

| Option | Allows |
| --- | --- |
| `types` | Type annotations, such as `def f(x: int) -> str:`. Nothing checks them yet |
| `global_reassignment` | A second value for a global variable |
| `top_level_control` | `if` and `for` outside a function |

These are the main differences from starlark-go. [The README of the conformance tests](test/conformance/README.md) lists
the others that we know:

- `load` runs before the rest of the file, wherever it stands.
- A tab in the indentation is an error.
- `<`, `<=`, `>` and `>=` between two sets fail. Use `issubset` and `issuperset`.
- An element of a bytes value is an integer: `b"a"[0]` is `97`.
- There is no option for `while` or for recursion, and there are no modules `json`, `math` or `time`.

## Speed

Alondra is faster than [starlark-rust](https://github.com/facebook/starlark-rust) 0.14.3 in each file of
[bench/scripts](bench/scripts). Both parse the file and run it. The times are from a virtual machine with an Intel
Xeon at 2.30 GHz, and yours will differ:

| File | What it does most | Alondra | starlark-rust | Ratio |
| --- | --- | --- | --- | --- |
| `declarations` | 3,000 declarations of a resource, as in a real configuration | 6.2 ms | 20.6 ms | 3.3x |
| `calls` | Function calls | 35.1 ms | 95.8 ms | 2.7x |
| `nbody` | Floats | 20.0 ms | 47.3 ms | 2.4x |
| `loop` | Integers and conditions | 61.0 ms | 142.6 ms | 2.3x |
| `lists` | Lists and comprehensions | 16.9 ms | 34.4 ms | 2.0x |
| `sort` | `sorted`, with and without a key | 16.9 ms | 27.8 ms | 1.6x |
| `strings` | Formats, splits and joins | 24.8 ms | 44.3 ms | 1.8x |
| `dicts` | Lookups and inserts | 15.8 ms | 18.8 ms | 1.2x |

Alondra was built with `ReleaseSafe`, which keeps its checks. `bench/compare.sh` repeats the measurement and says how
it takes each number.

## How it is tested

`zig build test` runs starlark-go's test files for the core language. [Their README](test/conformance/README.md) lists
what we changed in them. It also runs tests of the Zig API: modules, limits, failures and calls in both directions.

## Contributing

Bug reports, questions and pull requests are welcome. [CONTRIBUTING.md](CONTRIBUTING.md) explains how to check a
change and where things are. Please follow the [code of conduct](CODE_OF_CONDUCT.md), and report security bugs in
private, as [SECURITY.md](SECURITY.md) describes.

## License

[Apache 2.0](LICENSE). The test files in [test/conformance/starlark_go](test/conformance/starlark_go) come from
starlark-go and keep [its license](test/conformance/starlark_go/LICENSE).
