---
title: "ImplicitStagePersistence"
flag: "ImplicitStagePersistence"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XImplicitStagePersistence"
---

## Staging with GHC

GHC's `-XImplicitStagePersistence` turns the extension on in every module,
as the fork does. The `LANGUAGE` pragmas that name it can then be deleted.
GHC cannot be made to reject them, so delete them before the move to
ghc-condensed, which does.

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
