---
title: "ExistentialQuantification"
flag: "ExistentialQuantification"
kind: extension
summary: >-
  Deleted extension, hard-coded on: a constructor may have type variables of
  its own, and a context.
codes:
  - GHC-46537
staging:
  - "-XExistentialQuantification"
---

## What changed

ExistentialQuantification allows a data constructor to bind type variables
that its type does not mention. GHC2021 and GHC2024 include it. In
ghc-condensed the extension is deleted and its behaviour is always on. A
program needs no rewrite for it.

## What to do

- Delete the extension wherever it is named, in either form
  (`ExistentialQuantification` or `NoExistentialQuantification`): in
  `LANGUAGE` pragmas, where ghc-condensed rejects it as an unsupported
  extension (`GHC-46537`), and in `-X` options, including a Cabal file's
  `default-extensions`, where it is an unrecognised flag.

## Staging with GHC

GHC's `-XExistentialQuantification` turns the extension on for a module that
does not have it. Delete the extension's `LANGUAGE` pragmas before the move
to ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: On.
- Editions: GHC2021, GHC2024.
- Stability: Stable.
- Notes: A data constructor may always have existential type variables and a
  context, in Haskell 98 syntax as in GADT syntax. With GADTs always on, the
  extension switched nothing on.
