---
title: "KindSignatures"
flag: "KindSignatures"
kind: extension
summary: >-
  Deleted extension, hard-coded on: a type variable or a type may carry a
  kind.
codes:
  - GHC-46537
staging:
  - "-XKindSignatures"
---

## What changed

KindSignatures allows a kind annotation, such as `(f :: Type -> Type)`.
GHC2021 and GHC2024 include it. In ghc-condensed the extension is deleted
and its behaviour is always on. A program needs no rewrite for it.

## What to do

- Delete the extension wherever it is named, in either form
  (`KindSignatures` or `NoKindSignatures`): in `LANGUAGE` pragmas, where
  ghc-condensed rejects it as an unsupported extension (`GHC-46537`), and in
  `-X` options, including a Cabal file's `default-extensions`, where it is
  an unrecognised flag.

## Staging with GHC

GHC's `-XKindSignatures` turns the extension on for a module that does not
have it. Delete the extension's `LANGUAGE` pragmas before the move to
ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Type Signatures.
- Hard-coded: On.
- Editions: GHC2021, GHC2024; also implied by PolyKinds and TypeInType.
- Stability: Stable.
- Notes: Kind signatures may always be given. As ordinary as type
  annotations; GHC2021 enables them.
