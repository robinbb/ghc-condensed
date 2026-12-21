---
title: "-Wunused-record-wildcards"
flag: "-Wunused-record-wildcards"
kind: warning
summary: >-
  Deleted warning flag. A record wildcard `..` none of whose variables the
  right-hand side uses is an error, GHC-83475, whatever the flags.
codes:
  - GHC-83475
  - GHC-93741
staging:
  - "-Werror=unused-record-wildcards"
---

## What changed

In GHC, `-Wunused-record-wildcards` (in `-Wall`) warns about a `..` in a
record pattern none of whose bound variables the right-hand side uses. In
ghc-condensed the flag is deleted and such a wildcard is an error,
`GHC-83475`, under `-w` too.

## What to do

- Omit the `..`, as the
  [Names and bindings](../../transformations/bindings.md) chapter shows in
  its section "Record wildcards". A field that only that wildcard used
  becomes an unused top-level definition.
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=unused-record-wildcard}
:::

## Staging with GHC

GHC's `-Werror=unused-record-wildcards` makes its warning an error with the
fork's code, `GHC-83475`; the [Names and
bindings](../../transformations/bindings.md) chapter's section "Record
wildcards" shows GHC's verdicts under it. A module's own `OPTIONS_GHC`
pragma that turns the warning off overrides the option, so delete such
pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-13.
- Now: Error, no flag.
- Codes: `TcRnUnusedRecordWildcard`: GHC-83475 (a `..` in a record pattern
  none of whose bound variables the right-hand side uses), an error with the
  warning's message.
- Groups: `-Wall`.
