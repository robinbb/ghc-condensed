---
title: "-Wdeprecated-pragmas"
flag: "-Wdeprecated-pragmas"
kind: warning
summary: >-
  Deleted warning flag. A SPECIALISE pragma with several types is an error,
  GHC-73026, whatever the flags.
codes:
  - GHC-73026
  - GHC-93741
staging:
  - "-Werror=deprecated-pragmas"
---

## What changed

In GHC, `-Wdeprecated-pragmas`, on by default, warns about a SPECIALISE
pragma that lists several types for a function, separated by commas. In
ghc-condensed the flag is deleted and such a pragma is an error of the
parser, `GHC-73026`, under `-w` too.

## What to do

- Write one pragma for each type, as the [Optimisation
  pragmas](../../transformations/pragmas.md) chapter shows in its section
  "SPECIALISE pragmas with several types".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=several-specialisations}
:::

## Staging with GHC

GHC's `-Werror=deprecated-pragmas` makes its warning an error with the
fork's code, `GHC-73026`; the [Optimisation
pragmas](../../transformations/pragmas.md) chapter's section "SPECIALISE
pragmas with several types" shows GHC's verdicts under it. A module's own
`OPTIONS_GHC` pragma that turns the warning off overrides the option, so
delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-19.
- Now: Error, no flag. A SPECIALISE pragma on a function name with several
  comma-separated type signatures stops the module in the parser; one pragma
  per signature is the form.
- Codes: `PsWarnSpecMultipleTypeAscription`, renamed
  `PsErrSpecMultipleTypeAscription`: GHC-73026, an error.
  `TcRnNonOverloadedSpecialisePragma`: GHC-35827, outdated.
- Groups: `-Wdefault`.
