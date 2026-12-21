---
title: "-Winvalid-haddock"
flag: "-Winvalid-haddock"
kind: warning
summary: >-
  Deleted warning flag. Under `-haddock`, a documentation comment that
  attaches to nothing is an error, GHC-94458, whatever the flags.
codes:
  - GHC-94458
  - GHC-05641
  - GHC-93741
staging:
  - "-Werror=invalid-haddock"
---

## What changed

In GHC, `-Winvalid-haddock`, off by default, warns about a documentation
comment that attaches to nothing, or that is the second one for the same
thing, when the module is compiled with `-haddock`. In ghc-condensed the
flag is deleted and such a comment is an error, `GHC-94458` or `GHC-05641`.
Without `-haddock` nothing is checked.

## What to do

- Make the comment an ordinary one, as the appendix [Pragmas and
  options](../../pragmas-and-options.md) shows in its section "Documentation
  comments that document nothing".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=stray-doc-comment}
:::

## Staging with GHC

GHC's `-Werror=invalid-haddock` makes its warning an error with the fork's
codes, where the module is compiled with `-haddock`. A module's own
`OPTIONS_GHC` pragma that turns the warning off overrides the option, so
delete such pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-17.
- Now: Error, no flag, under `-haddock`: a documentation comment that
  attaches to nothing (in an expression, on a `where`-bound binding, before
  the imports, in an instance body), or a second one for an entity, stops
  the module; GHC discarded it. Without `-haddock` nothing is checked.
- Codes: `PsWarnHaddockInvalidPos` and `PsWarnHaddockIgnoreMulti`, renamed
  `PsErrHaddockInvalidPos` and `PsErrHaddockIgnoreMulti`: GHC-94458 and
  GHC-05641, errors with a line saying what to do.
- Groups: none (off by default).
