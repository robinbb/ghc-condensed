---
title: "-Winline-rule-shadowing"
flag: "-Winline-rule-shadowing"
kind: warning
summary: >-
  Deleted warning flag. A rewrite rule that may never fire is an error,
  GHC-95396 or GHC-87502, whatever the flags.
codes:
  - GHC-95396
  - GHC-87502
  - GHC-93741
staging:
  - "-Werror=inline-rule-shadowing"
---

## What changed

In GHC, `-Winline-rule-shadowing`, on by default, warns about a rule with a
function on its left-hand side that may be inlined, or replaced by another
rule, before the rule can fire. In ghc-condensed the flag is deleted and
such a rule is an error, `GHC-95396` or `GHC-87502`, under `-w` too.

## What to do

- Give the functions a phase, or delete the rule, as the [Optimisation
  pragmas](../../transformations/pragmas.md) chapter shows in its section
  "Rules that may never fire".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=rule-inlined-first}
:::

## Staging with GHC

GHC's `-Werror=inline-rule-shadowing` makes its warning an error with the
fork's code, `GHC-95396`; the [Optimisation
pragmas](../../transformations/pragmas.md) chapter's section "Rules that may
never fire" shows GHC's verdicts under it. A module's own `OPTIONS_GHC`
pragma that turns the warning off overrides the option, so delete such
pragmas first ([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-15.
- Now: Error, no flag. A RULE whose head function, or a function applied in
  one of its argument patterns, may inline before the rule can fire, or
  whose argument function has a competing rule, one the user wrote or a
  class method's selector rule, stops the module; a primitive operation's
  folding rules do not compete.
- Codes: `DsRuleMightInlineFirst`: GHC-95396 and
  `DsAnotherRuleMightFireFirst`: GHC-87502, errors with the warnings'
  messages and hints.
- Groups: `-Wdefault`.
