---
title: "-Wunused-local-binds"
flag: "-Wunused-local-binds"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-40910
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-04.
- Now: Error, no flag.
- Codes: GHC-40910, `TcRnUnusedName` with the `UnusedNameLocalBind`
  provenance (the code stays live for the others): a let- or where-bound
  function or variable, or a variable of a local pattern binding, that
  nothing uses. A name beginning with an underscore is never reported; the
  GHCi prompt counts a statement's binders as used (`tcUserStmt`).
- Groups: `-W`, `-Wunused-binds` (which now means the top-level and pattern
  flags).
