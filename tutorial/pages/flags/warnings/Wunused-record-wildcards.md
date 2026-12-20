---
title: "-Wunused-record-wildcards"
flag: "-Wunused-record-wildcards"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-83475
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-13.
- Now: Error, no flag.
- Codes: `TcRnUnusedRecordWildcard`: GHC-83475 (a `..` in a record pattern
  none of whose bound variables the right-hand side uses), an error with the
  warning's message.
- Groups: `-Wall`.
