---
title: "InstanceSigs"
flag: "InstanceSigs"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XInstanceSigs"
---

## Staging with GHC

GHC's `-XInstanceSigs` turns the extension on in every module, as the fork
does. The `LANGUAGE` pragmas that name it can then be deleted. GHC cannot
be made to reject them, so delete them before the move to ghc-condensed,
which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Type Signatures.
- Hard-coded: On.
- Editions: GHC2021, GHC2024.
- Stability: Stable.
- Notes: An instance method may carry a type signature. It rejects nothing
  and documents the code; GHC2021 enables it.
