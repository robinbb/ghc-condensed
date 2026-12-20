---
title: "ScopedTypeVariables"
flag: "ScopedTypeVariables"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
---

The fork's record of this change, from `DELETED-EXTENSIONS.md` at the fork's
root:

- Category: Type Signatures.
- Hard-coded: On.
- Editions: GHC2021, GHC2024.
- Stability: Uncategorized; the user's guide lists it as included in GHC2021
  and GHC2024.
- Notes: Type variables are always lexically scoped: an outer `forall`, a
  class or instance head and a pattern signature bind them over the body.
  GHC2021 enables it, and the unscoped reading was a trap.
