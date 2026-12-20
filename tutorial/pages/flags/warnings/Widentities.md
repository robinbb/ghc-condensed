---
title: "-Widentities"
flag: "-Widentities"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-04214
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-14.
- Now: Error, no flag. A call of `fromIntegral`, `realToFrac`, `toInteger`
  or `toRational` at a type `T -> T` stops the module; the left-hand side of
  a RULE and the call of a SPECIALISE pragma are exempt.
- Codes: `DsIdentitiesFound`: GHC-04214, an error ("converts a type to
  itself: omit it").
- Groups: none (it was off by default and outside `-Wall`).
