---
title: "-Wempty-enumerations"
flag: "-Wempty-enumerations"
kind: warning
summary: >-
  Deleted warning flag. An enumeration whose literal bounds make it empty is
  an error, GHC-10190, whatever the flags.
codes:
  - GHC-10190
  - GHC-93741
staging:
  - "-Werror=empty-enumerations"
---

## What changed

In GHC, `-Wempty-enumerations`, on by default, warns about an enumeration
such as `[5 .. 1]`, whose bounds are literals and make it empty. In
ghc-condensed the flag is deleted and such an enumeration is an error,
`GHC-10190`, under `-w` too.

## What to do

- Write the empty list, or repair the bounds, as the [Syntax and
  literals](../../transformations/syntax.md) chapter shows in its section
  "Enumerations that are always empty".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=empty-enumeration}
:::

## Staging with GHC

GHC's `-Werror=empty-enumerations` makes its warning an error with the
fork's code, `GHC-10190`; the [Syntax and
literals](../../transformations/syntax.md) chapter's section "Enumerations
that are always empty" shows GHC's verdicts under it. A module's own
`OPTIONS_GHC` pragma that turns the warning off overrides the option, so
delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-14.
- Now: Error, no flag. An arithmetic sequence of integral or character
  literals whose bounds make it empty stops the module; a sequence with a
  bound that is not a literal is not checked.
- Codes: `DsEmptyEnumeration`: GHC-10190, an error with the warning's
  message.
- Groups: `-Wdefault`.
