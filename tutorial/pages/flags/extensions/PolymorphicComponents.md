---
title: "PolymorphicComponents"
flag: "PolymorphicComponents"
kind: extension
summary: >-
  Deleted extension, an old name of RankNTypes, which is always on.
codes:
  - GHC-46537
staging:
  - "-XRankNTypes"
  - "-Werror=deprecated-flags"
---

## What changed

`PolymorphicComponents` is a deprecated name of [RankNTypes](RankNTypes.md),
which ghc-condensed has always on.

## What to do

- Delete the extension wherever it is named, in either form
  (`PolymorphicComponents` or `NoPolymorphicComponents`): in `LANGUAGE`
  pragmas, where ghc-condensed rejects it as an unsupported extension
  (`GHC-46537`), and in `-X` options, including a Cabal file's
  `default-extensions`, where it is an unrecognised flag.

## Staging with GHC

GHC's `-Werror=deprecated-flags` makes its warning about the deprecated name
an error, `GHC-53692`, as the appendix [Pragmas and
options](../../pragmas-and-options.md) shows in its section "Old names".

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: N/A.
- Editions: none.
- Stability: Deprecated.
- Notes: A deprecated alias of RankNTypes.
