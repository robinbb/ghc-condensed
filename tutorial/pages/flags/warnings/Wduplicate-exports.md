---
title: "-Wduplicate-exports"
flag: "-Wduplicate-exports"
kind: warning
summary: >-
  Deleted warning flag. An export list that exports an entity twice is an
  error, GHC-47854, whatever the flags.
codes:
  - GHC-47854
  - GHC-51876
  - GHC-34992
  - GHC-31584
  - GHC-93741
staging:
  - "-Werror=duplicate-exports"
---

## What changed

In GHC, `-Wduplicate-exports` (on by default) warns about an export list
that exports something twice. In ghc-condensed the flag is deleted, and
the duplicate is an error, under `-w` too: `GHC-47854` for an entity
named in two items, or named in one and covered by another, `GHC-51876`
for a `module M` item given twice, `GHC-34992` for a namespace wildcard
given twice and `GHC-31584` for a named default given twice.

## What to do

- Keep one of the two items, as the
  [Imports and exports](../../transformations/imports.md) chapter shows in
  its section "Exports".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=duplicate-export}
:::

## Staging with GHC

GHC's `-Werror=duplicate-exports` makes its warning an error with the fork's
code, `GHC-47854`; the [Imports and
exports](../../transformations/imports.md) chapter's section "Exports" shows
GHC's verdicts under it. A module's own `OPTIONS_GHC` pragma that turns the
warning off overrides the option, so delete such pragmas first ([The porting
loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-08.
- Now: Error, no flag.
- Codes: GHC-47854, `TcRnDuplicateExport` (an entity named explicitly in two
  items, or alone in one and covered by another), GHC-51876,
  `TcRnDupeModuleExport` (`module M` twice), GHC-34992,
  `TcRnDupeWildcardExport` (a namespace wildcard twice) and GHC-31584,
  `TcRnDuplicateNamedDefaultExport` (a named default twice), errors with the
  warning's messages.
- Groups: `-Wdefault`.
