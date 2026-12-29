---
title: "MonoLocalBinds"
flag: "MonoLocalBinds"
kind: extension
summary: >-
  Deleted extension, hard-coded on: a local binding without a signature that
  mentions a variable of the enclosing function has one type, not one for
  each use.
codes:
  - GHC-83865
  - GHC-25897
  - GHC-46956
  - GHC-46537
staging:
  - "-XMonoLocalBinds"
---

## What changed

Under MonoLocalBinds, a local binding without a signature is generalised
only if every variable that it mentions is closed. GHC2024 includes the
extension, and GADTs and TypeFamilies imply it in GHC; the older editions
leave it off. In ghc-condensed the extension is deleted and its behaviour is
always on.

## What to do

- Give a local binding a signature if it is used at two types, or once where
  a polymorphic function is wanted, as the [Types and
  signatures](../../transformations/types.md) chapter shows in its section
  "Local bindings used at two types". The code is `GHC-83865`, `GHC-25897`
  or `GHC-46956`, depending on the use.
- Delete the extension wherever it is named, in either form
  (`MonoLocalBinds` or `NoMonoLocalBinds`): in `LANGUAGE` pragmas, where
  ghc-condensed rejects it as an unsupported extension (`GHC-46537`), and in
  `-X` options, including a Cabal file's `default-extensions`, where it is
  an unrecognised flag.

::: {include=local-signature}
:::

## Staging with GHC

GHC's `-XMonoLocalBinds` turns the extension on for a module of an older
edition, and GHC then reports what the fork reports. A `NoMonoLocalBinds`
pragma in a module overrides the option, so delete such pragmas first.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: On.
- Editions: GHC2024.
- Stability: Uncategorized; the user's guide lists it as included in
  GHC2024.
- Notes: A local binding without a signature is generalised only when every
  free variable it mentions is closed; top-level bindings always are.
  GHC2024's choice, and what GADTs, TypeFamilies and LinearTypes implied.
