---
title: "ExplicitForAll"
flag: "ExplicitForAll"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XExplicitForAll"
---

## Staging with GHC

GHC's `-XExplicitForAll` turns the extension on in every module, as the
fork does. The `LANGUAGE` pragmas that name it can then be deleted. GHC
cannot be made to reject them, so delete them before the move to
ghc-condensed, which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Type Signatures.
- Hard-coded: On.
- Editions: GHC2021, GHC2024; also implied by RankNTypes,
  ScopedTypeVariables, LiberalTypeSynonyms, ExistentialQuantification and
  QuantifiedConstraints.
- Stability: Stable.
- Notes: `forall` is always a keyword in types. Nearly every type-level
  extension implied it; the only cost is that `forall` cannot name a type
  variable.
