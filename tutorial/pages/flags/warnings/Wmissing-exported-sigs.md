---
title: "-Wmissing-exported-sigs"
flag: "-Wmissing-exported-sigs"
kind: warning
summary: >-
  Deleted warning flag, the old name of `-Wmissing-exported-signatures`,
  which stays.
codes:
  - GHC-93741
staging:
  - "-Werror=deprecated-flags"
---

## What changed

In GHC `-Wmissing-exported-sigs` is a deprecated name of
`-Wmissing-exported-signatures`. ghc-condensed has the current name alone,
and the warning is unchanged.

## What to do

- Write `-Wmissing-exported-signatures` in its place, as the appendix
  [Pragmas and options](../../pragmas-and-options.md) shows in its section
  "Old names", wherever the old name stands: in `OPTIONS_GHC` pragmas, in
  `ghc-options` fields and on command lines. ghc-condensed rejects a warning
  flag that it does not know, with `GHC-93741`.

## Staging with GHC

GHC's `-Werror=deprecated-flags` makes its warning about the deprecated name
an error, `GHC-53692`, as the appendix [Pragmas and
options](../../pragmas-and-options.md) shows in its section "Old names".

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-13.
- Now: Gone. The deprecated old name of `-Wmissing-exported-signatures`,
  which stays.
- Codes: none; the name controlled `-Wmissing-exported-signatures`.
- Groups: none.
