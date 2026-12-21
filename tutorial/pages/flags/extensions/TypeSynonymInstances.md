---
title: "TypeSynonymInstances"
flag: "TypeSynonymInstances"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XTypeSynonymInstances"
---

## Staging with GHC

GHC's `-XTypeSynonymInstances` turns the extension on in every module, as
the fork does. The `LANGUAGE` pragmas that name it can then be deleted. GHC
cannot be made to reject them, so delete them before the move to
ghc-condensed, which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Classes & Instances.
- Hard-coded: On.
- Editions: GHC2021, GHC2024; also implied by FlexibleInstances.
- Stability: Stable.
- Notes: An instance head may mention a type synonym, which stands for its
  expansion as everywhere else. Stable and in both editions; the Haskell 98
  rule only rejected programs.
