---
title: "-Wnoncanonical-monad-instances"
flag: "-Wnoncanonical-monad-instances"
kind: warning
status: stub
summary: >-
  Deleted warning flag. Now: Error, no flag.
codes:
  - GHC-22705
staging:
  - "-Werror=noncanonical-monad-instances"
---

## Staging with GHC

GHC's `-Werror=noncanonical-monad-instances` turns the warning into an
error, as the fork does. A module's own `OPTIONS_GHC` pragma that turns the
warning off (`-Wno-noncanonical-monad-instances`, `-w`) overrides it, so
delete such pragmas first.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-18.
- Now: Error, no flag. A Monad instance's `return` other than
  `return = pure` or `(>>)` other than `(>>) = (*>)`, and an Applicative
  instance's `pure` or `(*>)` defined through `return` or `(>>)` (the alias
  or its eta-expansion), stop the module.
- Codes: `TcRnNonCanonicalDefinition` (`NonCanonicalMonad`): GHC-22705, an
  error.
- Groups: `-Wdefault`.
