---
title: "ParallelArrays"
flag: "ParallelArrays"
kind: extension
status: stub
summary: >-
  Deleted language extension.
staging:
  - "-XParallelListComp"
---

## Staging with GHC

The name was a deprecated alias of `ParallelListComp`, whose own
[page](ParallelListComp.md) says how the fork treats it. GHC's
`-XParallelListComp` gives GHC the fork's behaviour; delete the alias from
pragmas and options before the move to ghc-condensed, which rejects it.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: N/A.
- Editions: none.
- Stability: Deprecated.
- Notes: The `[:` `:]` syntax left GHC with Data Parallel Haskell; the flag
  had become a spelling of ParallelListComp.
