---
title: "-Wnoncanonical-monoid-instances"
flag: "-Wnoncanonical-monoid-instances"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-50928
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-18.
- Now: Error, no flag. A Monoid instance's `mappend` other than
  `mappend = (<>)`, and a Semigroup instance's `(<>)` defined through
  `mappend` (`(<>) = mappend` or its eta-expansion), stop the module.
- Codes: `TcRnNonCanonicalDefinition` (`NonCanonicalMonoid`): GHC-50928, an
  error.
- Groups: `-Wdefault`.
