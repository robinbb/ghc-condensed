---
title: "LambdaCase"
flag: "LambdaCase"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XLambdaCase"
---

## Staging with GHC

GHC's `-XLambdaCase` turns the extension on in every module, as the fork
does. The `LANGUAGE` pragmas that name it can then be deleted. GHC cannot
be made to reject them, so delete them before the move to ghc-condensed,
which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: On.
- Editions: GHC2024.
- Stability: Stable.
- Notes: `\case` and `\cases` expressions are always accepted; `cases` is a
  keyword only after a backslash. Stable and in GHC2024; 113 of the 542
  corpus packages enabled it.
