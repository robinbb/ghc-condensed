---
title: "NPlusKPatterns"
flag: "NPlusKPatterns"
kind: extension
summary: >-
  Deleted extension, hard-coded off: there are no `n+k` patterns.
codes:
  - GHC-07626
  - GHC-46537
staging:
  - "-XNoNPlusKPatterns"
---

## What changed

An `n+k` pattern, `(n + 1)`, matches a number that is at least 1 and binds
`n` to the number less 1. Only the Haskell98 edition includes the extension.
In ghc-condensed it is deleted and off for good.

## What to do

- Bind the number, test it with a guard and subtract, as the
  [Patterns](../../transformations/patterns.md) chapter shows in its section
  "n+k patterns".
- Delete the extension wherever it is named, in either form
  (`NPlusKPatterns` or `NoNPlusKPatterns`): in `LANGUAGE` pragmas, where
  ghc-condensed rejects it as an unsupported extension (`GHC-46537`), and in
  `-X` options, including a Cabal file's `default-extensions`, where it is
  an unrecognised flag.

::: {include=n-plus-k}
:::

## Staging with GHC

GHC's `-XNoNPlusKPatterns` turns the patterns off for a module of the
Haskell98 edition. A pragma that names the extension overrides the option,
so delete such pragmas first.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: Off.
- Editions: Haskell98.
- Stability: Legacy.
- Notes: An `n+k` pattern is a parse error, as in Haskell 2010. Only the
  Haskell98 edition enabled it, and no corpus package writes one.
