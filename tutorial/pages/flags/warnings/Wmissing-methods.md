---
title: "-Wmissing-methods"
flag: "-Wmissing-methods"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-06201
  - GHC-08585
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-08.
- Now: Error, no flag.
- Codes: GHC-06201, `TcRnUnsatisfiedMinimalDef` (a method of the minimal
  complete definition left out) and GHC-08585, `AssocInstanceMissing` (an
  associated type without a default left out), errors with the warnings'
  messages; an instance whose context has an `Unsatisfiable` or a
  `TypeError` constraint is exempt, as is one in an hs-boot file or a
  signature.
- Groups: `-Wdefault`.
