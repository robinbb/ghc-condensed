---
title: "ExplicitLevelImports"
flag: "ExplicitLevelImports"
kind: extension
status: stub
summary: >-
  Deleted language extension, hard-coded off.
staging:
  - "-XNoExplicitLevelImports"
---

## Staging with GHC

GHC's `-XNoExplicitLevelImports` turns the extension off, as the fork does,
in every module that does not turn it on itself. Delete the `LANGUAGE`
pragmas that name it, and GHC then rejects what the fork rejects.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Other.
- Hard-coded: Off.
- Editions: none; it switched ImplicitStagePersistence off.
- Stability: Uncategorized; the user's guide gives no status (added in
  9.14.1).
- Notes: The `splice` and `quote` import modifiers are gone, with the levels
  they gave imported names and the module stages the driver derived from
  them (proposal 682). No corpus package used them.
