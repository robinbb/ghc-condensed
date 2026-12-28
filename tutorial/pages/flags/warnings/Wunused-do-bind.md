---
title: "-Wunused-do-bind"
flag: "-Wunused-do-bind"
kind: warning
summary: >-
  Deleted warning flag. A `do` statement that discards a result other than
  `()` is an error, GHC-81995, whatever the flags.
codes:
  - GHC-81995
  - GHC-93741
staging:
  - "-Werror=unused-do-bind"
---

## What changed

In GHC, `-Wunused-do-bind` (in `-Wall`) warns about a statement of a `do`
block, other than the last, whose result is neither bound nor of type `()`.
In ghc-condensed the flag is deleted and such a statement is an error,
`GHC-81995`, under `-w` too.

## What to do

- Say that the result is not wanted, with `void`, `_ <-` or the function
  that returns `()`, as the [`do`
  notation](../../transformations/do-notation.md) chapter shows in its
  section "Discarded results". In a monad that defines its own `(>>)`,
  `_ <-` can change what the program does, and `void` cannot.
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=discarded-result}
:::

## Staging with GHC

GHC's `-Werror=unused-do-bind` makes its warning an error with the fork's
code, `GHC-81995`; the [`do` notation](../../transformations/do-notation.md)
chapter's section "Discarded results" shows GHC's verdicts under it. A
module's own `OPTIONS_GHC` pragma that turns the warning off overrides the
option, so delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-13.
- Now: Error, no flag.
- Codes: `DsUnusedDoBind`: GHC-81995 (a `do` statement other than the last,
  or one at the GHCi prompt, whose result is neither bound nor of type
  `()`), an error with the warning's message; its hint reads "Discard it
  explicitly by saying ‘_ <- e’" now.
- Groups: `-Wall`.
