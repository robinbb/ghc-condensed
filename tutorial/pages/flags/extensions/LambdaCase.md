---
title: "LambdaCase"
flag: "LambdaCase"
kind: extension
summary: >-
  Deleted extension, hard-coded on: `\case` and `\cases` are always
  expressions with alternatives.
codes:
  - GHC-88464
  - GHC-46537
staging:
  - "-XLambdaCase"
---

## What changed

LambdaCase adds the expressions `\case` and `\cases`. GHC2024 includes it.
In ghc-condensed the extension is deleted and its behaviour is always on. A
program that did not have the extension changes only if it has a lambda
whose first variable is called `cases`.

## What to do

- Give a lambda's variable called `cases` another name, as the appendix
  [Pragmas and options](../../pragmas-and-options.md) shows in its section
  "A name that turns syntax on".
- Delete the extension wherever it is named, in either form (`LambdaCase` or
  `NoLambdaCase`): in `LANGUAGE` pragmas, where ghc-condensed rejects it as
  an unsupported extension (`GHC-46537`), and in `-X` options, including a
  Cabal file's `default-extensions`, where it is an unrecognised flag.

::: {include=variable-named-cases}
:::

## Staging with GHC

GHC's `-XLambdaCase` turns the extension on for a module that does not have
it. Delete the extension's `LANGUAGE` pragmas before the move to
ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: On.
- Editions: GHC2024.
- Stability: Stable.
- Notes: `\case` and `\cases` expressions are always accepted; `cases` is a
  keyword only after a backslash. Stable and in GHC2024; 113 of the 542
  corpus packages enabled it.
