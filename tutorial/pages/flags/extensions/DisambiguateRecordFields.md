---
title: "DisambiguateRecordFields"
flag: "DisambiguateRecordFields"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XDisambiguateRecordFields"
---

## Staging with GHC

GHC's `-XDisambiguateRecordFields` turns the extension on in every module,
as the fork does. The `LANGUAGE` pragmas that name it can then be deleted.
GHC cannot be made to reject them, so delete them before the move to
ghc-condensed, which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: On.
- Editions: GHC2024; also implied by RecordWildCards and
  DuplicateRecordFields.
- Stability: Stable.
- Notes: A field in record construction or pattern matching is resolved
  through its data constructor, and a field in an update among the fields in
  scope alone. Accepts strictly more programs; GHC2024 enables it.
