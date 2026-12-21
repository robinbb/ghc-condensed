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

No GHC option is known to approximate this change. GHC still accepts what
the fork rejects here, so this change is made after the move to
ghc-condensed.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Deriving Mechanism.
- Hard-coded: N/A.
- Editions: none.
- Stability: Uncategorized; the user's guide lists the flag as undocumented.
- Notes: A no-op since GHC 7.10, when every type gained a `Typeable`
  instance; it survived only so that old pragmas parsed.
