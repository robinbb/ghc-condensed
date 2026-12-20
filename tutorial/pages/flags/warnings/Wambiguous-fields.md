---
title: "-Wambiguous-fields"
flag: "-Wambiguous-fields"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-02256
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-17.
- Now: Error, no flag. A record update whose fields more than one type in
  scope has, which GHC resolved by the type the update is checked against or
  by a signature on the record expression (deprecated by proposal 366),
  stops the module.
- Codes: `TcRnAmbiguousRecordUpdate`: GHC-02256, an error whose message
  names the three fixes in place of GHC's deprecation notice.
- Groups: `-Wdefault`.
