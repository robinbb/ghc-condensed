---
title: "-Wderiving-typeable"
flag: "-Wderiving-typeable"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-90584
staging:
  - "-Werror=deriving-typeable"
---

## Staging with GHC

GHC's `-Werror=deriving-typeable` turns the warning into an error, as the
fork does. A module's own `OPTIONS_GHC` pragma that turns the warning off
(`-Wno-deriving-typeable`, `-w`) overrides it, so delete such pragmas
first.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-14.
- Now: Error, no flag. `Typeable` in a deriving clause, or a standalone
  `deriving instance Typeable T`, stops the module; every type has had its
  instance since GHC 7.10 and the declaration did nothing.
- Codes: `TcRnUselessTypeable`: GHC-90584, an error ("Typeable cannot be
  derived: every type has a Typeable instance already").
- Groups: `-Wall`.
