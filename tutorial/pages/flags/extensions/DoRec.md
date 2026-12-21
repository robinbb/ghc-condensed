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

The extension is in no edition, so GHC has it off too unless a pragma, a
Cabal file or an option names it: delete those, and GHC rejects what the
fork rejects. The option for the current name, `-XNoRecursiveDo`, serves
against an `-X` option of a build tool; a module's own pragma overrides it.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: N/A.
- Editions: none.
- Stability: Deprecated.
- Notes: A deprecated alias of RecursiveDo.
