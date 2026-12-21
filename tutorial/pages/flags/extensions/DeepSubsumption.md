---
title: "DeepSubsumption"
flag: "DeepSubsumption"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded off.
staging:
  - "-XNoDeepSubsumption"
---

## Staging with GHC

GHC's `-XNoDeepSubsumption` turns the extension off, as the fork does, in
every module that does not turn it on itself. Delete the `LANGUAGE` pragmas
that name it, and GHC then rejects what the fork rejects.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: Off.
- Editions: Haskell98, Haskell2010.
- Stability: Legacy.
- Notes: Subsumption is simple: no eta-expansion to match foralls under
  arrows. Simple subsumption is GHC's direction, and the eta-expansions
  changed semantics.
