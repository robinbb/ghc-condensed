---
title: "GADTs"
flag: "GADTs"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XGADTs"
---

## Staging with GHC

GHC's `-XGADTs` turns the extension on in every module, as the fork does.
The `LANGUAGE` pragmas that name it can then be deleted. GHC cannot be made
to reject them, so delete them before the move to ghc-condensed, which
does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: On.
- Editions: GHC2024.
- Stability: Uncategorized; the user's guide lists it as included in
  GHC2024.
- Notes: A constructor's result type may refine the type's parameters, and
  matching on it refines types. GHC2024's choice; MonoLocalBinds, which it
  implied, is already always on.
