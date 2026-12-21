---
title: "ExplicitNamespaces"
flag: "ExplicitNamespaces"
kind: extension
summary: >-
  Deleted extension, hard-coded on: the keywords `type` and `data` are
  always accepted before a name in import and export lists, fixity
  declarations, pragmas, expressions and patterns.
codes:
  - GHC-46537
  - GHC-58481
staging:
  - "-XExplicitNamespaces"
---

## What changed

ExplicitNamespaces allows the keywords `type` and `data` before a name, to
say which namespace the name belongs to. GHC2024 enables it, and so do
TypeFamilies and TypeOperators. In ghc-condensed the extension is deleted
and its behaviour is always on, so the keywords are accepted in import
and export lists, fixity declarations, pragmas, expressions and patterns.
The older keyword `pattern` in import and export lists is gone.

## What to do

- Write `data` where an import or export list wrote `pattern`, as the
  [Imports and exports](../../transformations/imports.md) chapter shows in
  its section "The `pattern` namespace".
- Delete the extension wherever it is named: in `LANGUAGE` pragmas, where
  ghc-condensed rejects it as an unsupported extension (`GHC-46537`), and in
  `-X` options, including a Cabal file's `default-extensions`, where it is
  an unrecognised flag.

::: {include=pattern-namespace}
:::

## Staging with GHC

GHC2024, GHC's default language, includes the extension, and
`-XExplicitNamespaces` turns it on for a package that names an older
language. Delete the extension's `LANGUAGE` pragmas before the move to
ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: On.
- Editions: GHC2024; also implied by TypeFamilies and TypeOperators.
- Stability: Uncategorized; the user's guide lists it as included in
  GHC2024.
- Notes: The `type` and `data` namespace keywords are always accepted in
  import and export lists, fixity declarations, pragmas, expressions and
  patterns. GHC2024 enables it, and the keywords are unambiguous.
