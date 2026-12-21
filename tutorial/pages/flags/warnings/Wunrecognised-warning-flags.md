---
title: "-Wunrecognised-warning-flags"
flag: "-Wunrecognised-warning-flags"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-93741
staging:
  - "-Werror=unrecognised-warning-flags"
---

## Staging with GHC

GHC's `-Werror=unrecognised-warning-flags` turns the warning into an error,
as the fork does. A module's own `OPTIONS_GHC` pragma that turns the
warning off (`-Wno-unrecognised-warning-flags`, `-w`) overrides it, so
delete such pragmas first.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-01.
- Now: Error, no flag.
- Codes: GHC-93741, `DriverUnrecognisedFlag`: a `-W...` flag the compiler
  does not know, on the command line, in a cabal file's `ghc-options` or in
  an `OPTIONS_GHC` pragma, stops the compilation; a `-Wx-...` category name
  is always recognised.
- Groups: `-Wdefault`.
