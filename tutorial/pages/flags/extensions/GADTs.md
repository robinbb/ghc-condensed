---
title: "GADTs"
flag: "GADTs"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
---

The fork's record of this change, from `DELETED-EXTENSIONS.md` at the fork's
root:

- Category: Types.
- Hard-coded: On.
- Editions: GHC2024.
- Stability: Uncategorized; the user's guide lists it as included in
  GHC2024.
- Notes: A constructor's result type may refine the type's parameters, and
  matching on it refines types. GHC2024's choice; MonoLocalBinds, which it
  implied, is already always on.
