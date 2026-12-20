---
title: "HexFloatLiterals"
flag: "HexFloatLiterals"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
---

The fork's record of this change, from `DELETED-EXTENSIONS.md` at the fork's
root:

- Category: Literals.
- Hard-coded: On.
- Editions: GHC2021, GHC2024.
- Stability: Stable.
- Notes: A floating-point literal may always be written in hexadecimal, as
  `0x1.8p3`. GHC2021 enables it; the only program it changes is one that
  meant `0x1.8` as the composition `0x1 . 8`.
