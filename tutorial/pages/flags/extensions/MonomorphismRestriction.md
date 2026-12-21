---
title: "MonomorphismRestriction"
flag: "MonomorphismRestriction"
kind: extension
summary: >-
  Deleted extension, hard-coded off: a binding without a signature is
  generalised over its class constraints whatever its shape.
codes:
  - GHC-39999
  - GHC-46537
staging:
  - "-XNoMonomorphismRestriction"
---

## What changed

Under the monomorphism restriction, a binding without arguments and without
a signature is not generalised over a class constraint; its uses in the
module fix its type. Every edition of GHC turns the restriction on. In
ghc-condensed the extension is deleted and the restriction is always off:
`plus = (+)` works at every numeric type.

A program can meet three effects: an ambiguous type where the uses had fixed
one (`GHC-39999`), a default type, `Integer` or `Double`, where the uses had
fixed another, and a constant computed at each use where it had been shared.

## What to do

- Write the type that the restriction inferred as a signature, as the [Types
  and signatures](../../transformations/types.md) chapter shows in its
  section "Top-level bindings that were kept monomorphic".
- Delete the extension wherever it is named, in either form
  (`MonomorphismRestriction` or `NoMonomorphismRestriction`): in `LANGUAGE`
  pragmas, where ghc-condensed rejects it as an unsupported extension
  (`GHC-46537`), and in `-X` options, including a Cabal file's
  `default-extensions`, where it is an unrecognised flag.

::: {include=monomorphic-binding}
:::

## Staging with GHC

GHC's `-XNoMonomorphismRestriction` turns the restriction off, as the fork
does, and GHC then reports the same ambiguous types. `-Wtype-defaults`
beside it shows the uses that take a default type.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: Off.
- Editions: Haskell98, Haskell2010, GHC2021, GHC2024.
- Stability: Stable.
- Notes: A binding without a type signature is generalised over its class
  constraints whatever its shape, as GHCi has done since 7.8; `plus = (+)`
  is polymorphic. A signature keeps a constant monomorphic and shared.
