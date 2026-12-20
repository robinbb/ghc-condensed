---
title: "-Wunused-imports"
flag: "-Wunused-imports"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag; the SOURCE-import case a
  warning no flag controls.
codes:
  - GHC-66111
  - GHC-38856
  - GHC-88907
  - GHC-52986
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-11-30.
- Now: Error, no flag; the SOURCE-import case a warning no flag controls.
- Codes: `TcRnUnusedImport`: GHC-66111 (a whole import) and GHC-38856
  (listed names), errors. GHC-88907, `DriverUnnecessarySourceImports` (a
  `{-# SOURCE #-}` import no cycle needs), shared the flag and is a warning
  no flag controls, since only `--make` logs it. GHC-52986,
  `DodgyImportsWildcard`, retired: a wildcard matching nothing is this error
  now.
- Groups: `-W`.
