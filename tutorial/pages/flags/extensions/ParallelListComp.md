---
title: "ParallelListComp"
flag: "ParallelListComp"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XParallelListComp"
---

## Staging with GHC

GHC's `-XParallelListComp` turns the extension on in every module, as the
fork does. The `LANGUAGE` pragmas that name it can then be deleted. GHC
cannot be made to reject them, so delete them before the move to
ghc-condensed, which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: On.
- Editions: none; implied by MonadComprehensions.
- Stability: Stable.
- Notes: A list comprehension may have parallel branches. The syntax
  collides with nothing; turning it on only accepts more programs.
