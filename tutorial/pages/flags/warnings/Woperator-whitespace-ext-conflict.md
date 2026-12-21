---
title: "-Woperator-whitespace-ext-conflict"
flag: "-Woperator-whitespace-ext-conflict"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-47082
staging:
  - "-Werror=operator-whitespace-ext-conflict"
---

## Staging with GHC

GHC's `-Werror=operator-whitespace-ext-conflict` turns the warning into an
error, as the fork does. A module's own `OPTIONS_GHC` pragma that turns the
warning off (`-Wno-operator-whitespace-ext-conflict`, `-w`) overrides it,
so delete such pragmas first.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-01.
- Now: Error, no flag.
- Codes: GHC-47082, `PsErrOperatorWhitespaceExtConflict` (the warning's
  constructor, renamed): a prefix `$` or `$$` without TemplateHaskell, a
  prefix `%` without LinearTypes or Modifiers and, new with the removal, a
  prefix `.` (`(.f)`) or tight infix `.` (`f.g`) without
  OverloadedRecordDot. The lexer still returns the operator token, so every
  site of a module is reported at once.
- Groups: `-Wdefault`.
