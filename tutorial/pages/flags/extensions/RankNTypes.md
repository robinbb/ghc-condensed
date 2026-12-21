---
title: "RankNTypes"
flag: "RankNTypes"
kind: extension
summary: >-
  Deleted extension, hard-coded on: a type may have a `forall` anywhere.
codes:
  - GHC-46537
staging:
  - "-XRankNTypes"
---

## What changed

RankNTypes allows a function that takes a polymorphic argument. GHC2021 and
GHC2024 include it. In ghc-condensed the extension is deleted and its
behaviour is always on. A program needs no rewrite for it.

## What to do

- Delete the extension wherever it is named, in either form (`RankNTypes` or
  `NoRankNTypes`): in `LANGUAGE` pragmas, where ghc-condensed rejects it as
  an unsupported extension (`GHC-46537`), and in `-X` options, including a
  Cabal file's `default-extensions`, where it is an unrecognised flag.

## Staging with GHC

GHC's `-XRankNTypes` turns the extension on for a module that does not have
it. Delete the extension's `LANGUAGE` pragmas before the move to
ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: On.
- Editions: GHC2021, GHC2024; also implied by ImpredicativeTypes.
- Stability: Stable.
- Notes: A type may have any rank. Higher-rank types are everywhere and
  GHC2021 enables them; the rank-1 restriction protected nothing.
