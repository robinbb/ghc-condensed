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

There is nothing to stage: the fork rejects only the name, so delete it
from pragmas, options and Cabal files before the move to ghc-condensed.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-13.
- Now: Gone. The compatibility spelling of `-Wdeprecations`, the default
  warning category of `WARNING` and `DEPRECATED` pragmas, which stays.
- Codes: none; the name controlled the `deprecations` category.
- Groups: `-Wdefault`, as the category is on by default.
