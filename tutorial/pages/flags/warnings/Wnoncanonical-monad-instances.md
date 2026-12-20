---
title: "-Wnoncanonical-monad-instances"
flag: "-Wnoncanonical-monad-instances"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-22705
---

The fork's record of this change, from `DELETED-WARNINGS.md` at the fork's
root:

- Deleted: 2026-12-18.
- Now: Error, no flag. A Monad instance's `return` other than
  `return = pure` or `(>>)` other than `(>>) = (*>)`, and an Applicative
  instance's `pure` or `(*>)` defined through `return` or `(>>)` (the alias
  or its eta-expansion), stop the module.
- Codes: `TcRnNonCanonicalDefinition` (`NonCanonicalMonad`): GHC-22705, an
  error.
- Groups: `-Wdefault`.
