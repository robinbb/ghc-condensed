---
title: "MultilineStrings"
flag: "MultilineStrings"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XMultilineStrings"
---

## Staging with GHC

GHC's `-XMultilineStrings` turns the extension on in every module, as the
fork does. The `LANGUAGE` pragmas that name it can then be deleted. GHC
cannot be made to reject them, so delete them before the move to
ghc-condensed, which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Literals.
- Hard-coded: On.
- Editions: none.
- Stability: Uncategorized; newer than proposal 669, and the user's guide
  gives no status.
- Notes: A string literal may always span lines between `"""` delimiters,
  with the common indentation stripped. Before, `"""` lexed as `""` applied
  to another string, never meaningful code, so no program changes meaning.
