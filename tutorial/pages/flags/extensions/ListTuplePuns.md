---
title: "ListTuplePuns"
flag: "ListTuplePuns"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XListTuplePuns"
---

## Staging with GHC

GHC's `-XListTuplePuns` turns the extension on in every module, as the fork
does. The `LANGUAGE` pragmas that name it can then be deleted. GHC cannot
be made to reject them, so delete them before the move to ghc-condensed,
which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: On.
- Editions: Haskell98, Haskell2010, GHC2021, GHC2024.
- Stability: Uncategorized; the user's guide gives no status (added in
  9.10.1).
- Notes: List, tuple and sum syntax in a type always denotes the type
  constructors and a tick the data constructors; the prefix names `List`,
  `Tuple2`, `Sum2#` of proposal 475 stay. No corpus package used the flag.
