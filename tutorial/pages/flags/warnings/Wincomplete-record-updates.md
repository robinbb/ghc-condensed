---
title: "-Wincomplete-record-updates"
flag: "-Wincomplete-record-updates"
kind: warning
summary: >-
  Deleted warning flag. A record update that may fail is an error,
  GHC-62161, whatever the flags.
codes:
  - GHC-62161
  - GHC-37316
  - GHC-50841
  - GHC-93741
staging:
  - "-Werror=incomplete-record-updates"
---

## What changed

In GHC, `-Wincomplete-record-updates` (in `-Wall`) warns about an update of
a field that not every constructor of its type has, where the pattern-match
checker cannot rule the other constructors out. In ghc-condensed the flag is
deleted and such an update is an error, `GHC-62161`, the code of every match
that can fail, under `-w` too.

## What to do

- Match on the constructors before the update, as the
  [Records](../../transformations/records.md) chapter shows in its section
  "Updates that may fail".
- A match on a pattern synonym serves as well, but only when the checker
  sees through the synonym to the constructors
  ([Patterns: Pattern synonyms](../../transformations/patterns.md#pattern-synonyms)).
  After a match on an opaque synonym, or on one that views through a
  function (`(isPriced -> True)`), the update is reported, with a
  `COMPLETE` pragma or without one, so match on the constructors there.
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=partial-update}
:::

GHC follows no synonym, so it reports an update after a match on a
transparent synonym that the fork accepts.

```{.haskell example=update-through-synonym variant=before ghc=ok staging-options="-Werror=incomplete-record-updates" ghc-staged=fail:GHC-62161 fork=ok run=yes}
{-# LANGUAGE PatternSynonyms #-}

module Main (main) where

import Prelude (IO, Int, fromInteger, print)

data Item = Priced {price :: Int} | Free

pattern Cost :: Int -> Item
pattern Cost n = Priced n

discount :: Item -> Item
discount i@(Cost _) = i {price = 1}
discount Free = Free

main :: IO ()
main = case discount (Priced 5) of
  Priced n -> print n
  Free -> print 0
```

## Staging with GHC

GHC's `-Werror=incomplete-record-updates` makes its warning an error with
the fork's code, `GHC-62161`; the
[Records](../../transformations/records.md) chapter's section "Updates that
may fail" shows GHC's verdicts under it. A module's own `OPTIONS_GHC` pragma
that turns the warning off overrides the option, so delete such pragmas
first ([The porting loop](../../porting.md)).

After a match on a transparent pattern synonym, as above, GHC reports an
update that the fork accepts. GHC reports it with a `COMPLETE` pragma too,
which the fork would reject as unnecessary, `GHC-37316`: accept GHC's report
for such a module while staging.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-09.
- Now: Error, no flag.
- Codes: GHC-62161, `DsNonExhaustivePatterns` in the record-update context
  (the code of every non-exhaustive match), an error with the warning's
  message: an update of a field that not every constructor of its type has,
  where the checker cannot prove the record is one of the constructors with
  the field; an update after a match that rules the others out, or through a
  pattern synonym a `COMPLETE` pragma covers, stays accepted.
- Groups: `-Wall`.

The record was written before master's commits of 2026-12-25 (e90c70e020,
3f8169148e), which let the checker see through a transparent pattern
synonym: a match on one now rules out the other constructors without a
`COMPLETE` pragma, and a pragma over such synonyms is an error when it is
unnecessary (`GHC-37316`) or false (`GHC-50841`).
