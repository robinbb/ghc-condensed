---
title: "GADTs"
flag: "GADTs"
kind: extension
summary: >-
  Deleted extension, hard-coded on: a constructor may refine the type that
  it belongs to.
codes:
  - GHC-46537
staging:
  - "-XGADTs"
---

## What changed

GADTs allows a constructor whose result type is an instance of its data
type, and a match on it that refines types. GHC2024 includes it. In GHC it
implies MonoLocalBinds, which ghc-condensed also has always on. In
ghc-condensed the extension is deleted and its behaviour is always on. The
change that a program can notice comes from there.

## What to do

- If a local binding no longer has the type that its uses need, give it a
  signature, as the [Types and signatures](../../transformations/types.md)
  chapter shows in its section "Local bindings used at two types".
- Delete the extension wherever it is named, in either form (`GADTs` or
  `NoGADTs`): in `LANGUAGE` pragmas, where ghc-condensed rejects it as an
  unsupported extension (`GHC-46537`), and in `-X` options, including a
  Cabal file's `default-extensions`, where it is an unrecognised flag.

## Staging with GHC

GHC's `-XGADTs` turns the extension on for a module that does not have it.
Delete the extension's `LANGUAGE` pragmas before the move to ghc-condensed,
which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: On.
- Editions: GHC2024.
- Stability: Uncategorized; the user's guide lists it as included in
  GHC2024.
- Notes: A constructor's result type may refine the type's parameters, and
  matching on it refines types. GHC2024's choice; MonoLocalBinds, which it
  implied, is already always on.
