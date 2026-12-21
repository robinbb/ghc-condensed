---
title: "-Woverflowed-literals"
flag: "-Woverflowed-literals"
kind: warning
summary: >-
  Deleted warning flag. A literal that does not fit its type is an error,
  GHC-97441, whatever the flags.
codes:
  - GHC-97441
  - GHC-93741
staging:
  - "-Werror=overflowed-literals"
---

## What changed

In GHC, `-Woverflowed-literals`, on by default, warns about an integral
literal outside the range of its type, and GHC wraps the value around. In
ghc-condensed the flag is deleted and such a literal is an error,
`GHC-97441`, under `-w` too.

## What to do

- Write the value that the program used, or repair the program, as the
  [Syntax and literals](../../transformations/syntax.md) chapter shows in
  its section "Literals that do not fit their type".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=overflowed-literal}
:::

## Staging with GHC

GHC's `-Werror=overflowed-literals` makes its warning an error with the
fork's code, `GHC-97441`; the [Syntax and
literals](../../transformations/syntax.md) chapter's section "Literals that
do not fit their type" shows GHC's verdicts under it. A module's own
`OPTIONS_GHC` pragma that turns the warning off overrides the option, so
delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-14.
- Now: Error, no flag. An integral literal whose value does not fit the type
  it is used at, in an expression or a pattern, boxed, unboxed or extended,
  stops the module; a literal with a leading minus is checked as the negated
  value.
- Codes: `DsOverflowedLiterals`: GHC-97441, an error with the warning's
  message and hint.
- Groups: `-Wdefault`.
