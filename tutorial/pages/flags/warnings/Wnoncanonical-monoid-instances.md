---
title: "-Wnoncanonical-monoid-instances"
flag: "-Wnoncanonical-monoid-instances"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-50928
staging:
  - "-Werror=noncanonical-monoid-instances"
---

## Staging with GHC

GHC's `-Werror=noncanonical-monoid-instances` turns the warning into an
error, as the fork does. A module's own `OPTIONS_GHC` pragma that turns the
warning off (`-Wno-noncanonical-monoid-instances`, `-w`) overrides it, so
delete such pragmas first.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-18.
- Now: Error, no flag. A Monoid instance's `mappend` other than
  `mappend = (<>)`, and a Semigroup instance's `(<>)` defined through
  `mappend` (`(<>) = mappend` or its eta-expansion), stop the module.
- Codes: `TcRnNonCanonicalDefinition` (`NonCanonicalMonoid`): GHC-50928, an
  error.
- Groups: `-Wdefault`.
