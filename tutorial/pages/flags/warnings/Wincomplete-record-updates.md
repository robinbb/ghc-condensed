---
title: "-Wincomplete-record-updates"
flag: "-Wincomplete-record-updates"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-62161
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-09.
- Now: Error, no flag.
- Codes: GHC-62161, `DsNonExhaustivePatterns` in the record-update context
  (the code of every non-exhaustive match), an error with the warning's
  message: an update of a field that not every constructor of its type has,
  where the checker cannot prove the record is one of the constructors with
  the field; an update after a match that rules the others out, or through a
  pattern synonym a `COMPLETE` pragma covers, stays accepted.
- Groups: `-Wall`.
