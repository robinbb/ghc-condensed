---
title: "-Wduplicate-exports"
flag: "-Wduplicate-exports"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-47854
  - GHC-51876
  - GHC-34992
  - GHC-31584
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-08.
- Now: Error, no flag.
- Codes: GHC-47854, `TcRnDuplicateExport` (an entity named explicitly in two
  items, or alone in one and covered by another), GHC-51876,
  `TcRnDupeModuleExport` (`module M` twice), GHC-34992,
  `TcRnDupeWildcardExport` (a namespace wildcard twice) and GHC-31584,
  `TcRnDuplicateNamedDefaultExport` (a named default twice), errors with the
  warning's messages.
- Groups: `-Wdefault`.
