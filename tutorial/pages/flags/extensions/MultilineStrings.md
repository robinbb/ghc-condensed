---
title: "MultilineStrings"
flag: "MultilineStrings"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
---

The fork's record of this change, from `DELETED-EXTENSIONS.md` at the fork's
root:

- Category: Literals.
- Hard-coded: On.
- Editions: none.
- Stability: Uncategorized; newer than proposal 669, and the user's guide
  gives no status.
- Notes: A string literal may always span lines between `"""` delimiters,
  with the common indentation stripped. Before, `"""` lexed as `""` applied
  to another string, never meaningful code, so no program changes meaning.
