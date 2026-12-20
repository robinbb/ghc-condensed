---
title: "-Wunusable-unpack-pragmas"
flag: "-Wunusable-unpack-pragmas"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-40091
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-15.
- Now: Error, no flag. An `{-# UNPACK #-}` pragma GHC cannot honour, on a
  function type, a recursive use of the type, a sum it cannot unpack or a
  family application with no instance in scope, stops the module; an
  indefinite Backpack unit and `-O0` stay exempt.
- Codes: `TcRnBadFieldAnnotation` with `UnusableUnpackPragma`: GHC-40091, an
  error with the warning's message less its "Ignoring".
- Groups: `-Wdefault`.
