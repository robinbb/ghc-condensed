---
title: "FlexibleInstances"
flag: "FlexibleInstances"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
---

The fork's record of this change, from `DELETED-EXTENSIONS.md` at the fork's
root:

- Category: Classes & Instances.
- Hard-coded: On.
- Editions: GHC2021, GHC2024; also implies TypeSynonymInstances.
- Stability: Stable.
- Notes: An instance head may be any type, `C (Maybe Int)` or `C [a]` as
  well as `C (T a b)`; the termination rules still apply. Stable, in both
  editions and, with TypeSynonymInstances, named by 246 of the 542 corpus
  packages.
