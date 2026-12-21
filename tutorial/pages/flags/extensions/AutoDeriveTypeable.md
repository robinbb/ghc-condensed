---
title: "AutoDeriveTypeable"
flag: "AutoDeriveTypeable"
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

- Category: Deriving Mechanism.
- Hard-coded: N/A.
- Editions: none.
- Stability: Uncategorized; the user's guide lists the flag as undocumented.
- Notes: A no-op since GHC 7.10, when every type gained a `Typeable`
  instance; it survived only so that old pragmas parsed.
