---
title: "TypeSynonymInstances"
flag: "TypeSynonymInstances"
kind: extension
summary: >-
  Deleted extension, hard-coded on: an instance head may mention a type
  synonym.
codes:
  - GHC-46537
staging:
  - "-XTypeSynonymInstances"
---

## What changed

TypeSynonymInstances allows an instance for a synonym, which stands for the
type behind it. GHC2021 and GHC2024 include it. FlexibleInstances implies
it. In ghc-condensed the extension is deleted and its behaviour is always
on. A program needs no rewrite for it.

## What to do

- Delete the extension wherever it is named, in either form
  (`TypeSynonymInstances` or `NoTypeSynonymInstances`): in `LANGUAGE`
  pragmas, where ghc-condensed rejects it as an unsupported extension
  (`GHC-46537`), and in `-X` options, including a Cabal file's
  `default-extensions`, where it is an unrecognised flag.

## Staging with GHC

GHC's `-XTypeSynonymInstances` turns the extension on for a module that does
not have it. Delete the extension's `LANGUAGE` pragmas before the move to
ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Classes & Instances.
- Hard-coded: On.
- Editions: GHC2021, GHC2024; also implied by FlexibleInstances.
- Stability: Stable.
- Notes: An instance head may mention a type synonym, which stands for its
  expansion as everywhere else. Stable and in both editions; the Haskell 98
  rule only rejected programs.
