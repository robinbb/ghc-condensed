---
title: "FlexibleInstances"
flag: "FlexibleInstances"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XFlexibleInstances"
---

## Staging with GHC

GHC's `-XFlexibleInstances` turns the extension on in every module, as the
fork does. The `LANGUAGE` pragmas that name it can then be deleted. GHC
cannot be made to reject them, so delete them before the move to
ghc-condensed, which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Classes & Instances.
- Hard-coded: On.
- Editions: GHC2021, GHC2024; also implies TypeSynonymInstances.
- Stability: Stable.
- Notes: An instance head may be any type, `C (Maybe Int)` or `C [a]` as
  well as `C (T a b)`; the termination rules still apply. Stable, in both
  editions and, with TypeSynonymInstances, named by 246 of the 542 corpus
  packages.
