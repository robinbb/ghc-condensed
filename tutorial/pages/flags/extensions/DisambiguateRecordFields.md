---
title: "DisambiguateRecordFields"
flag: "DisambiguateRecordFields"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
---

The fork's record of this change, from `DELETED-EXTENSIONS.md` at the fork's
root:

- Category: Syntax.
- Hard-coded: On.
- Editions: GHC2024; also implied by RecordWildCards and
  DuplicateRecordFields.
- Stability: Stable.
- Notes: A field in record construction or pattern matching is resolved
  through its data constructor, and a field in an update among the fields in
  scope alone. Accepts strictly more programs; GHC2024 enables it.
