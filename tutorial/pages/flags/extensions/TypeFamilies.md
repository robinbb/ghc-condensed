---
title: "TypeFamilies"
flag: "TypeFamilies"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XTypeFamilies"
---

## Staging with GHC

GHC's `-XTypeFamilies` turns the extension on in every module, as the fork
does. The `LANGUAGE` pragmas that name it can then be deleted. GHC cannot
be made to reject them, so delete them before the move to ghc-condensed,
which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: On.
- Editions: none.
- Stability: Uncategorized; the user's guide gives no stability status.
- Notes: Type and data families and associated types may always be declared.
  Every program accepted without the flag means the same with it, since
  MonoLocalBinds, KindSignatures and ExplicitNamespaces are on.
