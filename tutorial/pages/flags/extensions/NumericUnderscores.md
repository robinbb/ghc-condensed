---
title: "NumericUnderscores"
flag: "NumericUnderscores"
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
- Notes: Underscores may always separate the digits of a numeric literal, as
  `1_000_000`. GHC2021 enables it, and GHC already lexed `1_000` as one
  token and then rejected it, so no program changes meaning.
