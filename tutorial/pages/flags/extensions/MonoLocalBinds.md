---
title: "MonoLocalBinds"
flag: "MonoLocalBinds"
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
- Notes: A local binding without a signature is generalised only when every
  free variable it mentions is closed; top-level bindings always are.
  GHC2024's choice, and what GADTs, TypeFamilies and LinearTypes implied.
