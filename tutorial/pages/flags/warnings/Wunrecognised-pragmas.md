---
title: "-Wunrecognised-pragmas"
flag: "-Wunrecognised-pragmas"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-42044
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-14.
- Now: Error, no flag. A `{-# NAME ... #-}` whose name the lexer does not
  know stops the module; `HLINT` is accepted silently, and the hugs-era set
  GHC ignored (`OPTIONS_HUGS`, `CFILES`, ...) is unrecognised like any
  other.
- Codes: `PsWarnUnrecognisedPragma`, renamed `PsErrUnrecognisedPragma`:
  GHC-42044, an error with the warning's message and suggestion.
- Groups: `-Wdefault`.
