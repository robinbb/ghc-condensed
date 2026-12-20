---
title: "QualifiedStrings"
flag: "QualifiedStrings"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded off.
---

The fork's record of this change, from `DELETED-EXTENSIONS.md` at the fork's
root:

- Category: Literals.
- Hard-coded: Off.
- Editions: none.
- Stability: Uncategorized; newer than proposal 669, and the user's guide
  gives no status.
- Notes: `M."text"` is no longer a literal; it parses as the constructor `M`
  composed with `"text"` by `.`, as before GHC 10. The sugar for
  `M.fromString "text"` cost a literal form through the whole front end.
