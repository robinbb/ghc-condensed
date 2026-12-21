---
title: "-Woperator-whitespace-ext-conflict"
flag: "-Woperator-whitespace-ext-conflict"
kind: warning
summary: >-
  Deleted warning flag. An operator with a space on one side that an
  extension would read as its own syntax is an error, GHC-47082, whatever
  the flags.
codes:
  - GHC-47082
  - GHC-93741
staging:
  - "-Werror=operator-whitespace-ext-conflict"
---

## What changed

In GHC, `-Woperator-whitespace-ext-conflict`, on by default, warns about a
prefix `$`, `$$` or `%` that TemplateHaskell, LinearTypes or Modifiers would
read otherwise. In ghc-condensed the flag is deleted and such an operator is
an error, `GHC-47082`, under `-w` too.

The fork also reports a `.` without a space on its right, `f.g` and `(.f)`,
in a module without OverloadedRecordDot, which GHC never does.

## What to do

- Put a space on both sides of the operator, as the [Syntax and
  literals](../../transformations/syntax.md) chapter shows in its section
  "Operators with a space on one side".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=tight-composition}
:::

## Staging with GHC

GHC's `-Werror=operator-whitespace-ext-conflict` makes its warning an error
with the fork's code, `GHC-47082`. No option of GHC reports a `.` without
spaces. A module's own `OPTIONS_GHC` pragma that turns the warning off
overrides the option, so delete such pragmas first ([The porting
loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-01.
- Now: Error, no flag.
- Codes: GHC-47082, `PsErrOperatorWhitespaceExtConflict` (the warning's
  constructor, renamed): a prefix `$` or `$$` without TemplateHaskell, a
  prefix `%` without LinearTypes or Modifiers and, new with the removal, a
  prefix `.` (`(.f)`) or tight infix `.` (`f.g`) without
  OverloadedRecordDot. The lexer still returns the operator token, so every
  site of a module is reported at once.
- Groups: `-Wdefault`.
