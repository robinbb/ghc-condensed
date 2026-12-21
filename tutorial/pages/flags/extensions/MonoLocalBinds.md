---
title: "MonoLocalBinds"
flag: "MonoLocalBinds"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XMonoLocalBinds"
---

## Staging with GHC

GHC's `-XMonoLocalBinds` turns the extension on in every module, as the
fork does. The `LANGUAGE` pragmas that name it can then be deleted. GHC
cannot be made to reject them, so delete them before the move to
ghc-condensed, which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: On.
- Editions: GHC2024.
- Stability: Uncategorized; the user's guide lists it as included in
  GHC2024.
- Notes: A local binding without a signature is generalised only when every
  free variable it mentions is closed; top-level bindings always are.
  GHC2024's choice, and what GADTs, TypeFamilies and LinearTypes implied.
