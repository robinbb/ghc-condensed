---
title: "QualifiedDo"
flag: "QualifiedDo"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded off.
staging:
  - "-XNoQualifiedDo"
---

## Staging with GHC

GHC's `-XNoQualifiedDo` turns the extension off, as the fork does, in every
module that does not turn it on itself. Delete the `LANGUAGE` pragmas that
name it, and GHC then rejects what the fork rejects.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: Off.
- Editions: none.
- Stability: Stable.
- Notes: `M.do` is a parse error; a `do` block uses the `>>=`, `>>` and
  `fail` in scope, which `RebindableSyntax` can redirect. Template Haskell's
  `DoE` loses its module qualifier. No corpus package used it.
