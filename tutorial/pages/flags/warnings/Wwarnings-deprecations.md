---
title: "-Wwarnings-deprecations"
flag: "-Wwarnings-deprecations"
kind: warning
summary: >-
  Deleted warning flag, the old name of `-Wdeprecations`, which stays.
codes:
  - GHC-93741
staging: []
---

## What changed

In GHC `-Wwarnings-deprecations` is a second spelling of `-Wdeprecations`,
the flag for `WARNING` and `DEPRECATED` pragmas. ghc-condensed has the
current name alone, and the warning is unchanged.

## What to do

- Write `-Wdeprecations` in its place, as the appendix [Pragmas and
  options](../../pragmas-and-options.md) shows in its section "Old names",
  wherever the old name stands: in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

## Staging with GHC

GHC accepts both spellings without a word, so there is nothing to stage.
Search the source and the build files for the old one.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-13.
- Now: Gone. The compatibility spelling of `-Wdeprecations`, the default
  warning category of `WARNING` and `DEPRECATED` pragmas, which stays.
- Codes: none; the name controlled the `deprecations` category.
- Groups: `-Wdefault`, as the category is on by default.
