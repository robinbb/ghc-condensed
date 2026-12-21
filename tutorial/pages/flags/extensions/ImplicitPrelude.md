---
title: "ImplicitPrelude"
flag: "ImplicitPrelude"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded off.
staging:
  - "-XNoImplicitPrelude"
---

## Staging with GHC

GHC's `-XNoImplicitPrelude` turns the extension off, as the fork does, in
every module that does not turn it on itself. Delete the `LANGUAGE` pragmas
that name it, and GHC then rejects what the fork rejects.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Other.
- Hard-coded: Off.
- Editions: Haskell98, Haskell2010, GHC2021, GHC2024; switched off by
  RebindableSyntax.
- Stability: Stable.
- Notes: No module imports the Prelude implicitly; each lists what it uses,
  written by `prelude-imports/imports.rb` from the compiler's import dumps,
  by `add.rb --fetch` for the corpus. GHCi still imports the Prelude.
