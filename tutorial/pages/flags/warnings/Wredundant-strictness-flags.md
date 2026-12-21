---
title: "-Wredundant-strictness-flags"
flag: "-Wredundant-strictness-flags"
kind: warning
summary: >-
  Deleted warning flag. A strictness flag on a field of unlifted type is an
  error, GHC-55666 or GHC-71444, whatever the flags.
codes:
  - GHC-55666
  - GHC-71444
  - GHC-93741
staging:
  - "-Werror=redundant-strictness-flags"
---

## What changed

In GHC, `-Wredundant-strictness-flags`, off by default and in no group,
warns about a `!` or a `~` on a field of unlifted type. In ghc-condensed the
flag is deleted and such a field is an error, `GHC-55666` for `!` and
`GHC-71444` for `~`, under `-w` too.

## What to do

- Delete the `!` or the `~`, as the [Optimisation
  pragmas](../../transformations/pragmas.md) chapter shows in its section
  "Strictness flags on unlifted fields".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=strict-unlifted-field}
:::

## Staging with GHC

GHC's `-Werror=redundant-strictness-flags` makes its warning an error with
the fork's code, `GHC-55666`; the [Optimisation
pragmas](../../transformations/pragmas.md) chapter's section "Strictness
flags on unlifted fields" shows GHC's verdicts under it. A module's own
`OPTIONS_GHC` pragma that turns the warning off overrides the option, so
delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-15.
- Now: Error, no flag. A `!` or `~` on a field of unlifted type stops the
  module; GHC had the check off by default.
- Codes: `TcRnBangOnUnliftedType`: GHC-55666 and
  `TcRnLazyBangOnUnliftedType`: GHC-71444, errors with the warnings'
  messages.
- Groups: none (off by default).
