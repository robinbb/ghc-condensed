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
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-15.
- Now: Error, no flag. A `!` or `~` on a field of unlifted type stops the
  module; GHC had the check off by default.
- Codes: `TcRnBangOnUnliftedType`: GHC-55666 and
  `TcRnLazyBangOnUnliftedType`: GHC-71444, errors with the warnings'
  messages.
- Groups: none (off by default).
