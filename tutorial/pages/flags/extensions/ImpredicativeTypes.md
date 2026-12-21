---
title: "ImpredicativeTypes"
flag: "ImpredicativeTypes"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XImpredicativeTypes"
---

## Staging with GHC

GHC's `-XImpredicativeTypes` turns the extension on in every module, as the
fork does. The `LANGUAGE` pragmas that name it can then be deleted. GHC
cannot be made to reject them, so delete them before the move to
ghc-condensed, which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: On.
- Editions: none.
- Stability: Experimental.
- Notes: Quick Look runs on every application, and a forall may sit under
  any type constructor or in a type application. Experimental in proposal
  669, but unchanged since 9.2 and conservative: it only accepts more.
