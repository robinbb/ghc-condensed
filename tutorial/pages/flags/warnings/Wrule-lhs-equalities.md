---
title: "-Wrule-lhs-equalities"
flag: "-Wrule-lhs-equalities"
kind: warning
summary: >-
  Deleted warning flag. A rewrite rule whose left-hand side needs two types
  to be equal is an error, GHC-53522, whatever the flags.
codes:
  - GHC-53522
  - GHC-93741
staging:
  - "-Werror=rule-lhs-equalities"
---

## What changed

In GHC, `-Wrule-lhs-equalities`, on by default, warns about a rule whose
left-hand side needs an equality of types that GHC cannot quantify over, and
drops the rule. In ghc-condensed the flag is deleted and such a rule is an
error, `GHC-53522`, under `-w` too.

## What to do

- Delete the rule, which GHC never used, as the [Optimisation
  pragmas](../../transformations/pragmas.md) chapter shows in its section
  "Rules that need equalities".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=rule-equality}
:::

## Staging with GHC

GHC's `-Werror=rule-lhs-equalities` makes its warning an error with the
fork's code, `GHC-53522`; the [Optimisation
pragmas](../../transformations/pragmas.md) chapter's section "Rules that
need equalities" shows GHC's verdicts under it. A module's own `OPTIONS_GHC`
pragma that turns the warning off overrides the option, so delete such
pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-15.
- Now: Error, no flag. A RULE whose left-hand side gives rise to equality
  constraints GHC cannot quantify over stops the module; GHC 9.14 dropped
  the rule with a warning, planning the error for 9.18.
- Codes: `TcRnRuleLhsEqualities`: GHC-53522, an error with the warning's
  message less its "Discarding" and "NB" lines.
- Groups: `-Wdefault`.
