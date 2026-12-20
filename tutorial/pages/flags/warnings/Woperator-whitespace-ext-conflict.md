---
title: "-Woperator-whitespace-ext-conflict"
flag: "-Woperator-whitespace-ext-conflict"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-47082
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-01.
- Now: Error, no flag.
- Codes: GHC-47082, `PsErrOperatorWhitespaceExtConflict` (the warning's
  constructor, renamed): a prefix `$` or `$$` without TemplateHaskell, a
  prefix `%` without LinearTypes or Modifiers and, new with the removal, a
  prefix `.` (`(.f)`) or tight infix `.` (`f.g`) without
  OverloadedRecordDot. The lexer still returns the operator token, so every
  site of a module is reported at once.
- Groups: `-Wdefault`.
