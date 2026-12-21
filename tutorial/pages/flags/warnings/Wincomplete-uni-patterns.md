---
title: "-Wincomplete-uni-patterns"
flag: "-Wincomplete-uni-patterns"
kind: warning
summary: >-
  Deleted warning flag. A lambda, a pattern binding or a lazy pattern
  that can fail to match is an error, GHC-62161, whatever the flags.
codes:
  - GHC-62161
  - GHC-93741
---

## What changed

In GHC, `-Wincomplete-uni-patterns` (in `-Wall`) warns about a lambda,
a pattern binding or a lazy pattern whose pattern does not cover every
value; the program fails at run time when the match fails. In
ghc-condensed the flag is deleted and such a pattern is an error,
`GHC-62161`, under `-w` too.

## What to do

- Give the match a second alternative: a lambda becomes a `\case`, a
  pattern binding binds its variable to a `case`, and a lazy pattern
  becomes a variable matched in a `where` binding. The
  [Patterns](../../transformations/patterns.md) chapter shows each, in its
  sections "Lambdas", "Pattern bindings" and "Lazy patterns".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that
  it does not know, with `GHC-93741`.

::: {include=incomplete-lambda}
:::

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-07.
- Now: Error, no flag.
- Codes: GHC-62161, `DsNonExhaustivePatterns`, an error with the warning's
  message in the contexts the flag covered: a lambda, a pattern binding and
  a lazy pattern. The same code stays a warning only under
  `-Wincomplete-record-updates`.
- Groups: `-Wall`.
