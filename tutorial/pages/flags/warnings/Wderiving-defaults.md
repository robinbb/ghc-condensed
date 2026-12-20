---
title: "-Wderiving-defaults"
flag: "-Wderiving-defaults"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-20042
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-17.
- Now: Error, no flag. Under both DeriveAnyClass and
  GeneralizedNewtypeDeriving, a newtype deriving a class stock deriving
  cannot handle, with no strategy, stops the module; GHC picked
  DeriveAnyClass.
- Codes: `TcRnDerivingDefaults`: GHC-20042, an error that says which
  strategies to write; the DerivingStrategies hint is gone.
- Groups: `-Wdefault`.
