---
title: "ImpredicativeTypes"
flag: "ImpredicativeTypes"
kind: extension
summary: >-
  Deleted extension, hard-coded on: a `forall` may stand under any type
  constructor, and in a type application.
codes:
  - GHC-46537
staging:
  - "-XImpredicativeTypes"
---

## What changed

ImpredicativeTypes lets a polymorphic type stand under a type constructor,
as in `Maybe (forall a. a -> a)`, or as a visible type argument. No edition
of GHC includes it. In ghc-condensed the extension is deleted and its
behaviour is always on.

It accepts more programs, so a program needs no rewrite for it, as the
[Types and signatures](../../transformations/types.md) chapter shows in its
section "Polymorphic types inside other types". The wording and the position
of some type errors differ from GHC's.

## What to do

- Delete the extension wherever it is named, in either form
  (`ImpredicativeTypes` or `NoImpredicativeTypes`): in `LANGUAGE` pragmas,
  where ghc-condensed rejects it as an unsupported extension (`GHC-46537`),
  and in `-X` options, including a Cabal file's `default-extensions`, where
  it is an unrecognised flag.

::: {include=impredicative}
:::

## Staging with GHC

GHC's `-XImpredicativeTypes` turns the extension on in every module. Delete
the extension's `LANGUAGE` pragmas before the move to ghc-condensed, which
rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: On.
- Editions: none.
- Stability: Experimental.
- Notes: Quick Look runs on every application, and a forall may sit under
  any type constructor or in a type application. Experimental in proposal
  669, but unchanged since 9.2 and conservative: it only accepts more.
