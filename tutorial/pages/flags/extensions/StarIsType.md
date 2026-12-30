---
title: "StarIsType"
flag: "StarIsType"
kind: extension
summary: >-
  Deleted extension, hard-coded off: `*` is an ordinary type operator, and
  the kind of types is `Type`.
codes:
  - GHC-24180
  - GHC-46537
staging:
  - "-XNoStarIsType"
---

## What changed

Under StarIsType, which every edition of GHC includes, `*` in a type or a
kind means `Type`. In ghc-condensed the extension is deleted and `*` is an
ordinary type operator, which a kind such as `* -> *` uses without its
operands: an error, `GHC-24180`.

## What to do

- Write `Type`, imported from `Data.Kind`, as the [Types and
  signatures](../../transformations/types.md) chapter shows in its section
  "`Type` for `*`".
- Look at each place where the program prints a type or compares its text:
  `show` of a `TypeRep` writes `Type` where GHC writes `*`, and no compiler
  reports it ([A type that the program
  prints](../../transformations/types.md#a-type-that-the-program-prints)).
- Delete the extension wherever it is named, in either form (`StarIsType` or
  `NoStarIsType`): in `LANGUAGE` pragmas, where ghc-condensed rejects it as
  an unsupported extension (`GHC-46537`), and in `-X` options, including a
  Cabal file's `default-extensions`, where it is an unrecognised flag.

::: {include=star-kind}
:::

## Staging with GHC

GHC's `-XNoStarIsType` turns the extension off, and GHC then gives the
fork's error, `GHC-24180`. A `StarIsType` pragma in a module overrides the
option: delete it.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: Off.
- Editions: Haskell98, Haskell2010, GHC2021, GHC2024.
- Stability: Uncategorized; the user's guide lists it as included in all
  four editions.
- Notes: `*` is an ordinary type operator, never `Type`. It clashed with the
  operator and needed a lexer special case; proposal 143 planned to turn it
  off.
