---
title: "-Wcompat-unqualified-imports"
flag: "-Wcompat-unqualified-imports"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Gone.
codes:
  - GHC-82347
staging: []
---

## Staging with GHC

There is nothing to stage: the fork rejects only the name, so delete it
from pragmas, options and Cabal files before the move to ghc-condensed.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-13.
- Now: Gone. Deprecated at the fork point ("This warning no longer does
  anything; see GHC #24904"): no check ran under it.
- Codes: `TcRnCompatUnqualifiedImport`: GHC-82347, `Outdated` already.
- Groups: none.
