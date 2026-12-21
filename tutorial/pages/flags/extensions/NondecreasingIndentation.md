---
title: "NondecreasingIndentation"
flag: "NondecreasingIndentation"
kind: extension
summary: >-
  Deleted extension, hard-coded off: a nested `do` block is indented further
  than the block around it.
codes:
  - GHC-07626
  - GHC-46537
staging:
  - "-XNoNondecreasingIndentation"
---

## What changed

Under NondecreasingIndentation, a nested `do` block may start at the column
of the block that encloses it. Only the Haskell98 edition includes the
extension. In ghc-condensed it is deleted and off for good, as in every
later edition.

## What to do

- Indent the nested block further, as the [Source
  text](../../transformations/source-text.md) chapter shows in its section
  "Nested blocks at the same column".
- Delete the extension wherever it is named, in either form
  (`NondecreasingIndentation` or `NoNondecreasingIndentation`): in
  `LANGUAGE` pragmas, where ghc-condensed rejects it as an unsupported
  extension (`GHC-46537`), and in `-X` options, including a Cabal file's
  `default-extensions`, where it is an unrecognised flag.

::: {include=nested-block-column}
:::

## Staging with GHC

GHC's `-XNoNondecreasingIndentation` turns the leniency off for a module of
the Haskell98 edition. A pragma that names the extension overrides the
option, so delete such pragmas first.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: Off.
- Editions: Haskell98.
- Stability: Legacy.
- Notes: A nested `do` block must be indented further than its enclosing
  context, as the Haskell 2010 layout rule requires. A Haskell 98 leniency
  that GHC2021 had already dropped.
