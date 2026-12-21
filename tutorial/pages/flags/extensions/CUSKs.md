---
title: "CUSKs"
flag: "CUSKs"
kind: extension
summary: >-
  Deleted extension, hard-coded off: a declaration whose variables all carry
  kinds is no longer taken as its own kind signature.
codes:
  - GHC-25897
  - GHC-46537
staging:
  - "-XNoCUSKs"
---

## What changed

Under CUSKs, GHC takes a type declaration whose variables all carry kind
annotations, a complete user-supplied kind signature, as the statement of
its kind, so that the declaration can use itself at another kind.
Haskell2010 and Haskell98 include the extension; GHC2021 and GHC2024 do not.
In ghc-condensed the extension is deleted and its behaviour is always off.

## What to do

- Write a standalone kind signature, as the [Types and
  signatures](../../transformations/types.md) chapter shows in its section
  "Kind signatures where a complete declaration served".
- Delete the extension wherever it is named, in either form (`CUSKs` or
  `NoCUSKs`): in `LANGUAGE` pragmas, where ghc-condensed rejects it as an
  unsupported extension (`GHC-46537`), and in `-X` options, including a
  Cabal file's `default-extensions`, where it is an unrecognised flag.

::: {include=complete-kind}
:::

## Staging with GHC

GHC's `-XNoCUSKs` turns the extension off for a package of an older edition.
A `CUSKs` pragma in a module overrides the option; delete it, and GHC then
gives the fork's error, `GHC-25897`.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Type Signatures.
- Hard-coded: Off.
- Editions: Haskell98, Haskell2010.
- Stability: Legacy.
- Notes: A complete user-supplied kind signature is never detected; a
  standalone kind signature fixes a kind. The heuristic was fragile and
  GHC2021 had it off.
