---
title: "BinaryLiterals"
flag: "BinaryLiterals"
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
- Notes: An integer literal may always be written in binary, as `0b1011`.
  GHC2021 enables it; the only program it changes is one that meant `0b1` as
  `0 b1`, which no one wrote on purpose.
