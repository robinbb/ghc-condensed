---
title: "ApplicativeDo"
flag: "ApplicativeDo"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded off.
---

The fork's record of this change, from `DELETED-EXTENSIONS.md` at the fork's
root:

- Category: Syntax.
- Hard-coded: Off.
- Editions: none.
- Stability: Uncategorized; the user's guide gives no stability status.
- Notes: A `do` block always desugars through `>>=` and `>>`, never `<$>`
  and `<*>`, so do-notation needs `Monad`; independent statements are
  written applicatively by hand. Four corpus packages used it.
