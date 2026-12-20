---
title: "-Wsimplifiable-class-constraints"
flag: "-Wsimplifiable-class-constraints"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Gone.
codes:
  - GHC-62412
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-15.
- Now: Gone. A class constraint in a signature that a top-level instance
  could simplify (`Eq [a] => ...`) is accepted silently; GHC checked it only
  under NoMonoLocalBinds, which went in the same commit.
- Codes: GHC-62412, `TcRnSimplifiableConstraint`, retired (`Outdated`).
- Groups: `-Wdefault`.
