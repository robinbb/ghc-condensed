---
title: "NondecreasingIndentation"
flag: "NondecreasingIndentation"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded off.
staging:
  - "-XNoNondecreasingIndentation"
---

## Staging with GHC

GHC's `-XNoNondecreasingIndentation` turns the extension off, as the fork
does, in every module that does not turn it on itself. Delete the
`LANGUAGE` pragmas that name it, and GHC then rejects what the fork
rejects.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: Off.
- Editions: Haskell98.
- Stability: Legacy.
- Notes: A nested `do` block must be indented further than its enclosing
  context, as the Haskell 2010 layout rule requires. A Haskell 98 leniency
  that GHC2021 had already dropped.
