---
title: "-Winaccessible-code"
flag: "-Winaccessible-code"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-40564
  - GHC-28129
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-05.
- Now: Error, no flag.
- Codes: GHC-40564, `TcRnInaccessibleCode` (a pattern match whose
  constructor brings a contradiction into scope) and GHC-28129,
  `TcRnInaccessibleCoAxBranch` (an equation of a closed type family that
  earlier equations overlap), errors with the warning's messages. Derived
  instances stay exempt through a local-environment bit in place of the
  flag.
- Groups: `-Wdefault`.
