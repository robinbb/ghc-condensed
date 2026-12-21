---
title: "-Wincomplete-record-selectors"
flag: "-Wincomplete-record-selectors"
kind: warning
summary: >-
  Deleted warning flag. A record selector applied where it may fail is an
  error, GHC-17335, whatever the flags.
codes:
  - GHC-17335
  - GHC-86894
  - GHC-93741
staging:
  - "-Werror=incomplete-record-selectors"
---

## What changed

In GHC, `-Wincomplete-record-selectors` (in `-Wall`) warns about the
selector of a field that not every constructor of its type has, where the
pattern-match checker cannot rule the other constructors out. In
ghc-condensed the flag is deleted and such a use is an error, `GHC-17335`,
under `-w` too; one that goes through a `HasField` constraint is
`GHC-86894`.

## What to do

- Match on the constructor, or write the selector out as a function that
  covers every constructor, as the
  [Records](../../transformations/records.md) chapter shows in its section
  "Selectors that may fail".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=partial-selector}
:::

## Staging with GHC

GHC's `-Werror=incomplete-record-selectors` makes its warning an error with
the fork's code, `GHC-17335`; the
[Records](../../transformations/records.md) chapter's section "Selectors
that may fail" shows GHC's verdicts under it. A module's own `OPTIONS_GHC`
pragma that turns the warning off overrides the option, so delete such
pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-09.
- Now: Error, no flag.
- Codes: GHC-17335, `DsIncompleteRecordSelector` (a selector of a field that
  not every constructor has, applied where the pattern-match checker cannot
  rule the other constructors out, unsaturated, or reached through record
  dot) and GHC-86894, `TcRnHasFieldResolvedIncomplete` (a `HasField`
  constraint solved for such a field), errors with the warnings' messages; a
  use after a match, or at a GADT result type, that rules the other
  constructors out stays accepted.
- Groups: `-Wall`.
