---
title: "-Wunused-local-binds"
flag: "-Wunused-local-binds"
kind: warning
summary: >-
  Deleted warning flag. A `let` or `where` binding that nothing uses is an
  error, GHC-40910, whatever the flags.
codes:
  - GHC-40910
  - GHC-93741
staging:
  - "-Werror=unused-local-binds"
---

## What changed

In GHC, `-Wunused-local-binds` (in `-W`) warns about a `let` or `where`
binding, or a variable of a local pattern binding, that nothing uses. In
ghc-condensed the flag is deleted and such a binding is an error,
`GHC-40910`, under `-w` too. A binding that only an unused binding uses is
unused too, and a name that begins with an underscore is never reported.
Such a name keeps nothing alive, though: a binding that only an unused
underscore binding uses is unused too, strict (`!_x = e`) or lazy, where
GHC counted it as used (since 2026-12-23).

## What to do

- Delete the binding, with those that only it used, as the
  [Names and bindings](../../transformations/bindings.md) chapter shows in
  its section "Unused local bindings". An effect wanted from a strict
  `!_x = e` is written in the body, with `seq`.
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=unused-local}
:::

## Staging with GHC

GHC's `-Werror=unused-local-binds` makes its warning an error with the
fork's code, `GHC-40910`; the [Names and
bindings](../../transformations/bindings.md) chapter's section "Unused local
bindings" shows GHC's verdicts under it. GHC does not report a binding
that only an underscore binding uses, so no option stages that case. A
module's own `OPTIONS_GHC` pragma that turns the warning off overrides
the option, so delete such pragmas first ([The porting
loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-04.
- Now: Error, no flag.
- Codes: GHC-40910, `TcRnUnusedName` with the `UnusedNameLocalBind`
  provenance (the code stays live for the others): a let- or where-bound
  function or variable, or a variable of a local pattern binding, that
  nothing uses. A name beginning with an underscore is never reported; the
  GHCi prompt counts a statement's binders as used (`tcUserStmt`).
- Groups: `-W`, `-Wunused-binds` (which now means the top-level and pattern
  flags).
