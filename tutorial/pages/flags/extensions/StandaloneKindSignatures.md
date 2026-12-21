---
title: "StandaloneKindSignatures"
flag: "StandaloneKindSignatures"
kind: extension
summary: >-
  Deleted extension, hard-coded on: a standalone kind signature,
  `type T :: Type -> Type`, may always be given.
codes:
  - GHC-46537
staging:
  - "-XStandaloneKindSignatures"
---

## What changed

StandaloneKindSignatures allows a signature for the kind of a type
constructor, `type T :: Type -> Type`, before its declaration. GHC2021 and
GHC2024 include it. In ghc-condensed the extension is deleted and its
behaviour is always on. Without [CUSKs](CUSKs.md) such a signature is the
only way to fix the kind of a type constructor that uses itself at another
kind.

## What to do

- Delete the extension wherever it is named, in either form
  (`StandaloneKindSignatures` or `NoStandaloneKindSignatures`): in
  `LANGUAGE` pragmas, where ghc-condensed rejects it as an unsupported
  extension (`GHC-46537`), and in `-X` options, including a Cabal file's
  `default-extensions`, where it is an unrecognised flag.

::: {include=complete-kind}
:::

## Staging with GHC

GHC's `-XStandaloneKindSignatures` turns the extension on for a package of
an older edition. Delete the extension's `LANGUAGE` pragmas before the move
to ghc-condensed, which rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Type Signatures.
- Hard-coded: On.
- Editions: GHC2021, GHC2024; also implied by UnliftedDatatypes.
- Stability: Stable.
- Notes: A standalone kind signature may always be given. As ordinary as a
  type signature; GHC2021 enables it, and without CUSKs it is the only way
  to fix a type constructor's kind.
