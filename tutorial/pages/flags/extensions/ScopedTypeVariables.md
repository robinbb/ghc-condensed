---
title: "ScopedTypeVariables"
flag: "ScopedTypeVariables"
kind: extension
summary: >-
  Deleted extension, hard-coded on: the type variables of a class or
  instance head, and those of an explicit outer `forall`, are in scope in
  the body.
codes:
  - GHC-25897
  - GHC-63397
  - GHC-46537
staging:
  - "-XScopedTypeVariables"
---

## What changed

Under ScopedTypeVariables, a type variable that a class or instance head
binds is in scope in the methods, one that a signature binds with an
explicit outer `forall` is in scope in the definition, and a pattern may
carry a signature that binds type variables. GHC2021 and GHC2024 include the
extension; Haskell2010 and Haskell98 do not. In ghc-condensed the extension
is deleted and its behaviour is always on.

A module of an older edition can change its meaning: a local signature that
reuses the name of such a variable now means that type, not any type.

## What to do

- Give the variable of the local signature another name, as the [Types and
  signatures](../../transformations/types.md) chapter shows in its section
  "Type variables that are now in scope".
- Delete the extension wherever it is named, in either form
  (`ScopedTypeVariables` or `NoScopedTypeVariables`): in `LANGUAGE` pragmas,
  where ghc-condensed rejects it as an unsupported extension (`GHC-46537`),
  and in `-X` options, including a Cabal file's `default-extensions`, where
  it is an unrecognised flag.

::: {include=scoped-variable}
:::

## Staging with GHC

GHC's `-XScopedTypeVariables` turns the extension on for a module of an
older edition, and GHC then gives the fork's error, `GHC-25897`. Delete the
extension's `LANGUAGE` pragmas before the move to ghc-condensed, which
rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Type Signatures.
- Hard-coded: On.
- Editions: GHC2021, GHC2024.
- Stability: Uncategorized; the user's guide lists it as included in GHC2021
  and GHC2024.
- Notes: Type variables are always lexically scoped: an outer `forall`, a
  class or instance head and a pattern signature bind them over the body.
  GHC2021 enables it, and the unscoped reading was a trap.
