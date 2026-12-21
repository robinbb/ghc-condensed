---
title: "DeriveDataTypeable"
flag: "DeriveDataTypeable"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XDeriveDataTypeable"
---

## Staging with GHC

GHC's `-XDeriveDataTypeable` turns the extension on in every module, as the
fork does. The `LANGUAGE` pragmas that name it can then be deleted. GHC
cannot be made to reject them, so delete them before the move to
ghc-condensed, which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Deriving Mechanism.
- Hard-coded: On.
- Editions: GHC2021, GHC2024.
- Stability: Stable.
- Notes: An instance of `Data` may always be derived. Harmless and common;
  GHC2021 enables it.
