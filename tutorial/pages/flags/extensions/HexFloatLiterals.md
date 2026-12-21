---
title: "HexFloatLiterals"
flag: "HexFloatLiterals"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XHexFloatLiterals"
---

## Staging with GHC

GHC's `-XHexFloatLiterals` turns the extension on in every module, as the
fork does. The `LANGUAGE` pragmas that name it can then be deleted. GHC
cannot be made to reject them, so delete them before the move to
ghc-condensed, which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Literals.
- Hard-coded: On.
- Editions: GHC2021, GHC2024.
- Stability: Stable.
- Notes: A floating-point literal may always be written in hexadecimal, as
  `0x1.8p3`. GHC2021 enables it; the only program it changes is one that
  meant `0x1.8` as the composition `0x1 . 8`.
