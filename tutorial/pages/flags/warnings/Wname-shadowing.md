---
title: "-Wname-shadowing"
flag: "-Wname-shadowing"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-63397
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-17.
- Now: Error, no flag. A local binding, a pattern variable, a type variable
  of an explicit `forall` or a rule binder that has the name of an enclosing
  local binding, a top-level definition or an unqualified import stops the
  module. Exempt: an underscore name, a variable named like a record field
  under NamedFieldPuns or RecordWildCards, a GHCi prompt statement's own
  binders, derived code.
- Codes: `TcRnShadowedName`: GHC-63397, an error.
- Groups: `-Wall`.
