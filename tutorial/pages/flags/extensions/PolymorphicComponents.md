---
title: "PolymorphicComponents"
flag: "PolymorphicComponents"
kind: extension
status: stub
summary: >-
  Deleted language extension.
staging:
  - "-XRankNTypes"
---

## Staging with GHC

The name was a deprecated alias of `RankNTypes`, whose own
[page](RankNTypes.md) says how the fork treats it. GHC's `-XRankNTypes`
gives GHC the fork's behaviour; delete the alias from pragmas and options
before the move to ghc-condensed, which rejects it.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: N/A.
- Editions: none.
- Stability: Deprecated.
- Notes: A deprecated alias of RankNTypes.
