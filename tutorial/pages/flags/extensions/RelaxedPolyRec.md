---
title: "RelaxedPolyRec"
flag: "RelaxedPolyRec"
kind: extension
summary: >-
  Deleted extension, hard-coded on: a binding with a signature does not tie
  the others of its group together.
codes:
  - GHC-46537
staging:
  - "-XRelaxedPolyRec"
---

## What changed

RelaxedPolyRec leaves bindings that have a type signature out of the
analysis that decides which bindings are checked together. Every edition of
GHC but Haskell98 has it on. In ghc-condensed the extension is deleted and
its behaviour is always on. A program needs no rewrite for it.

## What to do

- Delete the extension wherever it is named, in either form
  (`RelaxedPolyRec` or `NoRelaxedPolyRec`): in `LANGUAGE` pragmas, where
  ghc-condensed rejects it as an unsupported extension (`GHC-46537`), and in
  `-X` options, including a Cabal file's `default-extensions`, where it is
  an unrecognised flag.

## Staging with GHC

GHC's `-XRelaxedPolyRec` turns the extension on for a module that does not
have it. Delete the extension's `LANGUAGE` pragmas before the move to
ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: On.
- Editions: Haskell2010, GHC2021, GHC2024.
- Stability: Uncategorized; the user's guide gives no stability status, only
  its inclusion in Haskell2010, GHC2021 and GHC2024.
- Notes: Dependency analysis always ignores references to variables with
  signatures. Every edition since Haskell 2010 has it on.
