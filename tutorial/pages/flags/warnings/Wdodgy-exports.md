---
title: "-Wdodgy-exports"
flag: "-Wdodgy-exports"
kind: warning
summary: >-
  Deleted warning flag. An export item that exports less than it says (a
  `T(..)` with nothing to export, a `module M` that exports nothing, a
  wildcard that matches nothing) is an error, whatever the flags.
codes:
  - GHC-75356
  - GHC-64649
  - GHC-09224
  - GHC-93741
---

## What changed

In GHC, `-Wdodgy-exports` (in `-W`) warns about an export item that
exports less than it says. In ghc-condensed the flag is deleted, and such
an item is an error, under `-w` too: `GHC-75356` for a `T(..)` item whose
`T` has nothing to export along with it (a type synonym, a type or data
family, a class without methods, a type imported abstractly),
`GHC-64649` for a `module M` item that exports nothing, and `GHC-09224`
for a `type ..` or `data ..` wildcard that matches nothing.

## What to do

- Export a type synonym or an abstract type without `(..)`, and delete a
  `module M` item that exports nothing, as the
  [Imports and exports](../../transformations/imports.md) chapter shows in
  its section "Exports".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=synonym-export-with-dotdot}
:::

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-08.
- Now: Error, no flag.
- Codes: `TcRnDodgyExports`: GHC-75356 (`DodgyExportsEmptyParent`, a `T(..)`
  item with nothing to bring along: a synonym, a type or data family, a
  class without methods, a type imported abstractly), GHC-64649
  (`DodgyExportsNullModule`, a `module M` item that exports nothing; a
  signature file's is exempt, being a requirement the merge fills) and
  GHC-09224 (`DodgyExportsWildcard`, a `type ..` or `data ..` wildcard
  matching nothing), errors with the warning's messages.
- Groups: `-W`.
