---
title: "-Wunused-do-bind"
flag: "-Wunused-do-bind"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-81995
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-13.
- Now: Error, no flag.
- Codes: `DsUnusedDoBind`: GHC-81995 (a `do` statement other than the last,
  or one at the GHCi prompt, whose result is neither bound nor of type
  `()`), an error with the warning's message; its hint reads "Discard it
  explicitly by saying ‘_ <- e’" now.
- Groups: `-Wall`.
