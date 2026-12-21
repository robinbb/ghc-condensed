---
title: "ExplicitForAll"
flag: "ExplicitForAll"
kind: extension
summary: >-
  Deleted extension, hard-coded on: `forall` is always a keyword in types.
codes:
  - GHC-46537
staging:
  - "-XExplicitForAll"
---

## What changed

ExplicitForAll allows `forall` in a type. GHC2021 and GHC2024 include it. In
ghc-condensed the extension is deleted and its behaviour is always on. The
program compiles as before, with one more keyword in its types.

## What to do

- Delete the extension wherever it is named, in either form
  (`ExplicitForAll` or `NoExplicitForAll`): in `LANGUAGE` pragmas, where
  ghc-condensed rejects it as an unsupported extension (`GHC-46537`), and in
  `-X` options, including a Cabal file's `default-extensions`, where it is
  an unrecognised flag.

## Staging with GHC

GHC's `-XExplicitForAll` turns the extension on for a module that does not
have it. Delete the extension's `LANGUAGE` pragmas before the move to
ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Type Signatures.
- Hard-coded: On.
- Editions: GHC2021, GHC2024; also implied by RankNTypes,
  ScopedTypeVariables, LiberalTypeSynonyms, ExistentialQuantification and
  QuantifiedConstraints.
- Stability: Stable.
- Notes: `forall` is always a keyword in types. Nearly every type-level
  extension implied it; the only cost is that `forall` cannot name a type
  variable.
