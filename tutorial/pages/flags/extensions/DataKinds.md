---
title: "DataKinds"
flag: "DataKinds"
kind: extension
summary: >-
  Deleted extension, hard-coded on: every data type is also a kind.
codes:
  - GHC-46537
  - GHC-83865
  - GHC-56753
staging:
  - "-XDataKinds"
---

## What changed

DataKinds promotes data types to kinds, and their constructors to types.
GHC2024 includes it. In ghc-condensed the extension is deleted and its
behaviour is always on. A program needs no rewrite for it, but a port
meets one of its effects: where a data constructor named like a type is in
scope, the type's name means the constructor when the type is not
imported, so a Prelude import that leaves out `String` beside a
constructor `String` gives a kind error, `GHC-83865`, or `GHC-56753`,
where a name out of scope was expected ([Imports and
exports](../../transformations/imports.md#what-the-list-holds)).

## What to do

- Delete the extension wherever it is named, in either form (`DataKinds` or
  `NoDataKinds`): in `LANGUAGE` pragmas, where ghc-condensed rejects it as
  an unsupported extension (`GHC-46537`), and in `-X` options, including a
  Cabal file's `default-extensions`, where it is an unrecognised flag.

## Staging with GHC

GHC's `-XDataKinds` turns the extension on for a module that does not have
it. Delete the extension's `LANGUAGE` pragmas before the move to
ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: On.
- Editions: GHC2024.
- Stability: Stable.
- Notes: Every data type is promoted to a kind. Promotion is pervasive and
  GHC2024 enables it; the flag only rejected programs.
