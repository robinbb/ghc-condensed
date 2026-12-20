---
title: "-Wdodgy-imports"
flag: "-Wdodgy-imports"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-99623
  - GHC-61689
  - GHC-10237
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-11-30.
- Now: Error, no flag.
- Codes: `TcRnDodgyImports`: GHC-99623 (a `T(..)` item with nothing to bring
  along: a synonym, an abstract type, an associated type, a class without
  methods), GHC-61689 (a `hiding` clause naming what the module does not
  export) and GHC-10237 (a child the hidden parent lacks), errors with the
  warning's messages.
- Groups: `-W`.
