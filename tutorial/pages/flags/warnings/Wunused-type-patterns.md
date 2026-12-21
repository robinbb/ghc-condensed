---
title: "-Wunused-type-patterns"
flag: "-Wunused-type-patterns"
kind: warning
summary: >-
  Deleted warning flag. A type variable that a type family equation's
  or instance's patterns bind and its right-hand side does not use is an
  error, GHC-40910, whatever the flags.
codes:
  - GHC-40910
  - GHC-93741
staging:
  - "-XTypeFamilies"
  - "-Werror=unused-type-patterns"
---

## What changed

In GHC, `-Wunused-type-patterns` (outside `-Wall`) warns about a type
variable bound by the patterns of a type family or data family instance (a
`type instance`, a `data instance`, an equation of a closed family, an
associated instance) that the right-hand side does not use. In
ghc-condensed the flag is deleted and such a variable is an error,
`GHC-40910`, under `-w` too. A variable that occurs twice in the patterns,
or the class variable of an associated instance, counts as used, and a
name that begins with an underscore is never reported.

## What to do

- Replace the variable with a wildcard, `_`, as the
  [Names and bindings](../../transformations/bindings.md) chapter shows in
  its section "Unused type patterns", after deleting the module's
  `TypeFamilies` pragma, which the fork rejects first. A variable that an
  explicit `forall` binds takes a name that begins with an underscore
  instead, since a wildcard cannot be a `forall` binder.
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=unused-type-pattern}
:::

## Staging with GHC

GHC's `-Werror=unused-type-patterns` makes its warning an error with the
fork's code, `GHC-40910`, and `-XTypeFamilies` turns the extension on in
every module, as the fork does, so that the `TypeFamilies` pragmas can be
deleted; the [Names and bindings](../../transformations/bindings.md)
chapter's section "Unused type patterns" shows GHC's verdicts under both. A
module's own `OPTIONS_GHC` pragma that turns the warning off overrides the
option, so delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-14.
- Now: Error, no flag. A type variable bound by the patterns of a type
  family or data family instance and not used on the right-hand side stops
  the module; one used twice in the patterns, or a class instance variable
  of an associated type, is used, and an underscore name is never reported.
- Codes: `TcRnUnusedName` with the `UnusedNameTypePattern` provenance:
  GHC-40910, an error with the warning's message.
- Groups: none (outside `-Wall`).
