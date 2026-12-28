---
title: "-Wname-shadowing"
flag: "-Wname-shadowing"
kind: warning
summary: >-
  Deleted warning flag. A binding that gives an enclosing local binding, a
  top-level definition or an unqualified import's name a new meaning is an
  error, GHC-63397, whatever the flags.
codes:
  - GHC-63397
  - GHC-93741
staging:
  - "-Werror=name-shadowing"
---

## What changed

In GHC, `-Wname-shadowing` (in `-Wall`) warns about a binding that shadows
another: a local binding, a pattern variable, a type variable of an
explicit `forall` or a rule binder named like an enclosing local binding,
a top-level definition or a name imported unqualified. In ghc-condensed
the flag is deleted and such a binding is an error, `GHC-63397`, under
`-w` too. A name that begins with an underscore, a variable named like a
record field, and derived code are exempt. GHC exempts the field's name
only under NamedFieldPuns or RecordWildCards; the fork has puns always on.

## What to do

- Rename the inner binding, never the outer one, and every use of it within
  its scope, as the [Names and bindings](../../transformations/bindings.md)
  chapter shows in its section "Shadowing". A use left with the old name
  silently refers to the outer binding.
- Rename nothing for a clash with a temporary whole `import Prelude`: hide
  the Prelude's name until a list replaces the import
  ([Reports that the whole import
  causes](../../transformations/imports.md#reports-that-the-whole-import-causes)).
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=shadowing-local}
:::

## Staging with GHC

GHC's `-Werror=name-shadowing` makes its warning an error with the fork's
code, `GHC-63397`; the [Names and
bindings](../../transformations/bindings.md) chapter's section "Shadowing"
shows GHC's verdicts under it. A module's own `OPTIONS_GHC` pragma that
turns the warning off overrides the option, so delete such pragmas first
([The porting loop](../../porting.md)). In a Haskell2010 module, add
`-XNamedFieldPuns`, which gives GHC the fork's exemption for a variable
named like a record field
([NamedFieldPuns](../extensions/NamedFieldPuns.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-17.
- Now: Error, no flag. A local binding, a pattern variable, a type variable
  of an explicit `forall` or a rule binder that has the name of an enclosing
  local binding, a top-level definition or an unqualified import stops the
  module. Exempt: an underscore name, a variable named like a record field
  (puns always on since 2026-12-23), a GHCi prompt statement's own
  binders, derived code.
- Codes: `TcRnShadowedName`: GHC-63397, an error.
- Groups: `-Wall`.
