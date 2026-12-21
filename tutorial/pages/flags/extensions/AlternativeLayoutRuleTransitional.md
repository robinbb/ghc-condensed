---
title: "AlternativeLayoutRuleTransitional"
flag: "AlternativeLayoutRuleTransitional"
kind: extension
summary: >-
  Deleted extension. The layout algorithm that it chose is gone; there is
  one layout rule.
codes:
  - GHC-46537
staging:
  - "-Werror=deprecated-flags"
---

## What changed

`AlternativeLayoutRuleTransitional` chose another algorithm for layout,
which GHC calls deprecated, never finished and never documented. In
ghc-condensed the algorithm is deleted with its two names.

## What to do

- Lay the module out for the ordinary rule, if it was written for the other
  one.
- Delete the extension wherever it is named, in either form
  (`AlternativeLayoutRuleTransitional` or
  `NoAlternativeLayoutRuleTransitional`): in `LANGUAGE` pragmas, where
  ghc-condensed rejects it as an unsupported extension (`GHC-46537`), and in
  `-X` options, including a Cabal file's `default-extensions`, where it is
  an unrecognised flag.

## Staging with GHC

GHC's `-Werror=deprecated-flags` makes its warning about the deprecated name
an error, `GHC-53692`, as the appendix [Pragmas and
options](../../pragmas-and-options.md) shows in its section "Old names".

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: N/A.
- Editions: none.
- Stability: Deprecated.
- Notes: As for AlternativeLayoutRule: the transitional variant of the same
  unfinished experiment.
