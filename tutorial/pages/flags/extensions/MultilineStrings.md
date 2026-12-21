---
title: "MultilineStrings"
flag: "MultilineStrings"
kind: extension
summary: >-
  Deleted extension, hard-coded on: `"""` always starts a string that may
  span lines.
codes:
  - GHC-46537
staging:
  - "-XMultilineStrings"
---

## What changed

Under MultilineStrings, a string between `"""` delimiters may span lines,
and the indentation that its lines share is stripped. In ghc-condensed the
extension is deleted and the form is always available. No program that GHC
accepts without the extension changes its meaning.

## What to do

- Keep the strings as they are, as the [Syntax and
  literals](../../transformations/syntax.md) chapter shows in its section
  "String literals over several lines".
- Delete the extension wherever it is named, in either form
  (`MultilineStrings` or `NoMultilineStrings`): in `LANGUAGE` pragmas, where
  ghc-condensed rejects it as an unsupported extension (`GHC-46537`), and in
  `-X` options, including a Cabal file's `default-extensions`, where it is
  an unrecognised flag.

::: {include=multiline-string}
:::

## Staging with GHC

GHC's `-XMultilineStrings` turns the extension on everywhere, as the fork
does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Literals.
- Hard-coded: On.
- Editions: none.
- Stability: Uncategorized; newer than proposal 669, and the user's guide
  gives no status.
- Notes: A string literal may always span lines between `"""` delimiters,
  with the common indentation stripped. Before, `"""` lexed as `""` applied
  to another string, never meaningful code, so no program changes meaning.
