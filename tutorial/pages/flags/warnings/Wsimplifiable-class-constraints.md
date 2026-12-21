---
title: "-Wsimplifiable-class-constraints"
flag: "-Wsimplifiable-class-constraints"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Gone.
codes:
  - GHC-62412
staging: []
---

## Staging with GHC

No GHC option is known to approximate this change. GHC still accepts what
the fork rejects here, so this change is made after the move to
ghc-condensed.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-15.
- Now: Gone. A class constraint in a signature that a top-level instance
  could simplify (`Eq [a] => ...`) is accepted silently; GHC checked it only
  under NoMonoLocalBinds, which went in the same commit.
- Codes: GHC-62412, `TcRnSimplifiableConstraint`, retired (`Outdated`).
- Groups: `-Wdefault`.
