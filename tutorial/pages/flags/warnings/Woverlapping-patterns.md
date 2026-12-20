---
title: "-Woverlapping-patterns"
flag: "-Woverlapping-patterns"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-53633
  - GHC-94210
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-05.
- Now: Error, no flag.
- Codes: GHC-53633, `DsOverlappingPatterns` (a clause that earlier clauses
  make unreachable) and GHC-94210, `DsInaccessibleRhs` (a right-hand side
  the checker proves inaccessible), errors with the warning's messages. The
  checker now runs on every module; record updates and derived code stay
  exempt.
- Groups: `-Wdefault`.
