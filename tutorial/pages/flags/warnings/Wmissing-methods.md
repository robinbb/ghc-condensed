---
title: "-Wmissing-methods"
flag: "-Wmissing-methods"
kind: warning
summary: >-
  Deleted warning flag. An instance that leaves out a required method is an
  error, GHC-06201, whatever the flags.
codes:
  - GHC-06201
  - GHC-08585
  - GHC-93741
staging:
  - "-Werror=missing-methods"
---

## What changed

In GHC, `-Wmissing-methods`, on by default, warns about an instance that
leaves out a method of its class's minimal complete definition, or an
associated type without a default. In ghc-condensed the flag is deleted and
such an instance is an error, `GHC-06201` for a method and `GHC-08585` for a
type, under `-w` too. An instance whose context has an `Unsatisfiable` or a
`TypeError` constraint is exempt.

## What to do

- Write the method, or a call of `error` for one that is never called, as
  the [Classes and instances](../../transformations/classes.md) chapter
  shows in its section "Missing methods".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=missing-method}
:::

## Staging with GHC

GHC's `-Werror=missing-methods` makes its warning an error with the fork's
code, `GHC-06201`; the [Classes and
instances](../../transformations/classes.md) chapter's section "Missing
methods" shows GHC's verdicts under it. A module's own `OPTIONS_GHC` pragma
that turns the warning off overrides the option, so delete such pragmas
first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-08.
- Now: Error, no flag.
- Codes: GHC-06201, `TcRnUnsatisfiedMinimalDef` (a method of the minimal
  complete definition left out) and GHC-08585, `AssocInstanceMissing` (an
  associated type without a default left out), errors with the warnings'
  messages; an instance whose context has an `Unsatisfiable` or a
  `TypeError` constraint is exempt, as is one in an hs-boot file or a
  signature.
- Groups: `-Wdefault`.
