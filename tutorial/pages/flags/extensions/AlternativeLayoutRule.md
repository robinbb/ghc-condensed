---
title: "AlternativeLayoutRule"
flag: "AlternativeLayoutRule"
kind: extension
status: stub
summary: >-
  Deleted language extension.
staging: []
---

## Staging with GHC

There is nothing to stage: the fork rejects only the name, so delete it
from pragmas, options and Cabal files before the move to ghc-condensed.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: N/A.
- Editions: none.
- Stability: Deprecated.
- Notes: The alternative layout algorithm was deleted; GHC has one layout
  rule. An unfinished, undocumented experiment that no code used.
