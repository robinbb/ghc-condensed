---
title: "-Woverflowed-literals"
flag: "-Woverflowed-literals"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-97441
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-14.
- Now: Error, no flag. An integral literal whose value does not fit the type
  it is used at, in an expression or a pattern, boxed, unboxed or extended,
  stops the module; a literal with a leading minus is checked as the negated
  value.
- Codes: `DsOverflowedLiterals`: GHC-97441, an error with the warning's
  message and hint.
- Groups: `-Wdefault`.
