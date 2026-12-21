---
title: "NullaryTypeClasses"
flag: "NullaryTypeClasses"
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

- Category: Classes & Instances.
- Hard-coded: N/A.
- Editions: none.
- Stability: Deprecated.
- Notes: A no-op since GHC 7.10, when MultiParamTypeClasses came to cover
  nullary classes.
