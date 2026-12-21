---
title: "-Wdeprecated-pragmas"
flag: "-Wdeprecated-pragmas"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-73026
  - GHC-35827
staging:
  - "-Werror=deprecated-pragmas"
---

## Staging with GHC

GHC's `-Werror=deprecated-pragmas` turns the warning into an error, as the
fork does. A module's own `OPTIONS_GHC` pragma that turns the warning off
(`-Wno-deprecated-pragmas`, `-w`) overrides it, so delete such pragmas
first.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-19.
- Now: Error, no flag. A SPECIALISE pragma on a function name with several
  comma-separated type signatures stops the module in the parser; one pragma
  per signature is the form.
- Codes: `PsWarnSpecMultipleTypeAscription`, renamed
  `PsErrSpecMultipleTypeAscription`: GHC-73026, an error.
  `TcRnNonOverloadedSpecialisePragma`: GHC-35827, outdated.
- Groups: `-Wdefault`.
