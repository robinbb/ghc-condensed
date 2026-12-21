---
title: "-Wunused-foralls"
flag: "-Wunused-foralls"
kind: warning
summary: >-
  Deleted warning flag. A type variable that an explicit `forall` binds and
  the type never mentions is an error, GHC-54180, whatever the flags.
codes:
  - GHC-54180
  - GHC-93741
staging:
  - "-Werror=unused-foralls"
---

## What changed

In GHC, `-Wunused-foralls` (in `-W`) warns about a type variable bound by
an explicit `forall` (in a signature, a nested or existential `forall`, a
kind signature, a rule's type binders) that the rest of the type does not
mention. In ghc-condensed the flag is deleted and such a binder is an
error, `GHC-54180`, under `-w` too. The binders of a declaration's head
stay exempt.

## What to do

- Delete the binder, as the
  [Names and bindings](../../transformations/bindings.md) chapter shows in
  its section "Unused `forall` binders". A type variable cannot take an
  underscore in a `forall`.
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=unused-forall}
:::

## Staging with GHC

GHC's `-Werror=unused-foralls` makes its warning an error with the fork's
code, `GHC-54180`; the [Names and
bindings](../../transformations/bindings.md) chapter's section "Unused
`forall` binders" shows GHC's verdicts under it. A module's own
`OPTIONS_GHC` pragma that turns the warning off overrides the option, so
delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-12.
- Now: Error, no flag.
- Codes: GHC-54180, `TcRnUnusedQuantifiedTypeVar`: a type variable bound by
  an explicit `forall` (a signature, a nested or an existential `forall`, a
  kind signature, a rule's type binders; a visible `forall a ->` too) that
  the rest of the type does not mention. A declaration head's binders stay
  exempt, since dropping one changes the kind.
- Groups: `-W`.
