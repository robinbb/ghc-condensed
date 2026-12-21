---
title: "ApplicativeDo"
flag: "ApplicativeDo"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded off.
staging:
  - "-XNoApplicativeDo"
---

## Staging with GHC

GHC's `-XNoApplicativeDo` turns the extension off, as the fork does, in
every module that does not turn it on itself. Delete the `LANGUAGE` pragmas
that name it, and GHC then rejects what the fork rejects.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: Off.
- Editions: none.
- Stability: Uncategorized; the user's guide gives no stability status.
- Notes: A `do` block always desugars through `>>=` and `>>`, never `<$>`
  and `<*>`, so do-notation needs `Monad`; independent statements are
  written applicatively by hand. Four corpus packages used it.
