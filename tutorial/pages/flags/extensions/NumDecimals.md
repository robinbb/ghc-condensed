---
title: "NumDecimals"
flag: "NumDecimals"
kind: extension
summary: >-
  Deleted extension, hard-coded off: a literal with a decimal point or an
  exponent is always fractional.
codes:
  - GHC-39999
  - GHC-76037
  - GHC-46537
staging:
  - "-XNoNumDecimals"
---

## What changed

Under NumDecimals, a literal such as `1.5e3`, whose value is whole, may have
an integral type. In ghc-condensed the extension is deleted and such a
literal needs a `Fractional` type.

## What to do

- Write the integer's digits out, as the [Syntax and
  literals](../../transformations/syntax.md) chapter shows in its section
  "Integers with a decimal point or an exponent".
- Delete the extension wherever it is named, in either form (`NumDecimals`
  or `NoNumDecimals`): in `LANGUAGE` pragmas, where ghc-condensed rejects it
  as an unsupported extension (`GHC-46537`), and in `-X` options, including
  a Cabal file's `default-extensions`, where it is an unrecognised flag.

::: {include=integral-decimal}
:::

## Staging with GHC

The extension is in no edition, so GHC has it off too unless a pragma, a
Cabal file or an option names it: delete those, and GHC rejects what the
fork rejects. `-XNoNumDecimals` serves against an `-X` option of a build
tool; a module's own pragma overrides it.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Literals.
- Hard-coded: Off.
- Editions: none.
- Stability: Stable.
- Notes: A literal with a decimal point or an exponent is always fractional,
  so `1e6 :: Int` is a type error. In no edition, and whether `1.5e1` was
  integral depended on its value, which surprised readers.
