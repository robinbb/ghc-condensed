---
title: "-Winline-rule-shadowing"
flag: "-Winline-rule-shadowing"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-95396
  - GHC-87502
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-15.
- Now: Error, no flag. A RULE whose head function, or a function applied in
  one of its argument patterns, may inline before the rule can fire, or
  whose argument function has a competing rule, one the user wrote or a
  class method's selector rule, stops the module; a primitive operation's
  folding rules do not compete.
- Codes: `DsRuleMightInlineFirst`: GHC-95396 and
  `DsAnotherRuleMightFireFirst`: GHC-87502, errors with the warnings'
  messages and hints.
- Groups: `-Wdefault`.
