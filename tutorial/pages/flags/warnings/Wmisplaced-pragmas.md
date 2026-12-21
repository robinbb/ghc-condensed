---
title: "-Wmisplaced-pragmas"
flag: "-Wmisplaced-pragmas"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-28007
staging:
  - "-Werror=misplaced-pragmas"
---

## Staging with GHC

GHC's `-Werror=misplaced-pragmas` turns the warning into an error, as the
fork does. A module's own `OPTIONS_GHC` pragma that turns the warning off
(`-Wno-misplaced-pragmas`, `-w`) overrides it, so delete such pragmas
first.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-14.
- Now: Error, no flag. A `LANGUAGE`, `OPTIONS_GHC` or `OPTIONS_HADDOCK`
  pragma after the module header stops the module before it is parsed, with
  the hint to move it into the header.
- Codes: `PsWarnMisplacedPragma`, renamed `PsErrMisplacedPragma`: GHC-28007,
  an error with the warning's message and hint.
- Groups: `-Wdefault`.
