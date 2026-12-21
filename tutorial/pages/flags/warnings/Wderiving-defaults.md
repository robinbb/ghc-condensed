---
title: "-Wderiving-defaults"
flag: "-Wderiving-defaults"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-20042
staging:
  - "-Werror=deriving-defaults"
---

## Staging with GHC

GHC's `-Werror=deriving-defaults` turns the warning into an error, as the
fork does. A module's own `OPTIONS_GHC` pragma that turns the warning off
(`-Wno-deriving-defaults`, `-w`) overrides it, so delete such pragmas
first.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-17.
- Now: Error, no flag. Under both DeriveAnyClass and
  GeneralizedNewtypeDeriving, a newtype deriving a class stock deriving
  cannot handle, with no strategy, stops the module; GHC picked
  DeriveAnyClass.
- Codes: `TcRnDerivingDefaults`: GHC-20042, an error that says which
  strategies to write; the DerivingStrategies hint is gone.
- Groups: `-Wdefault`.
