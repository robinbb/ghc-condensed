---
title: "LexicalNegation"
flag: "LexicalNegation"
kind: extension
summary: >-
  Deleted extension, hard-coded on: the spaces around a minus sign decide
  whether it negates or subtracts, and a negation binds tighter than every
  operator.
codes:
  - GHC-46537
  - GHC-58481
  - GHC-83865
  - GHC-39999
  - GHC-88464
  - GHC-88747
  - GHC-46878
staging:
  - "-XLexicalNegation"
---

## What changed

In GHC, LexicalNegation (off by default, and in no edition) makes a minus
sign a negation when a space or an opening bracket comes before it and none
comes after it, and the operator otherwise. In ghc-condensed the extension
is deleted and always on: `f -x` is `f (-x)`, `(- x)` is a section,
`y = - 5` is a parse error, and `-log x` negates the function `log`, a type
error. A negation binds tighter than every operator. Before one that binds
tighter than `+`, as in `-x ^ 2`, the fork reports an error, which GHC under
the extension does not. It makes an exception for `*` and `/`, whose results
stay the same for the usual types of numbers, but not for `Complex` or the
types of Data.Fixed.

## What to do

- Put a space on both sides of a subtraction's sign, none after a
  negation's, and brackets where a negation comes before a function call or
  a tighter operator, as [Syntax and literals: Negation and
  subtraction](../../transformations/syntax.md#negation-and-subtraction)
  shows.
- Put a negated product or quotient of a complex number, or of a type of
  Data.Fixed, in brackets: `-(z / 2)`. Neither compiler reports the change
  of the result.
- Delete the extension wherever it is named: in `LANGUAGE` pragmas, where
  ghc-condensed rejects it as an unsupported extension (`GHC-46537`), and in
  `-X` options, including a Cabal file's `default-extensions`, where it is
  an unrecognised flag. A module that already had it still meets the new
  error for `-x ^ 2`, and there the brackets that keep its meaning are
  `(-x) ^ 2`.

::: {include=negation-before-power}
:::

## Staging with GHC

GHC's `-XLexicalNegation` turns the extension on in every module. It
reports every form that the fork reports but a negation before a tighter
operator, whose result it changes: rewrite those first, and the products
and quotients that neither reports. Delete the extension's `LANGUAGE`
pragmas before the move to ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: On.
- Editions: none.
- Stability: Uncategorized; the user's guide gives no stability status.
- Notes: `f -x` is `f (-x)`, `(- x)` a section, and `- x` elsewhere a parse
  error. `-x ^ 2`, whose value would change silently, is an error, as before
  any operator tighter than 6 but `*` and `/`.
