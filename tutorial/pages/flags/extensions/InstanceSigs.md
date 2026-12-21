---
title: "InstanceSigs"
flag: "InstanceSigs"
kind: extension
summary: >-
  Deleted extension, hard-coded on: a method of an instance may carry a type
  signature.
codes:
  - GHC-46537
staging:
  - "-XInstanceSigs"
---

## What changed

InstanceSigs allows a signature beside a method's definition in an instance.
GHC2021 and GHC2024 include it. In ghc-condensed the extension is deleted
and its behaviour is always on. A program needs no rewrite for it.

## What to do

- Delete the extension wherever it is named, in either form (`InstanceSigs`
  or `NoInstanceSigs`): in `LANGUAGE` pragmas, where ghc-condensed rejects
  it as an unsupported extension (`GHC-46537`), and in `-X` options,
  including a Cabal file's `default-extensions`, where it is an unrecognised
  flag.

## Staging with GHC

GHC's `-XInstanceSigs` turns the extension on for a module that does not
have it. Delete the extension's `LANGUAGE` pragmas before the move to
ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Type Signatures.
- Hard-coded: On.
- Editions: GHC2021, GHC2024.
- Stability: Stable.
- Notes: An instance method may carry a type signature. It rejects nothing
  and documents the code; GHC2021 enables it.
