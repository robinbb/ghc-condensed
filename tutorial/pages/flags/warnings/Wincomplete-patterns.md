---
title: "-Wincomplete-patterns"
flag: "-Wincomplete-patterns"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-62161
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-06.
- Now: Error, no flag.
- Codes: GHC-62161, `DsNonExhaustivePatterns`, an error with the warning's
  message in the contexts the flag covered: the equations of a function, the
  alternatives of a `case`, `\case`, `\cases` or multi-way if, and the
  guards of a pattern binding. The same code stayed a warning under
  `-Wincomplete-uni-patterns` (deleted 2026-12-07) and stays one under
  `-Wincomplete-record-updates`.
- Groups: `-W` (`-Wextra`).
