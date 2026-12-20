---
title: "-Winvalid-haddock"
flag: "-Winvalid-haddock"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag, under `-haddock`: a
  documentation comment that attaches to nothing (in an expression, on a
  `where`-bound binding, before the imports, in an i...
codes:
  - GHC-94458
  - GHC-05641
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-17.
- Now: Error, no flag, under `-haddock`: a documentation comment that
  attaches to nothing (in an expression, on a `where`-bound binding, before
  the imports, in an instance body), or a second one for an entity, stops
  the module; GHC discarded it. Without `-haddock` nothing is checked.
- Codes: `PsWarnHaddockInvalidPos` and `PsWarnHaddockIgnoreMulti`, renamed
  `PsErrHaddockInvalidPos` and `PsErrHaddockIgnoreMulti`: GHC-94458 and
  GHC-05641, errors with a line saying what to do.
- Groups: none (off by default).
