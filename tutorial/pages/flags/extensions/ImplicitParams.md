---
title: "ImplicitParams"
flag: "ImplicitParams"
kind: extension
summary: >-
  Deleted extension, hard-coded off: there are no implicit parameters, and
  HasCallStack is the one use of the mechanism that stays.
codes:
  - GHC-24180
  - GHC-46537
  - GHC-61689
  - GHC-87224
staging:
  - "-XNoImplicitParams"
---

## What changed

ImplicitParams adds parameters that a function receives from the context
of its call: `?name :: T` in a signature, `?name` in an expression and
`let ?name = e` at the call. In ghc-condensed the extension is deleted
with the syntax. `HasCallStack` and `HasExceptionContext` work as in
GHC; a program that reads `?callStack` itself takes `callStack` from
GHC.Stack. Through ghc-internal, where the class `IP` can still be
named, any other `IP` constraint is an error, `GHC-87224`.

## What to do

- Pass each implicit parameter as an ordinary argument, as the [Types and
  signatures](../../transformations/types.md) chapter shows in its section
  "Implicit parameters".
- Delete the extension wherever it is named, in either form
  (`ImplicitParams` or `NoImplicitParams`): in `LANGUAGE` pragmas, where
  ghc-condensed rejects it as an unsupported extension (`GHC-46537`), and
  in `-X` options, including a Cabal file's `default-extensions`, where
  it is an unrecognised flag.

::: {include=implicit-param}
:::

## Staging with GHC

The extension is in no edition, so GHC has it off too unless a pragma, a
Cabal file or an option names it: delete those, and GHC rejects what the
fork rejects. `-XNoImplicitParams` serves against an `-X` option of a
build tool; a module's own pragma overrides it.

## The fork's record

From `DELETED-EXTENSIONS.md` at the fork's root:

- Category: Type Signatures.
- Hard-coded: Off.
- Editions: none.
- Stability: Stable.
- Notes: There are no implicit parameters: `?x` is not syntax, in a binding,
  an expression or a constraint. The class IP remains only as HasCallStack
  and HasExceptionContext; any other IP constraint is an error (GHC-87224).
