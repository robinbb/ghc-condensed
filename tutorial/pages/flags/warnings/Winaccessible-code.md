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
staging:
  - "-Werror=inaccessible-code"
---

## Staging with GHC

GHC's `-Werror=inaccessible-code` turns the warning into an error, as the
fork does. A module's own `OPTIONS_GHC` pragma that turns the warning off
(`-Wno-inaccessible-code`, `-w`) overrides it, so delete such pragmas
first.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-05.
- Now: Error, no flag.
- Codes: GHC-40564, `TcRnInaccessibleCode` (a pattern match whose
  constructor brings a contradiction into scope) and GHC-28129,
  `TcRnInaccessibleCoAxBranch` (an equation of a closed type family that
  earlier equations overlap), errors with the warning's messages. Derived
  instances stay exempt through a local-environment bit in place of the
  flag.
- Groups: `-Wdefault`.
