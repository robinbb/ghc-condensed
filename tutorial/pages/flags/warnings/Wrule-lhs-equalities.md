---
title: "-Wrule-lhs-equalities"
flag: "-Wrule-lhs-equalities"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-53522
staging:
  - "-Werror=rule-lhs-equalities"
---

## Staging with GHC

GHC's `-Werror=rule-lhs-equalities` turns the warning into an error, as the
fork does. A module's own `OPTIONS_GHC` pragma that turns the warning off
(`-Wno-rule-lhs-equalities`, `-w`) overrides it, so delete such pragmas
first.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-15.
- Now: Error, no flag. A RULE whose left-hand side gives rise to equality
  constraints GHC cannot quantify over stops the module; GHC 9.14 dropped
  the rule with a warning, planning the error for 9.18.
- Codes: `TcRnRuleLhsEqualities`: GHC-53522, an error with the warning's
  message less its "Discarding" and "NB" lines.
- Groups: `-Wdefault`.
