---
title: "RecursiveDo"
flag: "RecursiveDo"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded off.
staging:
  - "-XNoRecursiveDo"
---

## Staging with GHC

GHC's `-XNoRecursiveDo` turns the extension off, as the fork does, in every
module that does not turn it on itself. Delete the `LANGUAGE` pragmas that
name it, and GHC then rejects what the fork rejects.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: Off.
- Editions: none.
- Stability: Stable.
- Notes: There is no recursive do-notation: `mdo` is an ordinary identifier
  and `rec` a keyword of arrow notation alone; knots are tied with `mfix`.
  Hard-coding it on stole two keywords from every module.
