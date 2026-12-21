---
title: "QualifiedStrings"
flag: "QualifiedStrings"
kind: extension
summary: >-
  Deleted extension, hard-coded off: `M."text"` is not a literal.
codes:
  - GHC-47082
  - GHC-46537
staging:
  - "-XNoQualifiedStrings"
---

## What changed

Under QualifiedStrings, `M."text"` calls the `fromString` of the module `M`.
In ghc-condensed the extension is deleted, and the text is a constructor
`M`, an operator `.` and a string.

## What to do

- Call the module's `fromString`, as the [Syntax and
  literals](../../transformations/syntax.md) chapter shows in its section
  "Qualified string literals".
- Delete the extension wherever it is named, in either form
  (`QualifiedStrings` or `NoQualifiedStrings`): in `LANGUAGE` pragmas, where
  ghc-condensed rejects it as an unsupported extension (`GHC-46537`), and in
  `-X` options, including a Cabal file's `default-extensions`, where it is
  an unrecognised flag.

::: {include=qualified-string}
:::

## Staging with GHC

The extension is in no edition, so GHC has it off too unless a pragma, a
Cabal file or an option names it: delete those, and GHC rejects what the
fork rejects. `-XNoQualifiedStrings` serves against an `-X` option of a
build tool; a module's own pragma overrides it.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Literals.
- Hard-coded: Off.
- Editions: none.
- Stability: Uncategorized; newer than proposal 669, and the user's guide
  gives no status.
- Notes: `M."text"` is no longer a literal; it parses as the constructor `M`
  composed with `"text"` by `.`, as before GHC 10. The sugar for
  `M.fromString "text"` cost a literal form through the whole front end.
