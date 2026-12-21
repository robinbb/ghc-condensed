---
title: "-Whi-shadowing"
flag: "-Whi-shadowing"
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
- Now: Gone. The flag was deprecated at the fork point ("it is not used, and
  was never implemented"): no check ran under it, so nothing changes but the
  flag's recognition.
- Codes: none; the flag controlled no diagnostic.
- Groups: `-Wall`.
