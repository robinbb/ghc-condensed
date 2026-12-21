---
title: "NumericUnderscores"
flag: "NumericUnderscores"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XNumericUnderscores"
---

## Staging with GHC

GHC's `-XNumericUnderscores` turns the extension on in every module, as the
fork does. The `LANGUAGE` pragmas that name it can then be deleted. GHC
cannot be made to reject them, so delete them before the move to
ghc-condensed, which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Literals.
- Hard-coded: On.
- Editions: GHC2021, GHC2024.
- Stability: Stable.
- Notes: Underscores may always separate the digits of a numeric literal, as
  `1_000_000`. GHC2021 enables it, and GHC already lexed `1_000` as one
  token and then rejected it, so no program changes meaning.
