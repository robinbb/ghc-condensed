---
title: "-Wincomplete-patterns"
flag: "-Wincomplete-patterns"
kind: warning
summary: >-
  Deleted warning flag. A function, `case`, `\case`, `\cases` or
  multi-way `if` whose alternatives can fail is an error, GHC-62161,
  whatever the flags.
codes:
  - GHC-62161
  - GHC-93741
staging:
  - "-Werror=incomplete-patterns"
---

## What changed

In GHC, `-Wincomplete-patterns` (in `-W`, and so in `-Wall`) warns about
a function whose equations, or a `case`, `\case`, `\cases` or multi-way
`if` whose alternatives, do not cover every value; the program fails at
run time on a value that none of them matches. In ghc-condensed the flag
is deleted and such a match is an error, `GHC-62161`, under `-w` too.

## What to do

- Give each such match the alternative that it lacks: the program's
  real answer when it has one, and otherwise a call of `error`. The
  [Patterns](../../transformations/patterns.md) chapter shows the shapes,
  in its sections "A match that can fail", "Case alternatives" and
  "Guards".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that
  it does not know, with `GHC-93741`.

::: {include=incomplete-equation}
:::

## Staging with GHC

GHC's `-Werror=incomplete-patterns` makes its warning an error with the
fork's code, `GHC-62161`; the [Patterns](../../transformations/patterns.md)
chapter shows GHC's verdicts under it. A module's own `OPTIONS_GHC` pragma
that turns the warning off overrides the option, so delete such pragmas
first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-06.
- Now: Error, no flag.
- Codes: GHC-62161, `DsNonExhaustivePatterns`, an error with the warning's
  message in the contexts the flag covered: the equations of a function, the
  alternatives of a `case`, `\case`, `\cases` or multi-way if, and the
  guards of a pattern binding. The same code stayed a warning under
  `-Wincomplete-uni-patterns` (deleted 2026-12-07) and stays one under
  `-Wincomplete-record-updates`.
- Groups: `-W` (`-Wextra`).
