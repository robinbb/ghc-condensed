---
title: "-Wunused-imports"
flag: "-Wunused-imports"
kind: warning
summary: >-
  Deleted warning flag. An import from which a module uses nothing, and
  an import item that it does not use, are errors, GHC-66111 and
  GHC-38856, whatever the flags.
codes:
  - GHC-66111
  - GHC-38856
  - GHC-93741
staging:
  - "-XRebindableSyntax"
  - "-Werror=unused-imports"
---

## What changed

In GHC, `-Wunused-imports` (in `-W`) warns about an import from which the
module uses nothing and about the items of an import list that it does
not use. In ghc-condensed the flag is deleted, and both are errors,
`GHC-66111` and `GHC-38856`, under `-w` too. A `{-# SOURCE #-}` import
that no cycle needs stays a warning, which no flag controls.

## What to do

- Delete the unused import, or the unused item. Keep an import that the
  module needs only for its instances as `import M ()`, and of a name
  imported twice, delete the item that the fork reports. The
  [Imports and exports](../../transformations/imports.md) chapter shows
  each, in its section "Unused imports".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=unused-import-item}
:::

## Staging with GHC

GHC's `-Werror=unused-imports` makes its warnings errors with the fork's
codes, `GHC-66111` and `GHC-38856`. Pair it with `-XRebindableSyntax`, or
GHC reports the imports of the names that the fork's syntax uses, such as
`fromInteger`, as unused; the [Imports and
exports](../../transformations/imports.md) chapter's section "Unused
imports" shows GHC's verdicts under both. A module's own `OPTIONS_GHC`
pragma that turns the warning off overrides the option, so delete such
pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-11-30.
- Now: Error, no flag; the SOURCE-import case a warning no flag controls.
- Codes: `TcRnUnusedImport`: GHC-66111 (a whole import) and GHC-38856
  (listed names), errors. GHC-88907, `DriverUnnecessarySourceImports` (a
  `{-# SOURCE #-}` import no cycle needs), shared the flag and is a warning
  no flag controls, since only `--make` logs it. GHC-52986,
  `DodgyImportsWildcard`, retired: a wildcard matching nothing is this error
  now.
- Groups: `-W`.
