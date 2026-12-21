---
title: "FlexibleContexts"
flag: "FlexibleContexts"
kind: extension
summary: >-
  Deleted extension, hard-coded on: a class constraint may have any types as
  arguments.
codes:
  - GHC-46537
staging:
  - "-XFlexibleContexts"
---

## What changed

FlexibleContexts allows a constraint such as `Eq [a]`, where Haskell 98
allows only `Eq a`. GHC2021 and GHC2024 include it. In ghc-condensed the
extension is deleted and its behaviour is always on. A program needs no
rewrite for it.

## What to do

- Delete the extension wherever it is named, in either form
  (`FlexibleContexts` or `NoFlexibleContexts`): in `LANGUAGE` pragmas, where
  ghc-condensed rejects it as an unsupported extension (`GHC-46537`), and in
  `-X` options, including a Cabal file's `default-extensions`, where it is
  an unrecognised flag.

## Staging with GHC

GHC's `-XFlexibleContexts` turns the extension on for a module that does not
have it. Delete the extension's `LANGUAGE` pragmas before the move to
ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Classes & Instances.
- Hard-coded: On.
- Editions: GHC2021, GHC2024.
- Stability: Stable.
- Notes: A class constraint may have any argument types, `Eq [a]` as well as
  `Eq a`, wherever one appears. Stable, in both editions and named by 216 of
  the 542 corpus packages; the Haskell 98 form only rejected programs.
