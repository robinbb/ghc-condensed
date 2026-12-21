---
title: "IncoherentInstances"
flag: "IncoherentInstances"
kind: extension
summary: >-
  Deleted extension, hard-coded off: an instance is incoherent only by its
  own pragma.
codes:
  - GHC-43085
  - GHC-46537
staging:
  - "-XNoIncoherentInstances"
---

## What changed

IncoherentInstances let GHC choose an instance of the module although a more
specific one might match later. In ghc-condensed the extension is deleted,
and an instance is incoherent only by its own `INCOHERENT` pragma, which GHC
accepts too.

## What to do

- Mark the instance, or give the function the constraint that it needs, as
  the [Classes and instances](../../transformations/classes.md) chapter
  shows in its section "Incoherent instances".
- Delete the extension wherever it is named, in either form
  (`IncoherentInstances` or `NoIncoherentInstances`): in `LANGUAGE` pragmas,
  where ghc-condensed rejects it as an unsupported extension (`GHC-46537`),
  and in `-X` options, including a Cabal file's `default-extensions`, where
  it is an unrecognised flag.

::: {include=incoherent-instances}
:::

## Staging with GHC

The extension is in no edition, so GHC has it off too unless a pragma, a
Cabal file or an option names it: delete those, and GHC rejects what the
fork rejects. `-XNoIncoherentInstances` serves against an `-X` option of a
build tool; a module's own pragma overrides it.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Classes & Instances.
- Hard-coded: Off.
- Editions: none.
- Stability: Uncategorized; the user's guide marked it Deprecated.
- Notes: An instance is incoherent only by its own INCOHERENT pragma. The
  per-instance pragmas of GHC 7.10 made the module-wide switch obsolete.
