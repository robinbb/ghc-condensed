---
title: "GADTSyntax"
flag: "GADTSyntax"
kind: extension
summary: >-
  Deleted extension, hard-coded on: a data type may be declared by the
  signatures of its constructors.
codes:
  - GHC-46537
staging:
  - "-XGADTSyntax"
---

## What changed

GADTSyntax allows the form `data T a where`. GHC2021 and GHC2024 include it.
In ghc-condensed the extension is deleted and its behaviour is always on. A
program needs no rewrite for it.

## What to do

- Delete the extension wherever it is named, in either form (`GADTSyntax` or
  `NoGADTSyntax`): in `LANGUAGE` pragmas, where ghc-condensed rejects it as
  an unsupported extension (`GHC-46537`), and in `-X` options, including a
  Cabal file's `default-extensions`, where it is an unrecognised flag.

## Staging with GHC

GHC's `-XGADTSyntax` turns the extension on for a module that does not have
it. Delete the extension's `LANGUAGE` pragmas before the move to
ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: On.
- Editions: GHC2021, GHC2024; also implied by GADTs.
- Stability: Stable.
- Notes: A data type may always be declared by its constructors' type
  signatures, `data T a where`, and with no constructors at all.
