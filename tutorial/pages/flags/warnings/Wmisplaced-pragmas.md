---
title: "-Wmisplaced-pragmas"
flag: "-Wmisplaced-pragmas"
kind: warning
summary: >-
  Deleted warning flag. A file-header pragma below the module line is an
  error, GHC-28007, whatever the flags.
codes:
  - GHC-28007
  - GHC-93741
staging:
  - "-Werror=misplaced-pragmas"
---

## What changed

In GHC, `-Wmisplaced-pragmas`, on by default, warns about a `LANGUAGE`,
`OPTIONS_GHC` or `OPTIONS_HADDOCK` pragma below the module header, and
ignores the pragma. In ghc-condensed the flag is deleted and such a pragma
is an error, `GHC-28007`, under `-w` too.

## What to do

- Delete the pragma, which GHC ignored, or move it into the header and
  compile the program anew, as the appendix [Pragmas and
  options](../../pragmas-and-options.md) shows in its section "Misplaced
  pragmas".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=misplaced-pragma}
:::

## Staging with GHC

GHC's `-Werror=misplaced-pragmas` makes its warning an error with the fork's
code, `GHC-28007`. A module's own `OPTIONS_GHC` pragma that turns the
warning off overrides the option, so delete such pragmas first ([The porting
loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-14.
- Now: Error, no flag. A `LANGUAGE`, `OPTIONS_GHC` or `OPTIONS_HADDOCK`
  pragma after the module header stops the module before it is parsed, with
  the hint to move it into the header.
- Codes: `PsWarnMisplacedPragma`, renamed `PsErrMisplacedPragma`: GHC-28007,
  an error with the warning's message and hint.
- Groups: `-Wdefault`.
