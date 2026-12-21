---
title: "-Wduplicate-constraints"
flag: "-Wduplicate-constraints"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Gone.
staging: []
---

## Staging with GHC

There is nothing to stage: the fork rejects only the name, so delete it
from pragmas, options and Cabal files before the move to ghc-condensed.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-13.
- Now: Gone. A deprecated name subsumed by `-Wredundant-constraints`, which
  stays; the flag enabled that check under the old name.
- Codes: none; the name controlled `-Wredundant-constraints`.
- Groups: none.
