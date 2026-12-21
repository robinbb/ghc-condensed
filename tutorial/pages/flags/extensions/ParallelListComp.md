---
title: "ParallelListComp"
flag: "ParallelListComp"
kind: extension
summary: >-
  Deleted extension, hard-coded on: a list comprehension may have parallel
  branches.
codes:
  - GHC-46537
staging:
  - "-XParallelListComp"
---

## What changed

ParallelListComp allows `[(x, y) | x <- xs | y <- ys]`, which walks both
lists together. It is in no edition of GHC. In ghc-condensed the extension
is deleted and its behaviour is always on. A program needs no rewrite for
it.

## What to do

- Delete the extension wherever it is named, in either form
  (`ParallelListComp` or `NoParallelListComp`): in `LANGUAGE` pragmas, where
  ghc-condensed rejects it as an unsupported extension (`GHC-46537`), and in
  `-X` options, including a Cabal file's `default-extensions`, where it is
  an unrecognised flag.

## Staging with GHC

GHC's `-XParallelListComp` turns the extension on for a module that does not
have it. Delete the extension's `LANGUAGE` pragmas before the move to
ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: On.
- Editions: none; implied by MonadComprehensions.
- Stability: Stable.
- Notes: A list comprehension may have parallel branches. The syntax
  collides with nothing; turning it on only accepts more programs.
