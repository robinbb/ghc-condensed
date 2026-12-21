---
title: "-Wunbanged-strict-patterns"
flag: "-Wunbanged-strict-patterns"
kind: warning
summary: >-
  Deleted warning flag. The check is gone: a pattern binding of an unlifted
  variable needs no bang, and is strict as before.
codes:
  - GHC-93741
staging: []
---

## What changed

In GHC, `-Wunbanged-strict-patterns` asks for a bang on a local pattern
binding that binds a variable of unlifted type, as `let I# y = x` does. Such
a binding is strict with the bang or without it. In ghc-condensed the flag
and the check are deleted, and the program compiles as it is.

## What to do

- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

## Staging with GHC

There is nothing to stage: ghc-condensed accepts what GHC accepts here, and
warns about nothing. Delete the name before the move to ghc-condensed.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-12.
- Now: Gone. A local pattern binding that binds an unlifted variable without
  an outermost bang (`let I# y = x`) is accepted silently and matched
  strictly, as every such binding always was; nothing asks for the `!`.
- Codes: GHC-21030, `DsUnbangedStrictPatterns`, retired (`Outdated`).
- Groups: `-W`.
