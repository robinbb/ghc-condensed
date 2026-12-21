---
title: "PolyKinds"
flag: "PolyKinds"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XPolyKinds"
---

## Staging with GHC

GHC's `-XPolyKinds` turns the extension on in every module, as the fork
does. The `LANGUAGE` pragmas that name it can then be deleted. GHC cannot
be made to reject them, so delete them before the move to ghc-condensed,
which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: On.
- Editions: GHC2021, GHC2024.
- Stability: Stable.
- Notes: Kinds are always generalised. The default since GHC2021; the
  monomorphic path was a second route through kind inference.
