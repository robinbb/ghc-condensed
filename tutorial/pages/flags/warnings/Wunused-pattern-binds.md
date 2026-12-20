---
title: "-Wunused-pattern-binds"
flag: "-Wunused-pattern-binds"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-61367
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-05.
- Now: Error, no flag.
- Codes: GHC-61367, `TcRnUnusedPatternBinds` (a pattern binding that binds
  no variable), an error with the warning's message. A lone `_`, a bang, a
  splice, and any pattern but `~p` under `Strict` are exempt.
- Groups: `-W` (`-Wextra`), `-Wunused-binds`.
