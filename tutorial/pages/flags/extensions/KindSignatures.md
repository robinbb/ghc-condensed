---
title: "KindSignatures"
flag: "KindSignatures"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XKindSignatures"
---

## Staging with GHC

GHC's `-XKindSignatures` turns the extension on in every module, as the
fork does. The `LANGUAGE` pragmas that name it can then be deleted. GHC
cannot be made to reject them, so delete them before the move to
ghc-condensed, which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Type Signatures.
- Hard-coded: On.
- Editions: GHC2021, GHC2024; also implied by PolyKinds and TypeInType.
- Stability: Stable.
- Notes: Kind signatures may always be given. As ordinary as type
  annotations; GHC2021 enables them.
