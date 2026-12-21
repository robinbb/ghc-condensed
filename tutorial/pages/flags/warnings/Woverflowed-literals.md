---
title: "-Woverflowed-literals"
flag: "-Woverflowed-literals"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-97441
staging:
  - "-Werror=overflowed-literals"
---

## Staging with GHC

GHC's `-Werror=overflowed-literals` turns the warning into an error, as the
fork does. A module's own `OPTIONS_GHC` pragma that turns the warning off
(`-Wno-overflowed-literals`, `-w`) overrides it, so delete such pragmas
first.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-14.
- Now: Error, no flag. An integral literal whose value does not fit the type
  it is used at, in an expression or a pattern, boxed, unboxed or extended,
  stops the module; a literal with a leading minus is checked as the negated
  value.
- Codes: `DsOverflowedLiterals`: GHC-97441, an error with the warning's
  message and hint.
- Groups: `-Wdefault`.
