---
title: "QualifiedDo"
flag: "QualifiedDo"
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
- Stability: Stable.
- Notes: `M.do` is a parse error; a `do` block uses the `>>=`, `>>` and
  `fail` in scope, which `RebindableSyntax` can redirect. Template Haskell's
  `DoE` loses its module qualifier. No corpus package used it.
