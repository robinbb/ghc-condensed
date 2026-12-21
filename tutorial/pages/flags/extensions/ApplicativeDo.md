---
title: "ApplicativeDo"
flag: "ApplicativeDo"
kind: extension
summary: >-
  Deleted extension, hard-coded off: a `do` block always uses `>>=` and
  `>>`, and needs a `Monad`.
codes:
  - GHC-39999
  - GHC-76037
  - GHC-46537
staging:
  - "-XNoApplicativeDo"
---

## What changed

Under ApplicativeDo, a `do` block whose statements do not use each other's
results is compiled with `<$>` and `<*>`, and needs only an `Applicative`.
In ghc-condensed the extension is deleted and every `do` block is compiled
with `>>=` and `>>`.

A block at a type that does have a `Monad` instance still compiles without
the extension. Its meaning changes if the type's `<*>` does more than its
`>>=`, such as collecting errors.

## What to do

- Write independent statements with `<$>` and `<*>`, as the [`do`
  notation](../../transformations/do-notation.md) chapter shows in its
  section "Applicative `do` blocks". Look at every `do` block of the module,
  not only at those that an error names.
- Delete the extension wherever it is named, in either form (`ApplicativeDo`
  or `NoApplicativeDo`): in `LANGUAGE` pragmas, where ghc-condensed rejects
  it as an unsupported extension (`GHC-46537`), and in `-X` options,
  including a Cabal file's `default-extensions`, where it is an unrecognised
  flag.

::: {include=applicative-do}
:::

## Staging with GHC

The extension is in no edition, so GHC has it off too unless a pragma, a
Cabal file or an option names it: delete those, and GHC rejects what the
fork rejects. `-XNoApplicativeDo` serves against an `-X` option of a build
tool; a module's own pragma overrides it.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: Off.
- Editions: none.
- Stability: Uncategorized; the user's guide gives no stability status.
- Notes: A `do` block always desugars through `>>=` and `>>`, never `<$>`
  and `<*>`, so do-notation needs `Monad`; independent statements are
  written applicatively by hand. Four corpus packages used it.
