---
title: "-Wincomplete-uni-patterns"
flag: "-Wincomplete-uni-patterns"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-62161
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-07.
- Now: Error, no flag.
- Codes: GHC-62161, `DsNonExhaustivePatterns`, an error with the warning's
  message in the contexts the flag covered: a lambda, a pattern binding and
  a lazy pattern. The same code stays a warning only under
  `-Wincomplete-record-updates`.
- Groups: `-Wall`.
