---
title: "ParallelArrays"
flag: "ParallelArrays"
kind: extension
summary: >-
  Deleted extension. It had become another name of ParallelListComp, which
  is always on.
codes:
  - GHC-46537
staging:
  - "-XParallelListComp"
  - "-Werror=deprecated-flags"
---

## What changed

`ParallelArrays` once allowed the syntax of parallel arrays, which GHC no
longer has. What remained is a deprecated name of
[ParallelListComp](ParallelListComp.md), which ghc-condensed has always on.

## What to do

- Delete the extension wherever it is named, in either form
  (`ParallelArrays` or `NoParallelArrays`): in `LANGUAGE` pragmas, where
  ghc-condensed rejects it as an unsupported extension (`GHC-46537`), and in
  `-X` options, including a Cabal file's `default-extensions`, where it is
  an unrecognised flag.

## Staging with GHC

GHC's `-Werror=deprecated-flags` makes its warning about the deprecated name
an error, `GHC-53692`, as the appendix [Pragmas and
options](../../pragmas-and-options.md) shows in its section "Old names".

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: N/A.
- Editions: none.
- Stability: Deprecated.
- Notes: The `[:` `:]` syntax left GHC with Data Parallel Haskell; the flag
  had become a spelling of ParallelListComp.
