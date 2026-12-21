---
title: "GADTSyntax"
flag: "GADTSyntax"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XGADTSyntax"
---

## Staging with GHC

GHC's `-XGADTSyntax` turns the extension on in every module, as the fork
does. The `LANGUAGE` pragmas that name it can then be deleted. GHC cannot
be made to reject them, so delete them before the move to ghc-condensed,
which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: On.
- Editions: GHC2021, GHC2024; also implied by GADTs.
- Stability: Stable.
- Notes: A data type may always be declared by its constructors' type
  signatures, `data T a where`, and with no constructors at all.
