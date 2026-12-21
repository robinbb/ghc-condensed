---
title: "-Wmissing-fields"
flag: "-Wmissing-fields"
kind: warning
summary: >-
  Deleted warning flag. A record construction that leaves out a field is an
  error, GHC-20125, whatever the flags.
codes:
  - GHC-20125
  - GHC-93741
staging:
  - "-Werror=missing-fields"
---

## What changed

In GHC, `-Wmissing-fields`, on by default, warns about a construction that
leaves out a lazy field, and the field fails if it is used. In ghc-condensed
the flag is deleted and such a construction is an error, `GHC-20125`, under
`-w` too. So is `C {}` for a constructor with fields, and `C {..}` where a
field is not in scope.

## What to do

- Give the field its value, or a call of `error` for one that is never used,
  as the [Records](../../transformations/records.md) chapter shows in its
  section "Missing fields".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=missing-field}
:::

## Staging with GHC

GHC's `-Werror=missing-fields` makes its warning an error with the fork's
code, `GHC-20125`; the [Records](../../transformations/records.md) chapter's
section "Missing fields" shows GHC's verdicts under it. A module's own
`OPTIONS_GHC` pragma that turns the warning off overrides the option, so
delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-08.
- Now: Error, no flag.
- Codes: GHC-20125, `TcRnMissingFields` (a record construction that leaves a
  lazy field uninitialised, `C {..}` with a field not in scope, `C {}` of a
  constructor with fields), an error with the warning's message; a missing
  strict field was already GHC-95909.
- Groups: `-Wdefault`.
