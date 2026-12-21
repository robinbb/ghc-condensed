---
title: "DataKinds"
flag: "DataKinds"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded on.
staging:
  - "-XDataKinds"
---

## Staging with GHC

GHC's `-XDataKinds` turns the extension on in every module, as the fork
does. The `LANGUAGE` pragmas that name it can then be deleted. GHC cannot
be made to reject them, so delete them before the move to ghc-condensed,
which does.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Types.
- Hard-coded: On.
- Editions: GHC2024.
- Stability: Stable.
- Notes: Every data type is promoted to a kind. Promotion is pervasive and
  GHC2024 enables it; the flag only rejected programs.
