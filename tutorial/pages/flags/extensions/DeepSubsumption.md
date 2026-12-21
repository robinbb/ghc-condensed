---
title: "DeepSubsumption"
flag: "DeepSubsumption"
kind: extension
summary: >-
  Deleted extension, hard-coded off: a function whose `forall` stands after
  an arrow is no longer converted silently to one of an instantiated type.
codes:
  - GHC-83865
  - GHC-46537
staging:
  - "-XNoDeepSubsumption"
---

## What changed

Under DeepSubsumption, GHC accepts an argument whose type differs from the
expected one in the place of a `forall` under an arrow, and eta-expands it
silently. Haskell2010 and Haskell98 include the extension; GHC2021 and
GHC2024 do not. In ghc-condensed the extension is deleted and its behaviour
is always off.

## What to do

- Write the eta-expansion, as the [Types and
  signatures](../../transformations/types.md) chapter shows in its section
  "Functions that deep subsumption converted".
- Delete the extension wherever it is named, in either form
  (`DeepSubsumption` or `NoDeepSubsumption`): in `LANGUAGE` pragmas, where
  ghc-condensed rejects it as an unsupported extension (`GHC-46537`), and in
  `-X` options, including a Cabal file's `default-extensions`, where it is
  an unrecognised flag.

::: {include=deep-subsumption}
:::

## Staging with GHC

GHC's `-XNoDeepSubsumption` turns the extension off for a package of an
older edition. A `DeepSubsumption` pragma in a module overrides the option;
delete it, and GHC then gives the fork's error, `GHC-83865`.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: Off.
- Editions: Haskell98, Haskell2010.
- Stability: Legacy.
- Notes: Subsumption is simple: no eta-expansion to match foralls under
  arrows. Simple subsumption is GHC's direction, and the eta-expansions
  changed semantics.
