---
title: "-Wunused-foralls"
flag: "-Wunused-foralls"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-54180
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-12.
- Now: Error, no flag.
- Codes: GHC-54180, `TcRnUnusedQuantifiedTypeVar`: a type variable bound by
  an explicit `forall` (a signature, a nested or an existential `forall`, a
  kind signature, a rule's type binders; a visible `forall a ->` too) that
  the rest of the type does not mention. A declaration head's binders stay
  exempt, since dropping one changes the kind.
- Groups: `-W`.
