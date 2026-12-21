---
title: "OverlappingInstances"
flag: "OverlappingInstances"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded off.
staging: []
---

## Staging with GHC

No GHC option is known to approximate this change. GHC still accepts what
the fork rejects here, so this change is made after the move to
ghc-condensed.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Classes & Instances.
- Hard-coded: Off.
- Editions: none.
- Stability: Deprecated.
- Notes: An instance overlaps only by its own OVERLAPPING, OVERLAPPABLE or
  OVERLAPS pragma; see IncoherentInstances.
