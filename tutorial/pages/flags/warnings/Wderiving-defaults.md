---
title: "-Wderiving-defaults"
flag: "-Wderiving-defaults"
kind: warning
summary: >-
  Deleted warning flag. A newtype deriving clause that leaves the choice
  between DeriveAnyClass and GeneralizedNewtypeDeriving open is an error,
  GHC-20042, whatever the flags.
codes:
  - GHC-20042
  - GHC-93741
staging:
  - "-Werror=deriving-defaults"
---

## What changed

Under both DeriveAnyClass and GeneralizedNewtypeDeriving, GHC takes
DeriveAnyClass for a newtype that derives, with no strategy, a class that
stock deriving cannot handle, and `-Wderiving-defaults`, on by default,
warns about it. In ghc-condensed the flag is deleted and such a clause is an
error, `GHC-20042`, under `-w` too.

## What to do

- Name the strategy; `anyclass` keeps the program's behaviour, as the
  [Classes and instances](../../transformations/classes.md) chapter shows in
  its section "Deriving without a strategy".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=deriving-strategy}
:::

## Staging with GHC

GHC's `-Werror=deriving-defaults` makes its warning an error with the fork's
code, `GHC-20042`; the [Classes and
instances](../../transformations/classes.md) chapter's section "Deriving
without a strategy" shows GHC's verdicts under it. A module's own
`OPTIONS_GHC` pragma that turns the warning off overrides the option, so
delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-17.
- Now: Error, no flag. Under both DeriveAnyClass and
  GeneralizedNewtypeDeriving, a newtype deriving a class stock deriving
  cannot handle, with no strategy, stops the module; GHC picked
  DeriveAnyClass.
- Codes: `TcRnDerivingDefaults`: GHC-20042, an error that says which
  strategies to write; the DerivingStrategies hint is gone.
- Groups: `-Wdefault`.
