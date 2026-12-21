---
title: "-Wuseless-specialisations"
flag: "-Wuseless-specialisations"
kind: warning
summary: >-
  Deleted warning flag. A SPECIALISE pragma that GHC cannot act on is an
  error, GHC-38524 or GHC-93315, whatever the flags.
codes:
  - GHC-38524
  - GHC-93315
  - GHC-93741
staging:
  - "-Werror=useless-specialisations"
---

## What changed

In GHC, `-Wuseless-specialisations`, on by default and also spelt
`-Wuseless-specializations`, warns about a SPECIALISE pragma that serves
nothing. In ghc-condensed both spellings are deleted. A pragma for a
`NOINLINE` function is an error, `GHC-38524`, and so is one for a class
method's selector, `GHC-93315`, under `-w` too.

## What to do

- Delete the pragma, or give the function's `NOINLINE` a phase, as the
  [Optimisation pragmas](../../transformations/pragmas.md) chapter shows in
  its section "SPECIALISE pragmas that serve nothing".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=useless-specialise}
:::

## Staging with GHC

GHC's `-Werror=useless-specialisations` makes its warning an error with the
fork's code, `GHC-38524`; the [Optimisation
pragmas](../../transformations/pragmas.md) chapter's section "SPECIALISE
pragmas that serve nothing" shows GHC's verdicts under it. A module's own
`OPTIONS_GHC` pragma that turns the warning off overrides the option, so
delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-15, with its alias `-Wuseless-specializations`.
- Now: Error, no flag, for a SPECIALISE pragma GHC cannot act on: one for a
  class method selector or one for a NOINLINE function. A pragma that
  specialises no dictionary away is accepted silently: GHC warned about it
  as dubious but kept the specialisation (#25389), and that check is
  deleted.
- Codes: `DsUselessSpecialisePragma` for a class method: GHC-93315, for a
  NOINLINE function: GHC-38524, errors with the warning's message; the
  dubious case's GHC-66582 is Outdated.
- Groups: `-Wdefault`.
