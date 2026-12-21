---
title: "PatternSignatures"
flag: "PatternSignatures"
kind: extension
status: stub
summary: >-
  Deleted language extension.
staging:
  - "-XScopedTypeVariables"
---

## Staging with GHC

The name was a deprecated alias of `ScopedTypeVariables`, whose own
[page](ScopedTypeVariables.md) says how the fork treats it. GHC's
`-XScopedTypeVariables` gives GHC the fork's behaviour; delete the alias
from pragmas and options before the move to ghc-condensed, which rejects
it.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Type Signatures.
- Hard-coded: N/A.
- Editions: none.
- Stability: Uncategorized; the user's guide lists the flag as undocumented.
- Notes: A deprecated alias of ScopedTypeVariables.
