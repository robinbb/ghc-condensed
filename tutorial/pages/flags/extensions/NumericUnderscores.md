---
title: "NumericUnderscores"
flag: "NumericUnderscores"
kind: extension
summary: >-
  Deleted extension, hard-coded on: underscores may separate the digits of a
  literal.
codes:
  - GHC-46537
staging:
  - "-XNumericUnderscores"
---

## What changed

NumericUnderscores allows a literal such as `1_000_000`. GHC2021 and GHC2024
include it. In ghc-condensed the extension is deleted and its behaviour is
always on. A program needs no rewrite for it.

## What to do

- Delete the extension wherever it is named, in either form
  (`NumericUnderscores` or `NoNumericUnderscores`): in `LANGUAGE` pragmas,
  where ghc-condensed rejects it as an unsupported extension (`GHC-46537`),
  and in `-X` options, including a Cabal file's `default-extensions`, where
  it is an unrecognised flag.

## Staging with GHC

GHC's `-XNumericUnderscores` turns the extension on for a module that does
not have it. Delete the extension's `LANGUAGE` pragmas before the move to
ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Literals.
- Hard-coded: On.
- Editions: GHC2021, GHC2024.
- Stability: Stable.
- Notes: Underscores may always separate the digits of a numeric literal, as
  `1_000_000`. GHC2021 enables it, and GHC already lexed `1_000` as one
  token and then rejected it, so no program changes meaning.
