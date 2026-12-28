# Security policy

## How to report a vulnerability

Use GitHub's private vulnerability reports: [open a report](https://github.com/c4milo/alondra/security/advisories/new).
It stays private between you and the maintainer. Do not open a public issue or a pull request for a
vulnerability.

Say which commit you use, what an attacker can do, and how to reproduce it.

## What to expect

One maintainer runs this project. You get an answer within 7 days. Within 30 days you hear whether the
report is confirmed, is not a vulnerability, or needs more information. Advisories credit the reporter,
unless you decline.

## Supported versions

The latest commit of `main` gets fixes. There is no release yet.

## In scope

The library in `src/`. For example:

- A file that ends the process of its host, or that reads or writes outside the heap of its evaluator.
- A file that passes a limit of `Options`, such as `steps_max` or `heap_bytes`.
- A file that changes a value of a module that has ended.

## Out of scope

- `bench/`, `test/`, `tools/` and `examples/`, which are not part of the package.
- One operation that takes long because the host gave a large heap, such as the sort of a very long list. `steps_max`
  does not count all the work inside such an operation. Its time grows with the heap, whose size the host chooses.
- What a function of the host does with its arguments.
