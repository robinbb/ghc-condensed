---
title: "-Wincomplete-record-selectors"
flag: "-Wincomplete-record-selectors"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-17335
  - GHC-86894
staging:
  - "-Werror=incomplete-record-selectors"
---

## Staging with GHC

GHC's `-Werror=incomplete-record-selectors` turns the warning into an
error, as the fork does. A module's own `OPTIONS_GHC` pragma that turns the
warning off (`-Wno-incomplete-record-selectors`, `-w`) overrides it, so
delete such pragmas first.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-09.
- Now: Error, no flag.
- Codes: GHC-17335, `DsIncompleteRecordSelector` (a selector of a field that
  not every constructor has, applied where the pattern-match checker cannot
  rule the other constructors out, unsaturated, or reached through record
  dot) and GHC-86894, `TcRnHasFieldResolvedIncomplete` (a `HasField`
  constraint solved for such a field), errors with the warnings' messages; a
  use after a match, or at a GADT result type, that rules the other
  constructors out stays accepted.
- Groups: `-Wall`.
