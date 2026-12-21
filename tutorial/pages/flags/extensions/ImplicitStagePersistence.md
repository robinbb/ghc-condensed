---
title: "ImplicitStagePersistence"
flag: "ImplicitStagePersistence"
kind: extension
summary: >-
  Deleted extension, hard-coded on: an imported or top-level name may be
  used at any Template Haskell level.
codes:
  - GHC-46537
staging:
  - "-XImplicitStagePersistence"
---

## What changed

Every edition of GHC includes ImplicitStagePersistence, and only
`NoImplicitStagePersistence` or ExplicitLevelImports turned it off. In
ghc-condensed the extension is deleted and its behaviour is always on. A
program that compiles without it compiles with it too, so nothing but the
name goes.

## What to do

- Delete the extension wherever it is named, in either form
  (`ImplicitStagePersistence` or `NoImplicitStagePersistence`): in
  `LANGUAGE` pragmas, where ghc-condensed rejects it as an unsupported
  extension (`GHC-46537`), and in `-X` options, including a Cabal file's
  `default-extensions`, where it is an unrecognised flag.

## Staging with GHC

GHC's `-XImplicitStagePersistence` turns the extension back on where a build
tool's option turned it off. A pragma in a module overrides the option, so
delete such pragmas first.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Other.
- Hard-coded: On.
- Editions: Haskell98, Haskell2010, GHC2021, GHC2024; switched off by
  ExplicitLevelImports.
- Stability: Uncategorized; the user's guide lists it as on by default.
- Notes: An imported or top-level name may be used at any Template Haskell
  level, as it always could; only the off switch is gone. No corpus package
  disabled it.
