---
title: "CUSKs"
flag: "CUSKs"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded off.
staging:
  - "-XNoCUSKs"
---

## Staging with GHC

GHC's `-XNoCUSKs` turns the extension off, as the fork does, in every
module that does not turn it on itself. Delete the `LANGUAGE` pragmas that
name it, and GHC then rejects what the fork rejects.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Type Signatures.
- Hard-coded: Off.
- Editions: Haskell98, Haskell2010.
- Stability: Legacy.
- Notes: A complete user-supplied kind signature is never detected; a
  standalone kind signature fixes a kind. The heuristic was fragile and
  GHC2021 had it off.
