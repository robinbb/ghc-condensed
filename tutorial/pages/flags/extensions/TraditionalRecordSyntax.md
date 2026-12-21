---
title: "TraditionalRecordSyntax"
flag: "TraditionalRecordSyntax"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XTraditionalRecordSyntax"
---

## Staging with GHC

GHC's `-XTraditionalRecordSyntax` turns the extension on in every module,
as the fork does. The `LANGUAGE` pragmas that name it can then be deleted.
GHC cannot be made to reject them, so delete them before the move to
ghc-condensed, which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: On.
- Editions: Haskell98, Haskell2010, GHC2021, GHC2024.
- Stability: Stable.
- Notes: Record syntax (`C {f = x}` in declarations, construction, update
  and patterns) is always accepted. Stable and in every edition; none of the
  542 corpus packages turned it off.
