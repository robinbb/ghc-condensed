---
title: "-Widentities"
flag: "-Widentities"
kind: warning
summary: >-
  Deleted warning flag. A numeric conversion from a type to itself is an
  error, GHC-04214, whatever the flags.
codes:
  - GHC-04214
  - GHC-93741
staging:
  - "-Werror=identities"
---

## What changed

In GHC, `-Widentities`, off by default and not in `-Wall`, warns about a
call of `fromIntegral`, `realToFrac`, `toInteger` or `toRational` that
converts a type to itself. In ghc-condensed the flag is deleted and such a
call is an error, `GHC-04214`, under `-w` too.

## What to do

- Delete the conversion, as the [Types and
  signatures](../../transformations/types.md) chapter shows in its section
  "Identity conversions".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=identity-conversion}
:::

## Staging with GHC

GHC's `-Werror=identities` makes its warning an error with the fork's code,
`GHC-04214`; the [Types and signatures](../../transformations/types.md)
chapter's section "Identity conversions" shows GHC's verdicts under it. A
module's own `OPTIONS_GHC` pragma that turns the warning off overrides the
option, so delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-14.
- Now: Error, no flag. A call of `fromIntegral`, `realToFrac`, `toInteger`
  or `toRational` at a type `T -> T` stops the module; the left-hand side of
  a RULE and the call of a SPECIALISE pragma are exempt.
- Codes: `DsIdentitiesFound`: GHC-04214, an error ("converts a type to
  itself: omit it").
- Groups: none (it was off by default and outside `-Wall`).
