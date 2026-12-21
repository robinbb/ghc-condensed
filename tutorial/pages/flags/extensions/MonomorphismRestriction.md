---
title: "MonomorphismRestriction"
flag: "MonomorphismRestriction"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded off.
staging:
  - "-XNoMonomorphismRestriction"
---

## Staging with GHC

GHC's `-XNoMonomorphismRestriction` turns the extension off, as the fork
does, in every module that does not turn it on itself. Delete the
`LANGUAGE` pragmas that name it, and GHC then rejects what the fork
rejects.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: Off.
- Editions: Haskell98, Haskell2010, GHC2021, GHC2024.
- Stability: Stable.
- Notes: A binding without a type signature is generalised over its class
  constraints whatever its shape, as GHCi has done since 7.8; `plus = (+)`
  is polymorphic. A signature keeps a constant monomorphic and shared.
