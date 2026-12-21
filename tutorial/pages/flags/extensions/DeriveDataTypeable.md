---
title: "DeriveDataTypeable"
flag: "DeriveDataTypeable"
kind: extension
summary: >-
  Deleted extension, hard-coded on: an instance of `Data` may be derived.
codes:
  - GHC-90584
  - GHC-46537
staging:
  - "-XDeriveDataTypeable"
---

## What changed

DeriveDataTypeable allows `Data` in a deriving clause. GHC2021 and GHC2024
include it. In ghc-condensed the extension is deleted and its behaviour is
always on. A derived `Typeable`, which the extension also allowed, is an
error of its own.

## What to do

- Delete `Typeable` from the deriving clauses, as the [Classes and
  instances](../../transformations/classes.md) chapter shows in its section
  "Derived `Typeable`".
- Delete the extension wherever it is named, in either form
  (`DeriveDataTypeable` or `NoDeriveDataTypeable`): in `LANGUAGE` pragmas,
  where ghc-condensed rejects it as an unsupported extension (`GHC-46537`),
  and in `-X` options, including a Cabal file's `default-extensions`, where
  it is an unrecognised flag.

## Staging with GHC

GHC's `-XDeriveDataTypeable` turns the extension on for a module that does
not have it. Delete the extension's `LANGUAGE` pragmas before the move to
ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Deriving Mechanism.
- Hard-coded: On.
- Editions: GHC2021, GHC2024.
- Stability: Stable.
- Notes: An instance of `Data` may always be derived. Harmless and common;
  GHC2021 enables it.
