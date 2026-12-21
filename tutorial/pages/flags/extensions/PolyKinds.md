---
title: "PolyKinds"
flag: "PolyKinds"
kind: extension
summary: >-
  Deleted extension, hard-coded on: a kind that a declaration leaves open is
  generalised, not taken to be `Type`.
codes:
  - GHC-39999
  - GHC-46537
staging:
  - "-XPolyKinds"
---

## What changed

Under PolyKinds, a type parameter whose kind nothing fixes takes any kind.
GHC2021 and GHC2024 include the extension; Haskell2010 and Haskell98 do not,
and there the parameter has the kind `Type`. In ghc-condensed the extension
is deleted and its behaviour is always on.

A module of an older edition can stop typechecking where an instance, a
deriving clause, an `hs-boot` file or a `Typeable` constraint relied on the
kind `Type`.

## What to do

- Write the kind at the declaration, or in the instance head, as the [Types
  and signatures](../../transformations/types.md) chapter shows in its
  section "Kinds that are now generalised".
- Delete the extension wherever it is named, in either form (`PolyKinds` or
  `NoPolyKinds`): in `LANGUAGE` pragmas, where ghc-condensed rejects it as
  an unsupported extension (`GHC-46537`), and in `-X` options, including a
  Cabal file's `default-extensions`, where it is an unrecognised flag.

::: {include=generalised-kind}
:::

## Staging with GHC

GHC's `-XPolyKinds` turns the extension on for a module of an older edition,
and GHC then reports what the fork reports. Delete the extension's
`LANGUAGE` pragmas before the move to ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: On.
- Editions: GHC2021, GHC2024.
- Stability: Stable.
- Notes: Kinds are always generalised. The default since GHC2021; the
  monomorphic path was a second route through kind inference.
