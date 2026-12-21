---
title: "BinaryLiterals"
flag: "BinaryLiterals"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XBinaryLiterals"
---

## Staging with GHC

GHC's `-XBinaryLiterals` turns the extension on in every module, as the
fork does. The `LANGUAGE` pragmas that name it can then be deleted. GHC
cannot be made to reject them, so delete them before the move to
ghc-condensed, which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Literals.
- Hard-coded: On.
- Editions: GHC2021, GHC2024.
- Stability: Stable.
- Notes: An integer literal may always be written in binary, as `0b1011`.
  GHC2021 enables it; the only program it changes is one that meant `0b1` as
  `0 b1`, which no one wrote on purpose.
