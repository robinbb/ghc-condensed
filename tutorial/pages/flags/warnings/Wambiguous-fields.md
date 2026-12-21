---
title: "-Wambiguous-fields"
flag: "-Wambiguous-fields"
kind: warning
summary: >-
  Deleted warning flag. A record update whose fields belong to more than one
  type is an error, GHC-02256, whatever the flags.
codes:
  - GHC-02256
  - GHC-93741
staging:
  - "-Werror=ambiguous-fields"
---

## What changed

In GHC, `-Wambiguous-fields`, on by default, warns about a record update
whose fields more than one type in scope has, which GHC resolves by the type
that the update is checked against or by a signature on the record. In
ghc-condensed the flag is deleted and such an update is an error,
`GHC-02256`, under `-w` too.

## What to do

- Name the constructor, or set a field that only one of the types has, as
  the [Records](../../transformations/records.md) chapter shows in its
  section "Updates that only a type disambiguates".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=ambiguous-update}
:::

## Staging with GHC

GHC's `-Werror=ambiguous-fields` makes its warning an error with the fork's
code, `GHC-02256`. A module's own `OPTIONS_GHC` pragma that turns the
warning off overrides the option, so delete such pragmas first ([The porting
loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-17.
- Now: Error, no flag. A record update whose fields more than one type in
  scope has, which GHC resolved by the type the update is checked against or
  by a signature on the record expression (deprecated by proposal 366),
  stops the module.
- Codes: `TcRnAmbiguousRecordUpdate`: GHC-02256, an error whose message
  names the three fixes in place of GHC's deprecation notice.
- Groups: `-Wdefault`.
