---
title: "-Wgadt-mono-local-binds"
flag: "-Wgadt-mono-local-binds"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Gone.
codes:
  - GHC-58008
staging: []
---

## Staging with GHC

No GHC option is known to approximate this change. GHC still accepts what
the fork rejects here, so this change is made after the move to
ghc-condensed.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-15.
- Now: Gone. A match on a GADT, or on a pattern synonym whose provided
  context holds an equality, never warns; GHC warned only under
  NoMonoLocalBinds.
- Codes: GHC-58008, `TcRnGADTMonoLocalBinds`, retired (`Outdated`).
- Groups: `-Wdefault`.
