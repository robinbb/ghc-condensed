---
title: "FlexibleContexts"
flag: "FlexibleContexts"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XFlexibleContexts"
---

## Staging with GHC

GHC's `-XFlexibleContexts` turns the extension on in every module, as the
fork does. The `LANGUAGE` pragmas that name it can then be deleted. GHC
cannot be made to reject them, so delete them before the move to
ghc-condensed, which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Classes & Instances.
- Hard-coded: On.
- Editions: GHC2021, GHC2024.
- Stability: Stable.
- Notes: A class constraint may have any argument types, `Eq [a]` as well as
  `Eq a`, wherever one appears. Stable, in both editions and named by 216 of
  the 542 corpus packages; the Haskell 98 form only rejected programs.
