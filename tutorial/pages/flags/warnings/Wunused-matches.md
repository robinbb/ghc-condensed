---
title: "-Wunused-matches"
flag: "-Wunused-matches"
kind: warning
summary: >-
  Deleted warning flag. A variable that a pattern binds and the right-hand
  side does not use is an error, GHC-40910, whatever the flags.
codes:
  - GHC-40910
  - GHC-93741
staging:
  - "-Werror=unused-matches"
---

## What changed

In GHC, `-Wunused-matches` (in `-W`) warns about a variable bound by a
pattern (a function's equation, a lambda, a `case` alternative, a bind
statement, an invisible type pattern `@a`) that the right-hand side does
not use. In ghc-condensed the flag is deleted and such a variable is an
error, `GHC-40910`, under `-w` too. A name that begins with an
underscore, the fields that a `{..}` binds and derived code are exempt.

## What to do

- Replace the variable with a wildcard, or a name that begins with an
  underscore, and drop an unused as-pattern's name, as the
  [Names and bindings](../../transformations/bindings.md) chapter shows in
  its section "Unused pattern variables". Realign a layout block whose first
  line the rewrite shortens.
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=unused-argument}
:::

## Staging with GHC

GHC's `-Werror=unused-matches` makes its warning an error with the fork's
code, `GHC-40910`; the [Names and
bindings](../../transformations/bindings.md) chapter's section "Unused
pattern variables" shows GHC's verdicts under it. A module's own
`OPTIONS_GHC` pragma that turns the warning off overrides the option, so
delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-11.
- Now: Error, no flag.
- Codes: GHC-40910, `TcRnUnusedName` with the `UnusedNameMatch` provenance
  (the code stays live for the top-level, imported and type-pattern ones): a
  variable bound by a term-level pattern, an invisible type pattern `@a`
  included, that the right-hand side does not use. A name beginning with an
  underscore is never reported; a bind at the GHCi prompt, a pattern quote,
  the fields a `{..}` binds and derived code are exempt.
- Groups: `-W`.
