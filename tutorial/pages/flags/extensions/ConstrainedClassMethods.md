---
title: "ConstrainedClassMethods"
flag: "ConstrainedClassMethods"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XConstrainedClassMethods"
---

## Staging with GHC

GHC's `-XConstrainedClassMethods` turns the extension on in every module,
as the fork does. The `LANGUAGE` pragmas that name it can then be deleted.
GHC cannot be made to reject them, so delete them before the move to
ghc-condensed, which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Classes & Instances.
- Hard-coded: On.
- Editions: GHC2021, GHC2024; also implied by MultiParamTypeClasses.
- Stability: Stable.
- Notes: A class method may constrain the class variables. The Haskell 98
  restriction rejected harmless programs; GHC2021 already lifted it.
