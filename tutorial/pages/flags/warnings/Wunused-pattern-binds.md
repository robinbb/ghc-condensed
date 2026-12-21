---
title: "-Wunused-pattern-binds"
flag: "-Wunused-pattern-binds"
kind: warning
summary: >-
  Deleted warning flag. A pattern binding that binds no variable, such as
  `() = e`, is an error, GHC-61367, whatever the flags.
codes:
  - GHC-61367
  - GHC-93741
staging:
  - "-Werror=unused-pattern-binds"
---

## What changed

In GHC, `-Wunused-pattern-binds` (in `-W`) warns about a pattern binding
that binds no variable, which, being lazy, does nothing. In ghc-condensed
the flag is deleted and such a binding is an error, `GHC-61367`, under
`-w` too. A lone `_`, a banged binding and a splice are exempt.

## What to do

- Delete the binding, or, where it was meant to run as an assertion, make it
  strict with a bang, as the
  [Names and bindings](../../transformations/bindings.md) chapter shows in
  its section "Pattern bindings that bind no variable".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=no-variable-binding}
:::

## Staging with GHC

GHC's `-Werror=unused-pattern-binds` makes its warning an error with the
fork's code, `GHC-61367`; the [Names and
bindings](../../transformations/bindings.md) chapter's section "Pattern
bindings that bind no variable" shows GHC's verdicts under it. A module's
own `OPTIONS_GHC` pragma that turns the warning off overrides the option, so
delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-05.
- Now: Error, no flag.
- Codes: GHC-61367, `TcRnUnusedPatternBinds` (a pattern binding that binds
  no variable), an error with the warning's message. A lone `_`, a bang, a
  splice, and any pattern but `~p` under `Strict` are exempt.
- Groups: `-W` (`-Wextra`), `-Wunused-binds`.
