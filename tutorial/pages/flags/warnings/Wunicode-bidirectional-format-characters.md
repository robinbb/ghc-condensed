---
title: "-Wunicode-bidirectional-format-characters"
flag: "-Wunicode-bidirectional-format-characters"
kind: warning
summary: >-
  Deleted warning flag. A bidirectional formatting character in a source
  file is an error, GHC-03272, whatever the flags.
codes:
  - GHC-03272
  - GHC-93741
staging:
  - "-Werror=unicode-bidirectional-format-characters"
---

## What changed

In GHC, `-Wunicode-bidirectional-format-characters`, on by default, warns
about the characters U+202A to U+202E and U+2066 to U+2069, which change the
direction in which text is shown. In ghc-condensed the flag is deleted and
such a character is an error, `GHC-03272`, under `-w` too, in code, comments
and literals.

## What to do

- Delete the character, as the [Source
  text](../../transformations/source-text.md) chapter shows in its section
  "Bidirectional formatting characters".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=bidirectional-comment}
:::

## Staging with GHC

GHC's `-Werror=unicode-bidirectional-format-characters` makes its warning an
error with the fork's code, `GHC-03272`; the [Source
text](../../transformations/source-text.md) chapter's section "Bidirectional
formatting characters" shows GHC's verdicts under it. A module's own
`OPTIONS_GHC` pragma that turns the warning off overrides the option, so
delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-18.
- Now: Error, no flag. A Unicode explicit bidirectional formatting character
  (U+202A to U+202E, U+2066 to U+2069) anywhere in the text the parser
  reads, comments and literals included, stops the module before it is
  parsed.
- Codes: `PsWarnBidirectionalFormatChars`, renamed
  `PsErrBidirectionalFormatChars`: GHC-03272, an error.
- Groups: `-Wdefault`.
