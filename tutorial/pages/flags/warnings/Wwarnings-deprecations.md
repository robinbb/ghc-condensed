---
title: "-Wwarnings-deprecations"
flag: "-Wwarnings-deprecations"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Gone.
staging: []
---

## Staging with GHC

No GHC option is known to approximate this change. GHC still accepts what
the fork rejects here, so this change is made after the move to
ghc-condensed.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-13.
- Now: Gone. The compatibility spelling of `-Wdeprecations`, the default
  warning category of `WARNING` and `DEPRECATED` pragmas, which stays.
- Codes: none; the name controlled the `deprecations` category.
- Groups: `-Wdefault`, as the category is on by default.
