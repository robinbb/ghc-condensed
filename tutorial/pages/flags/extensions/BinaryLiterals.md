---
title: "BinaryLiterals"
flag: "BinaryLiterals"
kind: extension
summary: >-
  Deleted extension, hard-coded on: an integer literal may be written in
  binary.
codes:
  - GHC-46537
staging:
  - "-XBinaryLiterals"
---

## What changed

BinaryLiterals allows an integer literal such as `0b1011`. GHC2021 and
GHC2024 include it. In ghc-condensed the extension is deleted and its
behaviour is always on. The only program that changes is one that wrote
`0b1` for the two tokens `0` and `b1`.

## What to do

- Delete the extension wherever it is named, in either form
  (`BinaryLiterals` or `NoBinaryLiterals`): in `LANGUAGE` pragmas, where
  ghc-condensed rejects it as an unsupported extension (`GHC-46537`), and in
  `-X` options, including a Cabal file's `default-extensions`, where it is
  an unrecognised flag.

## Staging with GHC

GHC's `-XBinaryLiterals` turns the extension on for a module that does not
have it. Delete the extension's `LANGUAGE` pragmas before the move to
ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Literals.
- Hard-coded: On.
- Editions: GHC2021, GHC2024.
- Stability: Stable.
- Notes: An integer literal may always be written in binary, as `0b1011`.
  GHC2021 enables it; the only program it changes is one that meant `0b1` as
  `0 b1`, which no one wrote on purpose.
