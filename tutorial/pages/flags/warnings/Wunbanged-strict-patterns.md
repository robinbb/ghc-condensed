---
title: "-Wunbanged-strict-patterns"
flag: "-Wunbanged-strict-patterns"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Gone.
codes:
  - GHC-21030
staging: []
---

## Staging with GHC

No GHC option is known to approximate this change. GHC still accepts what
the fork rejects here, so this change is made after the move to
ghc-condensed.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-12.
- Now: Gone. A local pattern binding that binds an unlifted variable without
  an outermost bang (`let I# y = x`) is accepted silently and matched
  strictly, as every such binding always was; nothing asks for the `!`.
- Codes: GHC-21030, `DsUnbangedStrictPatterns`, retired (`Outdated`).
- Groups: `-W`.
