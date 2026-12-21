---
title: "IncoherentInstances"
flag: "IncoherentInstances"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded off.
staging:
  - "-XNoIncoherentInstances"
---

## Staging with GHC

GHC's `-XNoIncoherentInstances` turns the extension off, as the fork does,
in every module that does not turn it on itself. Delete the `LANGUAGE`
pragmas that name it, and GHC then rejects what the fork rejects.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Classes & Instances.
- Hard-coded: Off.
- Editions: none.
- Stability: Uncategorized; the user's guide marked it Deprecated.
- Notes: An instance is incoherent only by its own INCOHERENT pragma. The
  per-instance pragmas of GHC 7.10 made the module-wide switch obsolete.
