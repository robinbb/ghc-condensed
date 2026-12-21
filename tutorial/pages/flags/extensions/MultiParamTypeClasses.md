---
title: "MultiParamTypeClasses"
flag: "MultiParamTypeClasses"
kind: extension
summary: >-
  Deleted extension, hard-coded on: a class may have any number of
  parameters.
codes:
  - GHC-46537
staging:
  - "-XMultiParamTypeClasses"
---

## What changed

MultiParamTypeClasses allows a class with several parameters, or with none.
GHC2021 and GHC2024 include it. In ghc-condensed the extension is deleted
and its behaviour is always on. A program needs no rewrite for it.

## What to do

- Delete the extension wherever it is named, in either form
  (`MultiParamTypeClasses` or `NoMultiParamTypeClasses`): in `LANGUAGE`
  pragmas, where ghc-condensed rejects it as an unsupported extension
  (`GHC-46537`), and in `-X` options, including a Cabal file's
  `default-extensions`, where it is an unrecognised flag.

## Staging with GHC

GHC's `-XMultiParamTypeClasses` turns the extension on for a module that
does not have it. Delete the extension's `LANGUAGE` pragmas before the move
to ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Classes & Instances.
- Hard-coded: On.
- Editions: GHC2021, GHC2024; also implied by FunctionalDependencies.
- Stability: Stable.
- Notes: A class may have any number of parameters. Standard practice;
  GHC2021 enables it.
