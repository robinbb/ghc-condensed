---
title: "-Wtrustworthy-safe"
flag: "-Wtrustworthy-safe"
kind: changed-default
summary: >-
  Changed default. The warning about a module marked Trustworthy that is
  Safe is on by default.
codes:
  - GHC-19244
staging:
  - "-Wtrustworthy-safe"
---

## What changed

`-Wtrustworthy-safe` warns, with `GHC-19244`, about a module that is marked
`Trustworthy` although the compiler can infer that it is safe. In GHC the
warning is in `-Wall`; in ghc-condensed it is on by default. It remains a
warning, and only a module of the editions Haskell98 and Haskell2010 can
meet it.

## What to do

- Nothing, for the program to compile. To silence the warning, mark the
  module `Safe`, or give the option `-Wno-trustworthy-safe`.

## Staging with GHC

GHC's `-Wtrustworthy-safe` turns the warning on, as the fork does.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Changed: 2026-12-13.
- Now: On by default (`-Wdefault`; upstream has it in `-Wall`): a module
  marked `Trustworthy` that safe inference finds `Safe` warns under plain
  flags; `-Wno-trustworthy-safe` turns it off.
- Codes: GHC-19244, `DriverMarkedTrustworthyButInferredSafe`, kept; its
  bracket says `(in -Wdefault)`.
- Groups: `-Wdefault` (was `-Wall`).
