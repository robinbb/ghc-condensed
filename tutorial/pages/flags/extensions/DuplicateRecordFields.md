---
title: "DuplicateRecordFields"
flag: "DuplicateRecordFields"
kind: extension
summary: >-
  Deleted extension, hard-coded on: the types of one module may share field
  names.
codes:
  - GHC-02256
  - GHC-46537
staging:
  - "-XDuplicateRecordFields"
---

## What changed

DuplicateRecordFields lets the types of one module share field names, and
lets the module export them together. No edition of GHC includes it. In
ghc-condensed the extension is deleted and its behaviour is always on.

A field name that two types share can still be used in constructions and
patterns, where the constructor says which type is meant. An update of
shared fields alone is an error, `GHC-02256`, and a bare selector of a
shared name is ambiguous.

## What to do

- Rewrite an update that relied on a type to say which record it means, as
  the [Records](../../transformations/records.md) chapter shows in its
  section "Updates that only a type disambiguates".
- Delete the extension wherever it is named, in either form
  (`DuplicateRecordFields` or `NoDuplicateRecordFields`): in `LANGUAGE`
  pragmas, where ghc-condensed rejects it as an unsupported extension
  (`GHC-46537`), and in `-X` options, including a Cabal file's
  `default-extensions`, where it is an unrecognised flag.

::: {include=ambiguous-update}
:::

## Staging with GHC

GHC's `-XDuplicateRecordFields` turns the extension on in every module, and
`-Werror=ambiguous-fields` rejects the updates that the fork rejects. Delete
the extension's pragmas before the move to ghc-condensed, which rejects
them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: On.
- Editions: none.
- Stability: Uncategorized; the user's guide gives no stability status.
- Notes: Datatypes in one module may share field names and a module may
  export the shared fields together; a bare selector of a shared name is
  ambiguous. Record-heavy code already relies on it.
