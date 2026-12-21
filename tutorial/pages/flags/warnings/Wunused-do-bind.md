---
title: "-Wunused-do-bind"
flag: "-Wunused-do-bind"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-81995
staging:
  - "-Werror=unused-do-bind"
---

## Staging with GHC

GHC's `-Werror=unused-do-bind` turns the warning into an error, as the fork
does. A module's own `OPTIONS_GHC` pragma that turns the warning off
(`-Wno-unused-do-bind`, `-w`) overrides it, so delete such pragmas first.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-13.
- Now: Error, no flag.
- Codes: `DsUnusedDoBind`: GHC-81995 (a `do` statement other than the last,
  or one at the GHCi prompt, whose result is neither bound nor of type
  `()`), an error with the warning's message; its hint reads "Discard it
  explicitly by saying ‘_ <- e’" now.
- Groups: `-Wall`.
