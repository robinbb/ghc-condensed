---
title: "NegativeLiterals"
flag: "NegativeLiterals"
kind: extension
summary: >-
  Deleted extension, hard-coded on: a number with its minus sign is one
  literal, which calls no `negate`.
codes:
  - GHC-46537
  - GHC-38856
  - GHC-83865
staging:
  - "-XNegativeLiterals"
---

## What changed

In GHC, NegativeLiterals (off by default, and in no edition) makes `-5` one
literal, `fromInteger (-5)`, instead of `negate (fromInteger 5)`. In
ghc-condensed the extension is deleted and always on, as a part of what
[LexicalNegation](LexicalNegation.md) did. `f -5` is therefore an
application, and a module whose only negations are literals does not use
`negate`.

## What to do

- Put a space on both sides of a subtraction's sign, and take `negate` out
  of an import list that only literals needed, as [Syntax and literals:
  Negation and
  subtraction](../../transformations/syntax.md#negation-and-subtraction)
  explains.
- Look at negative literals of the types of Data.Fixed: one with more
  decimals than its type holds is rounded the other way, without a report.
- Write a negative literal of a `Complex` type as `negate 2`. The imaginary
  part of `-2` is 0, where GHC has -0, and neither compiler reports it.
- Delete the extension wherever it is named: in `LANGUAGE` pragmas, where
  ghc-condensed rejects it as an unsupported extension (`GHC-46537`), and in
  `-X` options, including a Cabal file's `default-extensions`, where it is
  an unrecognised flag.

::: {include=minus-argument}
:::

## Staging with GHC

GHC's `-XNegativeLiterals` turns the extension on in every module, but
gives the fork's meaning to literals only; `-XLexicalNegation` includes it
and covers `f -x` as well. Delete the extension's `LANGUAGE` pragmas before
the move to ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Literals.
- Hard-coded: On.
- Editions: none.
- Stability: Uncategorized; the user's guide gives no stability status.
- Notes: `-5` is one literal, `fromInteger (-5)`, and calls no `negate`;
  `-0.0` still does. Part of LexicalNegation, so it went with it. A
  `fromRational` that rounds down sees it: `-38.001 :: Centi` is -38.01.
