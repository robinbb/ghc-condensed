---
title: "-Wunused-matches"
flag: "-Wunused-matches"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-40910
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-11.
- Now: Error, no flag.
- Codes: GHC-40910, `TcRnUnusedName` with the `UnusedNameMatch` provenance
  (the code stays live for the top-level, imported and type-pattern ones): a
  variable bound by a term-level pattern, an invisible type pattern `@a`
  included, that the right-hand side does not use. A name beginning with an
  underscore is never reported; a bind at the GHCi prompt, a pattern quote,
  the fields a `{..}` binds and derived code are exempt.
- Groups: `-W`.
