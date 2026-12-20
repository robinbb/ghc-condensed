---
title: "-Wredundant-record-wildcards"
flag: "-Wredundant-record-wildcards"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-15932
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-13.
- Now: Error, no flag.
- Codes: `TcRnRedundantRecordWildcard`: GHC-15932 (a `..` in a record
  pattern that binds no variable: the pattern names every field, or the
  constructor has none), an error with the warning's message.
- Groups: `-Wall`.
