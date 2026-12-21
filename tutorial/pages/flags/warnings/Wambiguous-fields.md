---
title: "-Wambiguous-fields"
flag: "-Wambiguous-fields"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-02256
staging:
  - "-Werror=ambiguous-fields"
---

## Staging with GHC

GHC's `-Werror=ambiguous-fields` turns the warning into an error, as the
fork does. A module's own `OPTIONS_GHC` pragma that turns the warning off
(`-Wno-ambiguous-fields`, `-w`) overrides it, so delete such pragmas first.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-17.
- Now: Error, no flag. A record update whose fields more than one type in
  scope has, which GHC resolved by the type the update is checked against or
  by a signature on the record expression (deprecated by proposal 366),
  stops the module.
- Codes: `TcRnAmbiguousRecordUpdate`: GHC-02256, an error whose message
  names the three fixes in place of GHC's deprecation notice.
- Groups: `-Wdefault`.
