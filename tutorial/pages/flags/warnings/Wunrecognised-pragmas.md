---
title: "-Wunrecognised-pragmas"
flag: "-Wunrecognised-pragmas"
kind: warning
summary: >-
  Deleted warning flag. A pragma that the compiler does not know is an
  error, GHC-42044, whatever the flags.
codes:
  - GHC-42044
  - GHC-93741
staging:
  - "-Werror=unrecognised-pragmas"
---

## What changed

In GHC, `-Wunrecognised-pragmas`, on by default, warns about a pragma whose
name GHC does not know, and ignores the pragma. In ghc-condensed the flag is
deleted and such a pragma is an error, `GHC-42044`, under `-w` too. The
pragma `HLINT` is accepted.

## What to do

- Delete the pragma, or correct its name, as the appendix [Pragmas and
  options](../../pragmas-and-options.md) shows in its section "Unrecognised
  pragmas".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=unrecognised-pragma}
:::

## Staging with GHC

GHC's `-Werror=unrecognised-pragmas` makes its warning an error with the
fork's code, `GHC-42044`. GHC also rejects `HLINT` pragmas under it, which
ghc-condensed accepts. A module's own `OPTIONS_GHC` pragma that turns the
warning off overrides the option, so delete such pragmas first ([The porting
loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-14.
- Now: Error, no flag. A `{-# NAME ... #-}` whose name the lexer does not
  know stops the module; `HLINT` is accepted silently, and the hugs-era set
  GHC ignored (`OPTIONS_HUGS`, `CFILES`, ...) is unrecognised like any
  other.
- Codes: `PsWarnUnrecognisedPragma`, renamed `PsErrUnrecognisedPragma`:
  GHC-42044, an error with the warning's message and suggestion.
- Groups: `-Wdefault`.
