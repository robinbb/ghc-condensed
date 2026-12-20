---
title: "-Wempty-enumerations"
flag: "-Wempty-enumerations"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-10190
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-14.
- Now: Error, no flag. An arithmetic sequence of integral or character
  literals whose bounds make it empty stops the module; a sequence with a
  bound that is not a literal is not checked.
- Codes: `DsEmptyEnumeration`: GHC-10190, an error with the warning's
  message.
- Groups: `-Wdefault`.
