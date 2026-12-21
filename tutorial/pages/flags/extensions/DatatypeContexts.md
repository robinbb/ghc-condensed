---
title: "DatatypeContexts"
flag: "DatatypeContexts"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded off.
staging:
  - "-XNoDatatypeContexts"
---

## Staging with GHC

GHC's `-XNoDatatypeContexts` turns the extension off, as the fork does, in
every module that does not turn it on itself. Delete the `LANGUAGE` pragmas
that name it, and GHC then rejects what the fork rejects.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: Off.
- Editions: Haskell98, Haskell2010.
- Stability: Legacy; the user's guide marked it Deprecated.
- Notes: A data declaration never has a context. A long-deprecated
  misfeature: the context only burdened construction sites.
