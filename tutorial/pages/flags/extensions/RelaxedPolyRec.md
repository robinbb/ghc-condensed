---
title: "RelaxedPolyRec"
flag: "RelaxedPolyRec"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XRelaxedPolyRec"
---

## Staging with GHC

GHC's `-XRelaxedPolyRec` turns the extension on in every module, as the
fork does. The `LANGUAGE` pragmas that name it can then be deleted. GHC
cannot be made to reject them, so delete them before the move to
ghc-condensed, which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: On.
- Editions: Haskell2010, GHC2021, GHC2024.
- Stability: Uncategorized; the user's guide gives no stability status, only
  its inclusion in Haskell2010, GHC2021 and GHC2024.
- Notes: Dependency analysis always ignores references to variables with
  signatures. Every edition since Haskell 2010 has it on.
