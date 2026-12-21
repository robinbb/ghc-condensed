---
title: "NPlusKPatterns"
flag: "NPlusKPatterns"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded off.
staging:
  - "-XNoNPlusKPatterns"
---

## Staging with GHC

GHC's `-XNoNPlusKPatterns` turns the extension off, as the fork does, in
every module that does not turn it on itself. Delete the `LANGUAGE` pragmas
that name it, and GHC then rejects what the fork rejects.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: Off.
- Editions: Haskell98.
- Stability: Legacy.
- Notes: An `n+k` pattern is a parse error, as in Haskell 2010. Only the
  Haskell98 edition enabled it, and no corpus package writes one.
