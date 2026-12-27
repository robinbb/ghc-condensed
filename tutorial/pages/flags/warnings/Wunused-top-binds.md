---
title: "-Wunused-top-binds"
flag: "-Wunused-top-binds"
kind: warning
summary: >-
  Deleted warning flag. A top-level definition that the module neither
  exports nor uses is an error, GHC-40910, whatever the flags.
codes:
  - GHC-40910
  - GHC-93741
staging:
  - "-Werror=unused-top-binds"
---

## What changed

In GHC, `-Wunused-top-binds` (in `-W`) warns about a top-level definition
that the module neither exports nor uses: a function or a variable, a type
or a class, a data constructor, a record field, a class method. In
ghc-condensed the flag is deleted and such a definition is an error,
`GHC-40910`, under `-w` too. Use is counted from the exports, so a
definition that only an unused one uses is unused too. A module without
an export list exports everything and is never affected, and a name that
begins with an underscore is never reported. Such a name keeps nothing
alive, though: a definition that only an unused underscore definition
mentions is unused too, where GHC counted it as used (since 2026-12-23).
`-Wunused-binds`, of which this flag was the last member, is gone as well.

## What to do

- Delete the definition, as the [Names and
  bindings](../../transformations/bindings.md) chapter shows in its section
  "Unused top-level definitions". Export it only when it was clearly meant
  to be public, since an export changes the module's interface. An
  underscore definition that nothing uses goes with what only it mentions.
- Do this before the other rewrites: one build with GHC's plain
  `-Wunused-top-binds` lists every module's dead definitions, whose other
  faults then need no fix.
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=unused-top-level}
:::

## Staging with GHC

GHC's `-Werror=unused-top-binds` makes its warning an error with the fork's
code, `GHC-40910`; the [Names and
bindings](../../transformations/bindings.md) chapter's section "Unused
top-level definitions" shows GHC's verdicts under it. GHC does not
report a definition that only an underscore definition mentions, so no
option stages that case. A module's own `OPTIONS_GHC` pragma that turns
the warning off overrides the option, so delete such pragmas first ([The
porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-13.
- Now: Error, no flag.
- Codes: GHC-40910, `TcRnUnusedName` with the `UnusedNameTopDecl` provenance
  (the code stays live for the others): a top-level definition that is
  neither exported nor used, a function or variable, a type constructor or
  class, a data constructor, a record field or a class method. A name
  beginning with an underscore is never reported; a module without an export
  list is never affected; in an hs-boot file only a definition without a
  parent is reported. The `UnusedNameImported` provenance, which nothing
  produced, is gone.
- Groups: `-W`, `-Wunused-binds`, which it was the last member of: the group
  is gone too.
