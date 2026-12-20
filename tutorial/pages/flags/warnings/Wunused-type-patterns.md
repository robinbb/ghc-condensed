---
title: "-Wunused-type-patterns"
flag: "-Wunused-type-patterns"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-40910
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-14.
- Now: Error, no flag. A type variable bound by the patterns of a type
  family or data family instance and not used on the right-hand side stops
  the module; one used twice in the patterns, or a class instance variable
  of an associated type, is used, and an underscore name is never reported.
- Codes: `TcRnUnusedName` with the `UnusedNameTypePattern` provenance:
  GHC-40910, an error with the warning's message.
- Groups: none (outside `-Wall`).
