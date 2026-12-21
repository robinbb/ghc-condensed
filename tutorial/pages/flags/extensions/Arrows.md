---
title: "Arrows"
flag: "Arrows"
kind: extension
summary: >-
  Deleted extension, hard-coded off: there is no arrow notation.
codes:
  - GHC-58481
  - GHC-46537
staging:
  - "-XNoArrows"
---

## What changed

Arrows adds `proc` expressions and the commands inside them (`f -< x`). In
ghc-condensed the extension is deleted with the notation, and arrow programs
use the combinators of Control.Arrow, which are unchanged.

## What to do

- Write the arrow with combinators, as the [Syntax and
  literals](../../transformations/syntax.md) chapter shows in its section
  "Arrow notation".
- Delete the extension wherever it is named, in either form (`Arrows` or
  `NoArrows`): in `LANGUAGE` pragmas, where ghc-condensed rejects it as an
  unsupported extension (`GHC-46537`), and in `-X` options, including a
  Cabal file's `default-extensions`, where it is an unrecognised flag.

::: {include=arrow-notation}
:::

## Staging with GHC

The extension is in no edition, so GHC has it off too unless a pragma, a
Cabal file or an option names it: delete those, and GHC rejects what the
fork rejects. `-XNoArrows` serves against an `-X` option of a build tool; a
module's own pragma overrides it.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: Off.
- Editions: none.
- Stability: Uncategorized; the user's guide gives no stability status.
- Notes: There is no arrow notation: `proc`, `rec`, `-<`, `>-`, `-<<`,
  `>>-`, `(|` and `|)` are not syntax, and the command tree with its
  typechecker and desugarer is gone; arrow programs use the combinators. One
  corpus package used it in built code.
