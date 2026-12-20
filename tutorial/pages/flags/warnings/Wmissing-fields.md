---
title: "-Wmissing-fields"
flag: "-Wmissing-fields"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-20125
  - GHC-95909
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-08.
- Now: Error, no flag.
- Codes: GHC-20125, `TcRnMissingFields` (a record construction that leaves a
  lazy field uninitialised, `C {..}` with a field not in scope, `C {}` of a
  constructor with fields), an error with the warning's message; a missing
  strict field was already GHC-95909.
- Groups: `-Wdefault`.
