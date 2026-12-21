---
title: "FlexibleInstances"
flag: "FlexibleInstances"
kind: extension
summary: >-
  Deleted extension, hard-coded on: an instance head may be any type.
codes:
  - GHC-46537
staging:
  - "-XFlexibleInstances"
---

## What changed

FlexibleInstances allows an instance such as `C (Maybe Int)`. GHC2021 and
GHC2024 include it. The rules that keep instance resolution finite still
apply. In ghc-condensed the extension is deleted and its behaviour is always
on. A program needs no rewrite for it.

## What to do

- Delete the extension wherever it is named, in either form
  (`FlexibleInstances` or `NoFlexibleInstances`): in `LANGUAGE` pragmas,
  where ghc-condensed rejects it as an unsupported extension (`GHC-46537`),
  and in `-X` options, including a Cabal file's `default-extensions`, where
  it is an unrecognised flag.

## Staging with GHC

GHC's `-XFlexibleInstances` turns the extension on for a module that does
not have it. Delete the extension's `LANGUAGE` pragmas before the move to
ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Classes & Instances.
- Hard-coded: On.
- Editions: GHC2021, GHC2024; also implies TypeSynonymInstances.
- Stability: Stable.
- Notes: An instance head may be any type, `C (Maybe Int)` or `C [a]` as
  well as `C (T a b)`; the termination rules still apply. Stable, in both
  editions and, with TypeSynonymInstances, named by 246 of the 542 corpus
  packages.
