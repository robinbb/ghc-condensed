---
title: "NumDecimals"
flag: "NumDecimals"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded off.
---

The fork's record of this change, from `DELETED-EXTENSIONS.md` at the fork's
root:

- Category: Literals.
- Hard-coded: Off.
- Editions: none.
- Stability: Stable.
- Notes: A literal with a decimal point or an exponent is always fractional,
  so `1e6 :: Int` is a type error. In no edition, and whether `1.5e1` was
  integral depended on its value, which surprised readers.
