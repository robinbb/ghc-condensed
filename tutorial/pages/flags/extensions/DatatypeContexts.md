---
title: "DatatypeContexts"
flag: "DatatypeContexts"
kind: extension
summary: >-
  Deleted extension, hard-coded off: a data declaration has no context.
codes:
  - GHC-87429
  - GHC-46537
staging:
  - "-XNoDatatypeContexts"
---

## What changed

DatatypeContexts allows `data Ord a => Range a = ..`, whose context only
makes each construction and match ask for the constraint. The editions
Haskell98 and Haskell2010 include the extension, which GHC calls deprecated.
In ghc-condensed it is deleted and off for good.

## What to do

- Delete the context, as the [Syntax and
  literals](../../transformations/syntax.md) chapter shows in its section
  "Datatype contexts".
- Delete the extension wherever it is named, in either form
  (`DatatypeContexts` or `NoDatatypeContexts`): in `LANGUAGE` pragmas, where
  ghc-condensed rejects it as an unsupported extension (`GHC-46537`), and in
  `-X` options, including a Cabal file's `default-extensions`, where it is
  an unrecognised flag.

::: {include=datatype-context}
:::

## Staging with GHC

GHC's `-XNoDatatypeContexts` turns the contexts off for a module of the two
oldest editions, and GHC then gives the fork's error, `GHC-87429`. A pragma
that names the extension overrides the option, so delete such pragmas first.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: Off.
- Editions: Haskell98, Haskell2010.
- Stability: Legacy; the user's guide marked it Deprecated.
- Notes: A data declaration never has a context. A long-deprecated
  misfeature: the context only burdened construction sites.
