---
title: "DoRec"
flag: "DoRec"
kind: extension
status: stub
summary: >-
  Deleted language extension.
staging:
  - "-XNoRecursiveDo"
---

## Staging with GHC

The name was a deprecated alias of `RecursiveDo`, whose own
[page](RecursiveDo.md) says how the fork treats it. GHC's `-XNoRecursiveDo`
gives GHC the fork's behaviour; delete the alias from pragmas and options
before the move to ghc-condensed, which rejects it.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: N/A.
- Editions: none.
- Stability: Deprecated.
- Notes: A deprecated alias of RecursiveDo.
