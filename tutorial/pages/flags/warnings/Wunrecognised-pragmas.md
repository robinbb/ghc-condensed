---
title: "-Wunrecognised-pragmas"
flag: "-Wunrecognised-pragmas"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-42044
staging:
  - "-Werror=unrecognised-pragmas"
---

## Staging with GHC

GHC's `-Werror=unrecognised-pragmas` turns the warning into an error, as
the fork does. A module's own `OPTIONS_GHC` pragma that turns the warning
off (`-Wno-unrecognised-pragmas`, `-w`) overrides it, so delete such
pragmas first.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-14.
- Now: Error, no flag. A `{-# NAME ... #-}` whose name the lexer does not
  know stops the module; `HLINT` is accepted silently, and the hugs-era set
  GHC ignored (`OPTIONS_HUGS`, `CFILES`, ...) is unrecognised like any
  other.
- Codes: `PsWarnUnrecognisedPragma`, renamed `PsErrUnrecognisedPragma`:
  GHC-42044, an error with the warning's message and suggestion.
- Groups: `-Wdefault`.
