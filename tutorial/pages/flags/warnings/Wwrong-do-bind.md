---
title: "-Wwrong-do-bind"
flag: "-Wwrong-do-bind"
kind: warning
summary: >-
  Deleted warning flag. A `do` statement that discards an action of the
  block's own monad is an error, GHC-08838, whatever the flags.
codes:
  - GHC-08838
  - GHC-81995
  - GHC-93741
staging:
  - "-Werror=wrong-do-bind"
---

## What changed

In GHC, `-Wwrong-do-bind`, on by default, warns about a statement whose
result is itself an action of the monad of the `do` block, which is built
and never run. In ghc-condensed the flag is deleted and such a statement is
an error, `GHC-08838`, under `-w` too. In a monad that is a newtype, `IO`
among them, the error is the general one for a discarded result,
`GHC-81995`.

## What to do

- Delete the statement, or run the action that it builds, as the [`do`
  notation](../../transformations/do-notation.md) chapter shows in its
  section "A discarded action".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=discarded-action}
:::

## Staging with GHC

GHC's `-Werror=wrong-do-bind` makes its warning an error with the fork's
code, `GHC-08838`. Beside `-Werror=unused-do-bind`, GHC reports the
statement under that flag instead, as `GHC-81995`. A module's own
`OPTIONS_GHC` pragma that turns the warning off overrides the option, so
delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-13.
- Now: Error, no flag.
- Codes: `DsWrongDoBind`: GHC-08838 (a `do` statement discarding an action
  of the block's own monad, `do { return (return 3); blah }`), an error with
  the warning's message, checked before GHC-81995 now that both are always
  on, so the nested shape keeps its own code.
- Groups: `-Wdefault`.
