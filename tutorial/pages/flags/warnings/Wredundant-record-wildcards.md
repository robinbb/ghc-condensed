---
title: "-Wredundant-record-wildcards"
flag: "-Wredundant-record-wildcards"
kind: warning
summary: >-
  Deleted warning flag. A record wildcard `..` that binds no variable is an
  error, GHC-15932, whatever the flags.
codes:
  - GHC-15932
  - GHC-93741
---

## What changed

In GHC, `-Wredundant-record-wildcards` (in `-Wall`) warns about a `..` in
a record pattern that binds no variable, because the pattern names every
field or the constructor has none. In ghc-condensed the flag is deleted
and such a wildcard is an error, `GHC-15932`, under `-w` too.

## What to do

- Omit the `..`, as the
  [Names and bindings](../../transformations/bindings.md) chapter shows in
  its section "Record wildcards".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=redundant-record-wildcard}
:::

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-13.
- Now: Error, no flag.
- Codes: `TcRnRedundantRecordWildcard`: GHC-15932 (a `..` in a record
  pattern that binds no variable: the pattern names every field, or the
  constructor has none), an error with the warning's message.
- Groups: `-Wall`.
