---
title: "HexFloatLiterals"
flag: "HexFloatLiterals"
kind: extension
summary: >-
  Deleted extension, hard-coded on: a floating-point literal may be written
  in hexadecimal.
codes:
  - GHC-46537
staging:
  - "-XHexFloatLiterals"
---

## What changed

HexFloatLiterals allows a literal such as `0x1.8p3`. GHC2021 and GHC2024
include it. In ghc-condensed the extension is deleted and its behaviour is
always on. The only program that changes is one that wrote `0x1.8` for the
composition of `0x1` and `8`.

## What to do

- Delete the extension wherever it is named, in either form
  (`HexFloatLiterals` or `NoHexFloatLiterals`): in `LANGUAGE` pragmas, where
  ghc-condensed rejects it as an unsupported extension (`GHC-46537`), and in
  `-X` options, including a Cabal file's `default-extensions`, where it is
  an unrecognised flag.

## Staging with GHC

GHC's `-XHexFloatLiterals` turns the extension on for a module that does not
have it. Delete the extension's `LANGUAGE` pragmas before the move to
ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Literals.
- Hard-coded: On.
- Editions: GHC2021, GHC2024.
- Stability: Stable.
- Notes: A floating-point literal may always be written in hexadecimal, as
  `0x1.8p3`. GHC2021 enables it; the only program it changes is one that
  meant `0x1.8` as the composition `0x1 . 8`.
