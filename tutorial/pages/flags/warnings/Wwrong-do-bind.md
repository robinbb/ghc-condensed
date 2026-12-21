---
title: "-Wwrong-do-bind"
flag: "-Wwrong-do-bind"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-08838
  - GHC-81995
staging:
  - "-Werror=wrong-do-bind"
---

## Staging with GHC

GHC's `-Werror=wrong-do-bind` turns the warning into an error, as the fork
does. A module's own `OPTIONS_GHC` pragma that turns the warning off
(`-Wno-wrong-do-bind`, `-w`) overrides it, so delete such pragmas first.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-13.
- Now: Error, no flag.
- Codes: `DsWrongDoBind`: GHC-08838 (a `do` statement discarding an action
  of the block's own monad, `do { return (return 3); blah }`), an error with
  the warning's message, checked before GHC-81995 now that both are always
  on, so the nested shape keeps its own code.
- Groups: `-Wdefault`.
