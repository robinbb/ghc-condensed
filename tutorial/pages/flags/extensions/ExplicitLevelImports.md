---
title: "ExplicitLevelImports"
flag: "ExplicitLevelImports"
kind: extension
summary: >-
  Deleted extension, hard-coded off: an import has no `splice` or `quote`
  modifier.
codes:
  - GHC-58481
  - GHC-46537
staging:
  - "-XNoExplicitLevelImports"
---

## What changed

Under ExplicitLevelImports, an import says with `splice` or `quote` at which
Template Haskell level its names serve. In ghc-condensed the extension is
deleted with both modifiers, and an imported name may be used at any level.

## What to do

- Delete the modifiers, as the [Imports and
  exports](../../transformations/imports.md) chapter shows in its section
  "Level imports".
- Delete the extension wherever it is named, in either form
  (`ExplicitLevelImports` or `NoExplicitLevelImports`): in `LANGUAGE`
  pragmas, where ghc-condensed rejects it as an unsupported extension
  (`GHC-46537`), and in `-X` options, including a Cabal file's
  `default-extensions`, where it is an unrecognised flag.

::: {include=level-import}
:::

## Staging with GHC

The extension is in no edition, so GHC has it off too unless a pragma, a
Cabal file or an option names it: delete those, and GHC rejects what the
fork rejects. `-XNoExplicitLevelImports` serves against an `-X` option of a
build tool; a module's own pragma overrides it.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Other.
- Hard-coded: Off.
- Editions: none; it switched ImplicitStagePersistence off.
- Stability: Uncategorized; the user's guide gives no status (added in
  9.14.1).
- Notes: The `splice` and `quote` import modifiers are gone, with the levels
  they gave imported names and the module stages the driver derived from
  them (proposal 682). No corpus package used them.
