---
title: "OverlappingInstances"
flag: "OverlappingInstances"
kind: extension
summary: >-
  Deleted extension, hard-coded off: an instance overlaps another only by
  its own pragma.
codes:
  - GHC-43085
  - GHC-46537
staging:
  - "-Werror=deprecated-flags"
---

## What changed

OverlappingInstances, which GHC deprecates, let every instance of a module
overlap others. In ghc-condensed the extension is deleted, and an instance
overlaps only by its own `OVERLAPPING`, `OVERLAPPABLE` or `OVERLAPS` pragma,
which GHC accepts too.

## What to do

- Mark the instances, as the [Classes and
  instances](../../transformations/classes.md) chapter shows in its section
  "Overlapping instances".
- Delete the extension wherever it is named, in either form
  (`OverlappingInstances` or `NoOverlappingInstances`): in `LANGUAGE`
  pragmas, where ghc-condensed rejects it as an unsupported extension
  (`GHC-46537`), and in `-X` options, including a Cabal file's
  `default-extensions`, where it is an unrecognised flag.

::: {include=overlapping-instances}
:::

## Staging with GHC

GHC's `-Werror=deprecated-flags` makes its warning about the deprecated name
an error, `GHC-53692`. With the pragma gone, GHC gives the fork's error,
`GHC-43085`. GHC deprecates `-XNoOverlappingInstances` too, so delete an
`-X` option where it is written.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Classes & Instances.
- Hard-coded: Off.
- Editions: none.
- Stability: Deprecated.
- Notes: An instance overlaps only by its own OVERLAPPING, OVERLAPPABLE or
  OVERLAPS pragma; see IncoherentInstances.
