---
title: "ExistentialQuantification"
flag: "ExistentialQuantification"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XExistentialQuantification"
---

## Staging with GHC

GHC's `-XExistentialQuantification` turns the extension on in every module,
as the fork does. The `LANGUAGE` pragmas that name it can then be deleted.
GHC cannot be made to reject them, so delete them before the move to
ghc-condensed, which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: On.
- Editions: GHC2021, GHC2024.
- Stability: Stable.
- Notes: A data constructor may always have existential type variables and a
  context, in Haskell 98 syntax as in GADT syntax. With GADTs always on, the
  extension switched nothing on.
