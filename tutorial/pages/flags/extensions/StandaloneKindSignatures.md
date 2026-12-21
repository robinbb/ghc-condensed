---
title: "StandaloneKindSignatures"
flag: "StandaloneKindSignatures"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XStandaloneKindSignatures"
---

## Staging with GHC

GHC's `-XStandaloneKindSignatures` turns the extension on in every module,
as the fork does. The `LANGUAGE` pragmas that name it can then be deleted.
GHC cannot be made to reject them, so delete them before the move to
ghc-condensed, which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Type Signatures.
- Hard-coded: On.
- Editions: GHC2021, GHC2024; also implied by UnliftedDatatypes.
- Stability: Stable.
- Notes: A standalone kind signature may always be given. As ordinary as a
  type signature; GHC2021 enables it, and without CUSKs it is the only way
  to fix a type constructor's kind.
