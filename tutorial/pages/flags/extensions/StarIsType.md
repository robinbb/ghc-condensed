---
title: "StarIsType"
flag: "StarIsType"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded off.
staging:
  - "-XNoStarIsType"
---

## Staging with GHC

GHC's `-XNoStarIsType` turns the extension off, as the fork does, in every
module that does not turn it on itself. Delete the `LANGUAGE` pragmas that
name it, and GHC then rejects what the fork rejects.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: Off.
- Editions: Haskell98, Haskell2010, GHC2021, GHC2024.
- Stability: Uncategorized; the user's guide lists it as included in all
  four editions.
- Notes: `*` is an ordinary type operator, never `Type`. It clashed with the
  operator and needed a lexer special case; proposal 143 planned to turn it
  off.
