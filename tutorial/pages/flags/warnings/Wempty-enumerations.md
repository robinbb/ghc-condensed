---
title: "-Wempty-enumerations"
flag: "-Wempty-enumerations"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-10190
staging:
  - "-Werror=empty-enumerations"
---

## Staging with GHC

GHC's `-Werror=empty-enumerations` turns the warning into an error, as the
fork does. A module's own `OPTIONS_GHC` pragma that turns the warning off
(`-Wno-empty-enumerations`, `-w`) overrides it, so delete such pragmas
first.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-14.
- Now: Error, no flag. An arithmetic sequence of integral or character
  literals whose bounds make it empty stops the module; a sequence with a
  bound that is not a literal is not checked.
- Codes: `DsEmptyEnumeration`: GHC-10190, an error with the warning's
  message.
- Groups: `-Wdefault`.
