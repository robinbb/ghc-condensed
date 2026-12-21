---
title: "-Wtabs"
flag: "-Wtabs"
kind: warning
summary: >-
  Deleted warning flag. A tab character in code is an error, GHC-94817,
  whatever the flags.
codes:
  - GHC-94817
  - GHC-93741
staging:
  - "-Werror=tabs"
---

## What changed

In GHC, `-Wtabs` (on by default) warns about a tab character in code. In
ghc-condensed the flag is deleted and such a tab is an error, `GHC-94817`,
under `-w` too. The fork reports the first tab of a module and counts the
others. A tab inside a comment, a string or a character literal is
accepted.

## What to do

- Replace each tab in code with the spaces that reach the same column, as
  the [Source text](../../transformations/source-text.md) chapter explains
  in its section "Tabs", and leave the tabs inside literals alone.
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=tab-in-layout}
:::

## Staging with GHC

GHC's `-Werror=tabs` makes its warning an error with the fork's code,
`GHC-94817`; the [Source text](../../transformations/source-text.md)
chapter's section "Tabs" shows GHC's verdicts under it. A module's own
`OPTIONS_GHC` pragma that turns the warning off overrides the option, so
delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-14.
- Now: Error, no flag. A tab character the lexer meets as whitespace in code
  stops the module (one report per module, with the count); a tab inside a
  comment, a string or a character literal is accepted.
- Codes: `PsWarnTab`: GHC-94817, an error with the warning's message and its
  hint.
- Groups: `-Wdefault`.
