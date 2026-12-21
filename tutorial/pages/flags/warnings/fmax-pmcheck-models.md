---
title: "-fmax-pmcheck-models"
flag: "-fmax-pmcheck-models"
kind: changed-default
status: stub
summary: >-
  Default changed. Now: 10,000 by default (GHC's 30), and a match that needs
  more models than the limit allows is an error with no flag: the
  pattern-match checker never continues wi...
codes:
  - GHC-61505
staging: []
---

## Staging with GHC

No GHC option is known to approximate this change. GHC still accepts what
the fork rejects here, so this change is made after the move to
ghc-condensed.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Changed: 2026-12-09.
- Now: 10,000 by default (GHC's 30), and a match that needs more models than
  the limit allows is an error with no flag: the pattern-match checker never
  continues with an unrefined model set, which could report a match as
  non-exhaustive that is not or miss a redundant clause, each an error here.
- Codes: GHC-61505, `DsMaxPmCheckModelsReached`, an error naming the flag
  (it was a warning with no flag, printed only when the approximate check
  found something to report).
- Groups: none (an `-f` flag).
