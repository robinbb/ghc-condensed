---
title: "-Wmisplaced-pragmas"
flag: "-Wmisplaced-pragmas"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-28007
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-14.
- Now: Error, no flag. A `LANGUAGE`, `OPTIONS_GHC` or `OPTIONS_HADDOCK`
  pragma after the module header stops the module before it is parsed, with
  the hint to move it into the header.
- Codes: `PsWarnMisplacedPragma`, renamed `PsErrMisplacedPragma`: GHC-28007,
  an error with the warning's message and hint.
- Groups: `-Wdefault`.
