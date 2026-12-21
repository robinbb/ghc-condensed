---
title: "-Wderiving-typeable"
flag: "-Wderiving-typeable"
kind: warning
summary: >-
  Deleted warning flag. Deriving `Typeable` is an error, GHC-90584, whatever
  the flags.
codes:
  - GHC-90584
  - GHC-93741
staging:
  - "-Werror=deriving-typeable"
---

## What changed

In GHC, `-Wderiving-typeable` (in `-Wall`) warns about `Typeable` in a
deriving clause, or a standalone `deriving instance Typeable T`, and skips
it, since every type has the instance already. In ghc-condensed the flag is
deleted and such a declaration is an error, `GHC-90584`, under `-w` too.

## What to do

- Delete `Typeable` from the deriving clause, as the [Classes and
  instances](../../transformations/classes.md) chapter shows in its section
  "Derived `Typeable`".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=derived-typeable}
:::

## Staging with GHC

GHC's `-Werror=deriving-typeable` makes its warning an error with the fork's
code, `GHC-90584`; the [Classes and
instances](../../transformations/classes.md) chapter's section "Derived
`Typeable`" shows GHC's verdicts under it. A module's own `OPTIONS_GHC`
pragma that turns the warning off overrides the option, so delete such
pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-14.
- Now: Error, no flag. `Typeable` in a deriving clause, or a standalone
  `deriving instance Typeable T`, stops the module; every type has had its
  instance since GHC 7.10 and the declaration did nothing.
- Codes: `TcRnUselessTypeable`: GHC-90584, an error ("Typeable cannot be
  derived: every type has a Typeable instance already").
- Groups: `-Wall`.
