---
title: "QualifiedDo"
flag: "QualifiedDo"
kind: extension
summary: >-
  Deleted extension, hard-coded off: `M.do` is not syntax.
codes:
  - GHC-76037
  - GHC-40280
  - GHC-46537
staging:
  - "-XNoQualifiedDo"
---

## What changed

Under QualifiedDo, `M.do` starts a `do` block that uses the operations of
the module `M`. In ghc-condensed the extension is deleted. A plain `do`
block already uses the operations in scope, since RebindableSyntax is always
on.

## What to do

- Write the operators out, or import them by name and use a plain `do`, as
  the [`do` notation](../../transformations/do-notation.md) chapter shows in
  its section "Qualified `do` blocks".
- Delete the extension wherever it is named, in either form (`QualifiedDo`
  or `NoQualifiedDo`): in `LANGUAGE` pragmas, where ghc-condensed rejects it
  as an unsupported extension (`GHC-46537`), and in `-X` options, including
  a Cabal file's `default-extensions`, where it is an unrecognised flag.

::: {include=qualified-do}
:::

## Staging with GHC

The extension is in no edition, so GHC has it off too unless a pragma, a
Cabal file or an option names it: delete those, and GHC rejects what the
fork rejects. `-XNoQualifiedDo` serves against an `-X` option of a build
tool; a module's own pragma overrides it.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: Off.
- Editions: none.
- Stability: Stable.
- Notes: `M.do` is a parse error; a `do` block uses the `>>=`, `>>` and
  `fail` in scope, which `RebindableSyntax` can redirect. Template Haskell's
  `DoE` loses its module qualifier. No corpus package used it.
