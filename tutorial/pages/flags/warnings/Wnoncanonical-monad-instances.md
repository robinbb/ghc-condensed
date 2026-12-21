---
title: "-Wnoncanonical-monad-instances"
flag: "-Wnoncanonical-monad-instances"
kind: warning
summary: >-
  Deleted warning flag. A `Monad` instance that defines `return` or `(>>)`
  itself, or an `Applicative` that defines `pure` or `(*>)` through them, is
  an error, GHC-22705, whatever the flags.
codes:
  - GHC-22705
  - GHC-93741
staging:
  - "-Werror=noncanonical-monad-instances"
---

## What changed

In GHC, `-Wnoncanonical-monad-instances`, on by default, warns about a
`return` other than `return = pure`, a `(>>)` other than `(>>) = (*>)`, and
a `pure` or `(*>)` that is an alias of `return` or `(>>)`. In ghc-condensed
the flag is deleted and such a definition is an error, `GHC-22705`, under
`-w` too. The fork also reports the aliases spelt out with arguments,
`pure x = return x`.

## What to do

- Move the definition to the `Applicative` instance, as the [Classes and
  instances](../../transformations/classes.md) chapter shows in its section
  "Non-canonical `Monad` instances".
- Delete the flag wherever it is named, in any spelling (with `-Wno-`,
  `-Werror=` and the others): in `OPTIONS_GHC` pragmas, in `ghc-options`
  fields and on command lines. ghc-condensed rejects a warning flag that it
  does not know, with `GHC-93741`.

::: {include=noncanonical-monad}
:::

## Staging with GHC

GHC's `-Werror=noncanonical-monad-instances` makes its warning an error with
the fork's code, `GHC-22705`. GHC does not report `pure x = return x` where
`return` is left to its default. A module's own `OPTIONS_GHC` pragma that
turns the warning off overrides the option, so delete such pragmas first
([The porting loop](../../porting.md)).

## The fork's record

From `DELETED-WARNINGS.md` at the fork's root:

- Deleted: 2026-12-18.
- Now: Error, no flag. A Monad instance's `return` other than
  `return = pure` or `(>>)` other than `(>>) = (*>)`, and an Applicative
  instance's `pure` or `(*>)` defined through `return` or `(>>)` (the alias
  or its eta-expansion), stop the module.
- Codes: `TcRnNonCanonicalDefinition` (`NonCanonicalMonad`): GHC-22705, an
  error.
- Groups: `-Wdefault`.
