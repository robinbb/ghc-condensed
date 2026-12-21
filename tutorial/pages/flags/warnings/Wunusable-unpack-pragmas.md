---
title: "-Wunusable-unpack-pragmas"
flag: "-Wunusable-unpack-pragmas"
kind: warning
summary: >-
  Deleted warning flag. An UNPACK pragma that GHC cannot honour is an error,
  GHC-40091, whatever the flags.
codes:
  - GHC-40091
  - GHC-93741
staging:
  - "-Werror=unusable-unpack-pragmas"
---

## What changed

In GHC, `-Wunusable-unpack-pragmas`, on by default, warns about an
`{-# UNPACK #-}` pragma on a field that cannot be stored unpacked, such as a
function, and ignores the pragma. In ghc-condensed the flag is deleted and
such a pragma is an error, `GHC-40091`, under `-w` too.

## What to do

- Delete the pragma and keep the strictness flag, as the [Optimisation
  pragmas](../../transformations/pragmas.md) chapter shows in its section
  "Unusable UNPACK pragmas".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=unusable-unpack}
:::

## Staging with GHC

GHC's `-Werror=unusable-unpack-pragmas` makes its warning an error with the
fork's code, `GHC-40091`; the [Optimisation
pragmas](../../transformations/pragmas.md) chapter's section "Unusable
UNPACK pragmas" shows GHC's verdicts under it. A module's own `OPTIONS_GHC`
pragma that turns the warning off overrides the option, so delete such
pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-15.
- Now: Error, no flag. An `{-# UNPACK #-}` pragma GHC cannot honour, on a
  function type, a recursive use of the type, a sum it cannot unpack or a
  family application with no instance in scope, stops the module; an
  indefinite Backpack unit and `-O0` stay exempt.
- Codes: `TcRnBadFieldAnnotation` with `UnusableUnpackPragma`: GHC-40091, an
  error with the warning's message less its "Ignoring".
- Groups: `-Wdefault`.
