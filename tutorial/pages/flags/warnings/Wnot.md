---
title: "-Wnot"
flag: "-Wnot"
kind: warning
summary: >-
  Deleted warning flag, another spelling of `-w`, which stays.
codes:
  - GHC-93741
staging: []
---

## What changed

In GHC `-Wnot` is another spelling of `-w`, which turns every warning off.
ghc-condensed has `-w` alone. In neither spelling does it silence what the
fork has made an error.

## What to do

- Write `-w` in its place, as the appendix [Pragmas and
  options](../../pragmas-and-options.md) shows in its section "Old names",
  wherever the old name stands: in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

## Staging with GHC

GHC accepts both spellings without a word, so there is nothing to stage.
Delete the flag before the staging stage in any case, since it hides the
warnings that the staging options turn into errors ([The porting
loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-13.
- Now: Gone. A deprecated spelling of `-w`, which turns every warning off.
- Codes: none.
- Groups: none; a spelling of `-w`.
