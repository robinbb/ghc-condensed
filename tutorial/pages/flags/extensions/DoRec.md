---
title: "DoRec"
flag: "DoRec"
kind: extension
summary: >-
  Deleted extension, a deprecated alias of RecursiveDo, which is deleted
  too.
codes:
  - GHC-46537
staging:
  - "-XNoRecursiveDo"
  - "-Werror=deprecated-flags"
---

## What changed

In GHC, `DoRec` is a deprecated name of [RecursiveDo](RecursiveDo.md).
ghc-condensed has neither name, and no recursive `do` blocks.

## What to do

- Rewrite the `rec` statements, as the [`do`
  notation](../../transformations/do-notation.md) chapter shows in its
  section "Recursive `do` blocks".
- Delete the extension wherever it is named, in either form (`DoRec` or
  `NoDoRec`): in `LANGUAGE` pragmas, where ghc-condensed rejects it as an
  unsupported extension (`GHC-46537`), and in `-X` options, including a
  Cabal file's `default-extensions`, where it is an unrecognised flag.

## Staging with GHC

GHC's `-Werror=deprecated-flags` makes its warning about the deprecated name
an error, `GHC-53692`. With the pragma gone, GHC reports the `rec` statement
as the fork does. `-XNoRecursiveDo` serves against an `-X` option of a build
tool; a module's own pragma overrides it.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: N/A.
- Editions: none.
- Stability: Deprecated.
- Notes: A deprecated alias of RecursiveDo.
