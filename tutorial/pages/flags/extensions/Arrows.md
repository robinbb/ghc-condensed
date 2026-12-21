---
title: "Arrows"
flag: "Arrows"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded off.
staging:
  - "-XNoArrows"
---

## Staging with GHC

GHC's `-XNoArrows` turns the extension off, as the fork does, in every
module that does not turn it on itself. Delete the `LANGUAGE` pragmas that
name it, and GHC then rejects what the fork rejects.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: Off.
- Editions: none.
- Stability: Uncategorized; the user's guide gives no stability status.
- Notes: There is no arrow notation: `proc`, `rec`, `-<`, `>-`, `-<<`,
  `>>-`, `(|` and `|)` are not syntax, and the command tree with its
  typechecker and desugarer is gone; arrow programs use the combinators. One
  corpus package used it in built code.
