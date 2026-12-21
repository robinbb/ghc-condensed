---
title: "-Wforall-identifier"
flag: "-Wforall-identifier"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Gone.
codes:
  - GHC-64088
staging: []
---

## Staging with GHC

There is nothing to stage: the fork rejects only the name, so delete it
from pragmas, options and Cabal files before the move to ghc-condensed.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-13.
- Now: Gone. Deprecated at the fork point ("forall is no longer a valid
  identifier"): no check ran under it.
- Codes: `TcRnForallIdentifier`: GHC-64088, `Outdated` already.
- Groups: none.
