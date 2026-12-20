---
title: "-Wuseless-specialisations"
flag: "-Wuseless-specialisations"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag, for a SPECIALISE pragma GHC
  cannot act on: one for a class method selector or one for a NOINLINE
  function.
codes:
  - GHC-93315
  - GHC-38524
  - GHC-66582
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-15, with its alias `-Wuseless-specializations`.
- Now: Error, no flag, for a SPECIALISE pragma GHC cannot act on: one for a
  class method selector or one for a NOINLINE function. A pragma that
  specialises no dictionary away is accepted silently: GHC warned about it
  as dubious but kept the specialisation (#25389), and that check is
  deleted.
- Codes: `DsUselessSpecialisePragma` for a class method: GHC-93315, for a
  NOINLINE function: GHC-38524, errors with the warning's message; the
  dubious case's GHC-66582 is Outdated.
- Groups: `-Wdefault`.
