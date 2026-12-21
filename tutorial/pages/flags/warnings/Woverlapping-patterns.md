---
title: "-Woverlapping-patterns"
flag: "-Woverlapping-patterns"
kind: warning
summary: >-
  Deleted warning flag. A clause that earlier clauses make unreachable is
  an error, GHC-53633, and a right-hand side that the checker proves
  inaccessible is one too, GHC-94210, whatever the flags.
codes:
  - GHC-53633
  - GHC-94210
  - GHC-93741
staging:
  - "-Werror=overlapping-patterns"
---

## What changed

In GHC, `-Woverlapping-patterns` (on by default) warns about a clause
that earlier clauses make unreachable, and about a right-hand side that
the pattern-match checker proves inaccessible. In ghc-condensed the flag
is deleted, and these are errors, `GHC-53633` and `GHC-94210`, under
`-w` too.

## What to do

- Delete the clause that can never be reached. When a missing case was
  added after a clause that already matches every value, move it before
  that clause or drop it, as the
  [Patterns](../../transformations/patterns.md) chapter explains in its
  section "A match that can fail".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that
  it does not know, with `GHC-93741`.

::: {include=redundant-after-wildcard}
:::

## Staging with GHC

GHC's `-Werror=overlapping-patterns` makes its warning an error with the
fork's code, `GHC-53633`; the [Patterns](../../transformations/patterns.md)
chapter's section "A match that can fail" shows GHC's verdicts under it. A
module's own `OPTIONS_GHC` pragma that turns the warning off overrides the
option, so delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-05.
- Now: Error, no flag.
- Codes: GHC-53633, `DsOverlappingPatterns` (a clause that earlier clauses
  make unreachable) and GHC-94210, `DsInaccessibleRhs` (a right-hand side
  the checker proves inaccessible), errors with the warning's messages. The
  checker now runs on every module; record updates and derived code stay
  exempt.
- Groups: `-Wdefault`.
