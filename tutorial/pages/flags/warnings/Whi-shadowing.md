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

No GHC option is known to approximate this change. GHC still accepts what
the fork rejects here, so this change is made after the move to
ghc-condensed.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-13.
- Now: Gone. The flag was deprecated at the fork point ("it is not used, and
  was never implemented"): no check ran under it, so nothing changes but the
  flag's recognition.
- Codes: none; the flag controlled no diagnostic.
- Groups: `-Wall`.
