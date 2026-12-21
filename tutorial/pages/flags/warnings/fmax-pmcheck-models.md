---
title: "-fmax-pmcheck-models"
flag: "-fmax-pmcheck-models"
kind: changed-default
summary: >-
  Changed default. The pattern-match checker's limit is 10,000 models, where
  GHC's is 30, and a match that needs more is an error, GHC-61505.
codes:
  - GHC-61505
staging:
  - "-fmax-pmcheck-models=10000"
---

## What changed

`-fmax-pmcheck-models` limits the work that the pattern-match checker spends
on one match. In GHC the default is 30, and at the limit the checker goes on
with an approximation. In ghc-condensed the flag stays, its default is
10,000, and a match that needs more models is an error, `GHC-61505`: an
approximate verdict could call a complete match incomplete, or miss a
redundant clause, and each is an error in ghc-condensed.

## What to do

- Simplify the match, or raise the limit in the module's `OPTIONS_GHC`
  pragma, as the [Patterns](../../transformations/patterns.md) chapter shows
  in its section "Matches too large to check".
- Look again at a pragma or an option that already sets the limit: one that
  raised it for GHC may still be lower than the fork's default, and can then
  be deleted.

::: {include=model-limit}
:::

## Staging with GHC

GHC's `-fmax-pmcheck-models=10000` gives GHC the fork's limit, so that it
checks as precisely every match that the fork accepts. No option makes GHC
reject a match over the limit.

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
