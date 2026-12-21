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
staging:
  - "-Werror=invalid-haddock"
---

## Staging with GHC

GHC's `-Werror=invalid-haddock` turns the warning into an error, as the
fork does. A module's own `OPTIONS_GHC` pragma that turns the warning off
(`-Wno-invalid-haddock`, `-w`) overrides it, so delete such pragmas first.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-17.
- Now: Error, no flag, under `-haddock`: a documentation comment that
  attaches to nothing (in an expression, on a `where`-bound binding, before
  the imports, in an instance body), or a second one for an entity, stops
  the module; GHC discarded it. Without `-haddock` nothing is checked.
- Codes: `PsWarnHaddockInvalidPos` and `PsWarnHaddockIgnoreMulti`, renamed
  `PsErrHaddockInvalidPos` and `PsErrHaddockIgnoreMulti`: GHC-94458 and
  GHC-05641, errors with a line saying what to do.
- Groups: none (off by default).
