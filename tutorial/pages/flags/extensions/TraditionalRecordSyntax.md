---
title: "TraditionalRecordSyntax"
flag: "TraditionalRecordSyntax"
kind: extension
summary: >-
  Deleted extension, hard-coded on: record syntax is always accepted.
codes:
  - GHC-46537
staging:
  - "-XTraditionalRecordSyntax"
---

## What changed

TraditionalRecordSyntax allows the syntax `C { f = x }`. Every edition of
GHC has it on, and only `NoTraditionalRecordSyntax` turned it off. In
ghc-condensed the extension is deleted and its behaviour is always on. A
program needs no rewrite for it.

## What to do

- Delete the extension wherever it is named, in either form
  (`TraditionalRecordSyntax` or `NoTraditionalRecordSyntax`): in `LANGUAGE`
  pragmas, where ghc-condensed rejects it as an unsupported extension
  (`GHC-46537`), and in `-X` options, including a Cabal file's
  `default-extensions`, where it is an unrecognised flag.

## Staging with GHC

GHC's `-XTraditionalRecordSyntax` turns the extension on for a module that
does not have it. Delete the extension's `LANGUAGE` pragmas before the move
to ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: On.
- Editions: Haskell98, Haskell2010, GHC2021, GHC2024.
- Stability: Stable.
- Notes: Record syntax (`C {f = x}` in declarations, construction, update
  and patterns) is always accepted. Stable and in every edition; none of the
  542 corpus packages turned it off.
