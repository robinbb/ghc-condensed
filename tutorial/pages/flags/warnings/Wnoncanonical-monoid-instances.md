---
title: "-Wnoncanonical-monoid-instances"
flag: "-Wnoncanonical-monoid-instances"
kind: warning
summary: >-
  Deleted warning flag. A `Monoid` instance that defines `mappend` itself,
  or a `Semigroup` that defines `(<>)` through it, is an error, GHC-50928,
  whatever the flags.
codes:
  - GHC-50928
  - GHC-93741
staging:
  - "-Werror=noncanonical-monoid-instances"
---

## What changed

In GHC, `-Wnoncanonical-monoid-instances`, on by default, warns about a
`mappend` other than `mappend = (<>)`, and a `(<>)` that is an alias of
`mappend`. In ghc-condensed the flag is deleted and such a definition is an
error, `GHC-50928`, under `-w` too.

## What to do

- Move the definition to the `Semigroup` instance, as the [Classes and
  instances](../../transformations/classes.md) chapter shows in its section
  "Non-canonical `Monoid` instances".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=noncanonical-monoid}
:::

## Staging with GHC

GHC's `-Werror=noncanonical-monoid-instances` makes its warning an error
with the fork's code, `GHC-50928`; the [Classes and
instances](../../transformations/classes.md) chapter's section
"Non-canonical `Monoid` instances" shows GHC's verdicts under it. A module's
own `OPTIONS_GHC` pragma that turns the warning off overrides the option, so
delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-18.
- Now: Error, no flag. A Monoid instance's `mappend` other than
  `mappend = (<>)`, and a Semigroup instance's `(<>)` defined through
  `mappend` (`(<>) = mappend` or its eta-expansion), stop the module.
- Codes: `TcRnNonCanonicalDefinition` (`NonCanonicalMonoid`): GHC-50928, an
  error.
- Groups: `-Wdefault`.
