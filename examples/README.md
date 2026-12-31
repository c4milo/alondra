# Examples

Each folder is a Zig project of its own. The commands below need Zig 0.16.0.

| Folder | Shows | Run it in its folder |
| --- | --- | --- |
| [sites](sites) | The smallest host: it runs a file and reads a global variable | `zig build run` |
| [alerts](alerts) | A host with its own types and functions, `load`, limits, a call from Zig to a function of the file, and a check after the run that shows where a wrong alert was declared | `zig build run` |
| [references](references) | A host with `alondra.Handle`: a file uses a network before its ID exists, and a password that the file cannot read | `zig build run` |
| [language](language) | The language and the types, in short Starlark files | `zig build run -- core/strings.star` |

## The language

A line that starts with `#>` shows the output of the code above it. `zig build test` runs every file and compares its
output with these lines. For a failure, `zig build run` also shows
the line of code, and the `#>` lines have only the position and the message.

| File in [language/core](language/core) | Shows |
| --- | --- |
| [control_flow.star](language/core/control_flow.star) | `if`, `for`, `break`, `continue`, `and`, `or`, comparisons, `any`, `all`, and which values are false |
| [functions.star](language/core/functions.star) | Parameters, `*names`, `**labels`, `lambda`, and functions as values |
| [strings.star](language/core/strings.star) | Quotes, slices, formats, every string method, and bytes |
| [numbers.star](language/core/numbers.star) | Integers of any size, floats, division, bits and conversions |
| [math.star](language/core/math.star) | The module `math`: rounding, powers, logarithms and angles |
| [regex.star](language/core/regex.star) | The module `regex`: searches, groups, replacements and splits |
| [lists.star](language/core/lists.star) | Lists, tuples, ranges, `sorted`, `enumerate` and `zip` |
| [dicts.star](language/core/dicts.star) | Dicts and their methods |
| [sets.star](language/core/sets.star) | Sets, their operators and their methods |
| [comprehensions.star](language/core/comprehensions.star) | Lists and dicts from a loop |
| [structs.star](language/core/structs.star) | `struct`, `getattr`, `hasattr`, `dir` and `type` |
| [load.star](language/core/load.star) | Names from [another file](language/core/regions.star) |
| [failures/](language/core/failures) | What a run says when it fails |

[language/options/dialect_options.star](language/options/dialect_options.star) shows the two options that change the language,
`global_reassignment` and `top_level_control`.

## The types

The host turns on the type checker for the files in `language/types` and `language/types_required`. The [README of Alondra](../README.md#types) explains the
types and says what the checker does not see.

| File in [language/types](language/types) | Shows |
| --- | --- |
| [annotations.star](language/types/annotations.star) | The types of parameters, results and variables, unions, and collections |
| [narrowing.star](language/types/narrowing.star) | How a test, such as `if port == None`, tells the checker the type |
| [functions.star](language/types/functions.star) | `typing.Callable`, `typing.Iterable` and `typing.Never` |
| [inference.star](language/types/inference.star) | Types that the checker infers without an annotation |
| [refused/](language/types/refused) | Files that the checker refuses, with its messages. [several.star](language/types/refused/several.star) has more than one error |

In [language/types_required](language/types_required), `Dialect.types` is `.required`.
[strict.star](language/types_required/strict.star) passes, and the files in
[refused/](language/types_required/refused) do not.
