---
title: "DuplicateRecordFields"
flag: "DuplicateRecordFields"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XDuplicateRecordFields"
---

## Staging with GHC

GHC's `-XDuplicateRecordFields` turns the extension on in every module, as
the fork does. The `LANGUAGE` pragmas that name it can then be deleted. GHC
cannot be made to reject them, so delete them before the move to
ghc-condensed, which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: On.
- Editions: none.
- Stability: Uncategorized; the user's guide gives no stability status.
- Notes: Datatypes in one module may share field names and a module may
  export the shared fields together; a bare selector of a shared name is
  ambiguous. Record-heavy code already relies on it.
