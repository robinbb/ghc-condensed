---
title: "-Wredundant-strictness-flags"
flag: "-Wredundant-strictness-flags"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-55666
  - GHC-71444
staging:
  - "-Werror=redundant-strictness-flags"
---

## Staging with GHC

GHC's `-Werror=redundant-strictness-flags` turns the warning into an error,
as the fork does. A module's own `OPTIONS_GHC` pragma that turns the
warning off (`-Wno-redundant-strictness-flags`, `-w`) overrides it, so
delete such pragmas first.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-15.
- Now: Error, no flag. A `!` or `~` on a field of unlifted type stops the
  module; GHC had the check off by default.
- Codes: `TcRnBangOnUnliftedType`: GHC-55666 and
  `TcRnLazyBangOnUnliftedType`: GHC-71444, errors with the warnings'
  messages.
- Groups: none (off by default).
