---
title: Imports and exports
summary: >-
  The Prelude is never imported implicitly, and literals, negation and do
  blocks use the names in scope; each module lists what it takes from the
  Prelude.
flags:
  - ImplicitPrelude
  - RebindableSyntax
codes:
  - GHC-76037
---

## The Prelude is never imported implicitly

GHC imports the Prelude into every module that does not import it
explicitly. ghc-condensed has no such import (the ImplicitPrelude extension
is deleted and hard-coded off), so a module that relies on it finds none of
the Prelude's names in scope, and the fork reports the first of them with
`GHC-76037`.

```{.haskell example=implicit-prelude variant=before ghc=ok fork=fail:GHC-76037 run=yes}
module Main (main) where

main :: IO ()
main = print (length "abc")
```

The rewrite is an import of the Prelude that lists the names that the
module uses. A list, not a whole `import Prelude`: an import that brings
nothing into use is an error in ghc-condensed, and the list also says which
names a later edit may remove.

```{.haskell example=implicit-prelude variant=after ghc=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, length, print)

main :: IO ()
main = print (length "abc")
```

## Syntax uses the names in scope

ghc-condensed always applies RebindableSyntax: an integer literal means
`fromInteger` applied to an `Integer`, a fractional literal
`fromRational` applied to a `Rational`, a negation `negate`, and a `do`
block `(>>=)` and `(>>)`, each the function of that name that is in scope.
GHC uses the Prelude's functions whatever is in scope. So a module whose
explicit Prelude import lists only the names that its source spells out
is complete for GHC, but not for the fork, which reports each missing name
with `GHC-76037`.

```{.haskell example=literal-needs-frominteger variant=before ghc=ok fork=fail:GHC-76037 run=yes}
module Main (main) where

import Prelude (IO, Int, print, (+))

main :: IO ()
main = print (1 + 2 :: Int)
```

The rewrite adds the name to the import list. The fork's message suggests
it.

```{.haskell example=literal-needs-frominteger variant=after ghc=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (+))

main :: IO ()
main = print (1 + 2 :: Int)
```
