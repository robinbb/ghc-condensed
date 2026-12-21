---
title: "-Winaccessible-code"
flag: "-Winaccessible-code"
kind: warning
summary: >-
  Deleted warning flag. A match on a constructor that the type rules out is
  an error, GHC-40564, and so is a type family equation that earlier ones
  overlap, GHC-28129, whatever the flags.
codes:
  - GHC-40564
  - GHC-28129
  - GHC-93741
staging:
  - "-Werror=inaccessible-code"
---

## What changed

In GHC, `-Winaccessible-code`, on by default, warns about a pattern whose
constructor contradicts the type of the value, and about an equation of a
closed type family that earlier equations overlap. In ghc-condensed the flag
is deleted and these are errors, `GHC-40564` and `GHC-28129`, under `-w`
too. The instances that a deriving clause makes are exempt.

## What to do

- Delete the clause or the equation, as the
  [Patterns](../../transformations/patterns.md) chapter shows in its section
  "Inaccessible code".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=impossible-constructor}
:::

## Staging with GHC

GHC's `-Werror=inaccessible-code` makes its warning an error with the fork's
code, `GHC-40564`; the [Patterns](../../transformations/patterns.md)
chapter's section "Inaccessible code" shows GHC's verdicts under it. A
module's own `OPTIONS_GHC` pragma that turns the warning off overrides the
option, so delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-05.
- Now: Error, no flag.
- Codes: GHC-40564, `TcRnInaccessibleCode` (a pattern match whose
  constructor brings a contradiction into scope) and GHC-28129,
  `TcRnInaccessibleCoAxBranch` (an equation of a closed type family that
  earlier equations overlap), errors with the warning's messages. Derived
  instances stay exempt through a local-environment bit in place of the
  flag.
- Groups: `-Wdefault`.
