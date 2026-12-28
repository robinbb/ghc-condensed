---
title: "-Wterm-variable-capture"
flag: "-Wterm-variable-capture"
kind: changed-default
summary: >-
  Changed default. The warning about a type variable named like a term
  variable in scope is in `-Wall`.
codes:
  - GHC-54201
staging:
  - "-Wterm-variable-capture"
---

## What changed

`-Wterm-variable-capture` warns, with `GHC-54201`, about a type signature
that quantifies a type variable implicitly under the name of a term
variable in scope, since RequiredTypeArguments can read such a name as the
term. In GHC the warning is in no group; in ghc-condensed it is in
`-Wall`. It remains a warning.

## What to do

- Nothing, for a build whose warnings are not errors, or for a clash with
  a temporary whole `import Prelude` ([Reports that the whole import
  causes](../../transformations/imports.md#reports-that-the-whole-import-causes)).
- Under `-Wall -Werror`, rename the type variable in that signature, as
  [Names and bindings: Type variables named like
  terms](../../transformations/bindings.md#type-variables-named-like-terms)
  shows, or give the option `-Wno-term-variable-capture`.

::: {include=term-capture}
:::

## Staging with GHC

GHC's `-Wterm-variable-capture` turns the warning on, as the fork's
`-Wall` does; with `-Werror` it stops the build on the same signatures.

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Changed: 2026-12-23.
- Now: In `-Wall` (upstream in no group): a type variable a signature
  quantifies implicitly under the name of a term variable in scope warns
  under `-Wall`, since RequiredTypeArguments reads such a name as the term.
- Codes: GHC-54201, `TcRnCapturedTermName`, kept; its bracket says
  `(in -Wall)`.
- Groups: `-Wall` (was none).
