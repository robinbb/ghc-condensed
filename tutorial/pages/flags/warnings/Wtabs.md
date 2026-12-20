---
title: "-Wtabs"
flag: "-Wtabs"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-94817
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-14.
- Now: Error, no flag. A tab character the lexer meets as whitespace in code
  stops the module (one report per module, with the count); a tab inside a
  comment, a string or a character literal is accepted.
- Codes: `PsWarnTab`: GHC-94817, an error with the warning's message and its
  hint.
- Groups: `-Wdefault`.
