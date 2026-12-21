---
title: "-Wdodgy-imports"
flag: "-Wdodgy-imports"
kind: warning
summary: >-
  Deleted warning flag. An import item that cannot mean what it says (a
  `T(..)` with nothing to bring along, a `hiding` clause naming what the
  module does not export) is an error, whatever the flags.
codes:
  - GHC-99623
  - GHC-61689
  - GHC-10237
  - GHC-93741
staging:
  - "-Werror=dodgy-imports"
---

## What changed

In GHC, `-Wdodgy-imports` (in `-W`) warns about an import item that
cannot mean what it seems to say. In ghc-condensed the flag is deleted,
and such an item is an error, under `-w` too: `GHC-99623` for a `T(..)`
item whose `T` has nothing to bring along (a type synonym, a type
imported abstractly, a class without methods), `GHC-61689` for a `hiding`
clause naming something that the module does not export, and `GHC-10237`
for a hidden child that its parent lacks.

## What to do

- Name a type synonym or an abstract type without `(..)`, and delete from a
  `hiding` clause the names that the module does not export, as the
  [Imports and exports](../../transformations/imports.md) chapter shows in
  its section "Dodgy imports".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=synonym-with-dotdot}
:::

## Staging with GHC

GHC's `-Werror=dodgy-imports` makes its warning an error with the fork's
code, `GHC-99623`; the [Imports and
exports](../../transformations/imports.md) chapter's section "Dodgy imports"
shows GHC's verdicts under it. A `hiding` clause that names what the module
does not export is reported with `GHC-61689`, as in the fork. A module's own
`OPTIONS_GHC` pragma that turns the warning off overrides the option, so
delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-11-30.
- Now: Error, no flag.
- Codes: `TcRnDodgyImports`: GHC-99623 (a `T(..)` item with nothing to bring
  along: a synonym, an abstract type, an associated type, a class without
  methods), GHC-61689 (a `hiding` clause naming what the module does not
  export) and GHC-10237 (a child the hidden parent lacks), errors with the
  warning's messages.
- Groups: `-W`.
