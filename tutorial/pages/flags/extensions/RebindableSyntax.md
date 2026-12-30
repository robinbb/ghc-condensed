---
title: "RebindableSyntax"
flag: "RebindableSyntax"
kind: extension
summary: >-
  Deleted extension, hard-coded on: literals, negation, literal patterns
  and `do` blocks call the functions of their standard names that are in
  scope, so a module imports them.
codes:
  - GHC-46537
  - GHC-76037
staging:
  - "-XRebindableSyntax"
---

## What changed

In GHC, RebindableSyntax (off by default) makes a piece of syntax that is
desugared into a call of a Prelude function call instead the function of
that name in scope: `fromInteger` for an integer literal, `negate` for a
negation, `(>>=)` and `(>>)` for a `do` block, and so on. In
ghc-condensed the extension is deleted and always on, so a module brings
those names into scope, usually from the Prelude. An `if` calls a function
named `ifThenElse` only when the module brings one into scope.

## What to do

- Import the names that the module's syntax needs, as the table of the
  [Imports and exports](../../transformations/imports.md) chapter lists
  them, in its section "Syntax uses the names in scope". The fork reports
  each missing one with `GHC-76037`.
- Look for a function of the module's own with one of those names, such as
  `(>>=)`: the fork's syntax calls it, where GHC's did not, and no compiler
  reports the change ([A function of the module's
  own](../../transformations/imports.md#a-function-of-the-modules-own)).
- Delete the extension wherever it is named: in `LANGUAGE` pragmas, where
  ghc-condensed rejects it as an unsupported extension (`GHC-46537`), and in
  `-X` options, including a Cabal file's `default-extensions`, where it is
  an unrecognised flag.

::: {include=literal-needs-frominteger}
:::

## Staging with GHC

GHC's `-XRebindableSyntax` makes its syntax use the names in scope in every
module, as the fork's does, and turns off the implicit import of the Prelude
with it, so every module imports the Prelude and what its syntax uses. The
[Imports and exports](../../transformations/imports.md) chapter's section
"Syntax uses the names in scope" shows GHC's verdicts under it. Delete the
extension's `LANGUAGE` pragmas before the move to ghc-condensed, which
rejects them.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Syntax.
- Hard-coded: On.
- Editions: none.
- Stability: Uncategorized; the user's guide gives it no status.
- Notes: Literals, negation, do and the overloaded syntaxes mean what is in
  scope under the standard name; `if` rebinds to a non-standard ifThenElse
  only; modules import what they use; generated code keeps standard names.
