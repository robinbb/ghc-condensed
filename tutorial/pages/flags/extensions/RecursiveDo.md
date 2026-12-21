---
title: "RecursiveDo"
flag: "RecursiveDo"
kind: extension
summary: >-
  Deleted extension, hard-coded off: there are no `rec` statements and no
  `mdo` blocks.
codes:
  - GHC-07626
  - GHC-46537
staging:
  - "-XNoRecursiveDo"
---

## What changed

RecursiveDo adds the `rec` statement and the `mdo` block, whose bindings may
use each other. In ghc-condensed the extension is deleted with both forms,
and `rec` and `mdo` are ordinary names.

## What to do

- Tie the knot with `mfix`, as the [`do`
  notation](../../transformations/do-notation.md) chapter shows in its
  section "Recursive `do` blocks".
- Delete the extension wherever it is named, in either form (`RecursiveDo`
  or `NoRecursiveDo`): in `LANGUAGE` pragmas, where ghc-condensed rejects it
  as an unsupported extension (`GHC-46537`), and in `-X` options, including
  a Cabal file's `default-extensions`, where it is an unrecognised flag.

::: {include=recursive-do}
:::

## Staging with GHC

The extension is in no edition, so GHC has it off too unless a pragma, a
Cabal file or an option names it: delete those, and GHC rejects what the
fork rejects. `-XNoRecursiveDo` serves against an `-X` option of a build
tool; a module's own pragma overrides it.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: Off.
- Editions: none.
- Stability: Stable.
- Notes: There is no recursive do-notation: `mdo` is an ordinary identifier
  and `rec` a keyword of arrow notation alone; knots are tied with `mfix`.
  Hard-coding it on stole two keywords from every module.
