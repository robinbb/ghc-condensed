---
title: "-Wunrecognised-warning-flags"
flag: "-Wunrecognised-warning-flags"
kind: warning
summary: >-
  Deleted warning flag. A warning flag that the compiler does not know is an
  error, GHC-93741, whatever the flags.
codes:
  - GHC-93741
staging:
  - "-Werror=unrecognised-warning-flags"
---

## What changed

In GHC, `-Wunrecognised-warning-flags`, on by default, warns about a `-W`
flag that GHC does not know. In ghc-condensed the flag is deleted and an
unknown one is an error, `GHC-93741`, on the command line, in a Cabal file
and in an `OPTIONS_GHC` pragma. That includes every deleted warning flag. A
flag for a category of warnings, `-Wx-` and a name, is always accepted.

## What to do

- Delete the flags that ghc-condensed does not know, as the appendix
  [Pragmas and options](../../pragmas-and-options.md) shows in its section
  "Deleted warning flags". Those that turned this warning off go too.

::: {include=deleted-warning-flag}
:::

## Staging with GHC

GHC's `-Werror=unrecognised-warning-flags` makes its warning an error with
the fork's code, `GHC-93741`. GHC still knows the flags that the fork
deletes, so it reports only those that neither compiler has.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-01.
- Now: Error, no flag.
- Codes: GHC-93741, `DriverUnrecognisedFlag`: a `-W...` flag the compiler
  does not know, on the command line, in a cabal file's `ghc-options` or in
  an `OPTIONS_GHC` pragma, stops the compilation; a `-Wx-...` category name
  is always recognised.
- Groups: `-Wdefault`.
