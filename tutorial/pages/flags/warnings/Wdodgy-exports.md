---
title: "-Wdodgy-exports"
flag: "-Wdodgy-exports"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-75356
  - GHC-64649
  - GHC-09224
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-08.
- Now: Error, no flag.
- Codes: `TcRnDodgyExports`: GHC-75356 (`DodgyExportsEmptyParent`, a `T(..)`
  item with nothing to bring along: a synonym, a type or data family, a
  class without methods, a type imported abstractly), GHC-64649
  (`DodgyExportsNullModule`, a `module M` item that exports nothing; a
  signature file's is exempt, being a requirement the merge fills) and
  GHC-09224 (`DodgyExportsWildcard`, a `type ..` or `data ..` wildcard
  matching nothing), errors with the warning's messages.
- Groups: `-W`.
