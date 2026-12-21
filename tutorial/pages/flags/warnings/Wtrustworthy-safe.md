---
title: "-Wtrustworthy-safe"
flag: "-Wtrustworthy-safe"
kind: changed-default
status: stub
summary: >-
  Default changed. Now: On by default (`-Wdefault`; upstream has it in
  `-Wall`): a module marked `Trustworthy` that safe inference finds `Safe`
  warns under plain flags; `-Wno-trustw...
codes:
  - GHC-19244
staging: []
---

## Staging with GHC

No GHC option is known to approximate this change. GHC still accepts what
the fork rejects here, so this change is made after the move to
ghc-condensed.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Changed: 2026-12-13.
- Now: On by default (`-Wdefault`; upstream has it in `-Wall`): a module
  marked `Trustworthy` that safe inference finds `Safe` warns under plain
  flags; `-Wno-trustworthy-safe` turns it off.
- Codes: GHC-19244, `DriverMarkedTrustworthyButInferredSafe`, kept; its
  bracket says `(in -Wdefault)`.
- Groups: `-Wdefault` (was `-Wall`).
