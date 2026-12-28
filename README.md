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
| Give files a function whose parameters are a Zig struct | `evaluator.define_function`, as [Types](#types) shows |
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
| `types` | Type annotations, such as `def f(x: int) -> str:`, and a [check of the types](#types) before a file runs |
| `global_reassignment` | A second value for a global variable |
| `top_level_control` | `if` and `for` outside a function |

These are the main differences from starlark-go. [The README of the conformance tests](test/conformance/README.md) lists
the others that we know:

- `load` runs before the rest of the file, wherever it stands.
- A tab in the indentation is an error.
- `<`, `<=`, `>` and `>=` between two sets fail. Use `issubset` and `issuperset`.
- An element of a bytes value is an integer: `b"a"[0]` is `97`.
- There is no option for `while` or for recursion, and there are no modules `json`, `math` or `time`.

## Types

With `.dialect = .{ .types = .optional }`, Alondra checks the types of a file, and of every file that it loads, before the
first one runs. The annotations are those of starlark-rust:

```python
def backup(site: str, days: list[int], zone: str | None = None) -> str:
    if zone == None:
        zone = "us-east"
    return "%s in %s on %d days" % (site, zone.upper(), len(days))

backup("shop", days = 7)
```

```text
backup.star:6:23: backup: for parameter days: got int, want list[int]
```

The checker follows the code, so it knows that `zone` is a string after the `if`. It finds the types of the variables
itself, and it knows those of the built-in functions and methods.

| Setting | A file |
| --- | --- |
| `.none` | Cannot have annotations. This is the default |
| `.optional` | Can leave out any annotation. The checker refuses only code that fails whenever it runs |
| `.required` | Must give the types of the parameters and of the result of each `def`. The checker refuses code that could fail for one of the types that a value can have |

The types are `None`, `bool`, `int`, `float`, `str`, `bytes`, `range`, `struct`, `list[T]`, `set[T]`, `dict[K, V]`,
`tuple[A, B]`, `tuple[T, ...]`, `typing.Iterable[T]`, `typing.Callable[[A, B], R]`, `typing.Any`, and `A | B` for a value of
either type.

A host declares its own types and functions as Zig structs. The fields of the last parameter become the named parameters
of the function, a field with a default is optional, and an enum takes one of a few strings:

```zig
const Scheme = enum { http, https };
const Site = struct { name: []const u8, port: ?u16 = null, scheme: Scheme = .https };

fn add_site(sites: *Sites, evaluator: *alondra.Evaluator, site: Site) alondra.Error!void {
    if (!sites.add(site)) return evaluator.fail("site: {s} exists already", .{site.name});
}

try evaluator.define_type(Scheme);
try evaluator.define_function("site", &sites, add_site);
```

A file with `site(name = "shop", scheme = "htps")` then fails with `"htps" is not a Scheme (did you mean "https"?)`.
`define_type` lets annotations use the name of a Zig type. For a struct it also defines a function of that name, which makes
a value of the type.

Two things can still go wrong when a file runs. A value of `typing.Any` can have any type, and nothing checks it when it
goes to a variable or a parameter with an annotation. A `list[int]` is accepted as a `list[int | None]`, so a function can
add `None` to the list of its caller. A function from `define_function` checks every value that it gets.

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
what we changed in them. It runs them once more with the type checker, which must accept all the code in them that works. Other tests cover the Zig
API: modules, limits, failures, and calls in both directions.

## Contributing

Bug reports, questions and pull requests are welcome. [CONTRIBUTING.md](CONTRIBUTING.md) explains how to check a
change and where things are. Please follow the [code of conduct](CODE_OF_CONDUCT.md), and report security bugs in
private, as [SECURITY.md](SECURITY.md) describes.

## License

[Apache 2.0](LICENSE). The test files in [test/conformance/starlark_go](test/conformance/starlark_go) come from
starlark-go and keep [its license](test/conformance/starlark_go/LICENSE).
