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

No GHC option is known to approximate this change. GHC still accepts what
the fork rejects here, so this change is made after the move to
ghc-condensed.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-13.
- Now: Gone. Deprecated at the fork point ("forall is no longer a valid
  identifier"): no check ran under it.
- Codes: `TcRnForallIdentifier`: GHC-64088, `Outdated` already.
- Groups: none.
