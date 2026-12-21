---
title: Imports and exports
summary: >-
  The Prelude is never imported implicitly, and literals, negation,
  literal patterns and do blocks use the names in scope; each module lists
  what it takes from the Prelude, including the names that its syntax
  needs.
flags:
  - ImplicitPrelude
  - RebindableSyntax
codes:
  - GHC-76037
---

The renamer resolves each name in a module against what the module
defines and imports. ghc-condensed changes what is in scope and which
names a piece of syntax uses, so a ported module imports every name that
it uses, including some that its source never spells out. These errors
come from the renamer, so they are among the first that a port meets
([The porting loop](../porting.md)).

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

ghc-condensed always applies RebindableSyntax: a piece of syntax that GHC
desugars into a call of a Prelude function calls instead the function of
that name that is in scope. GHC calls the Prelude's function whatever is in
scope. So a module whose explicit Prelude import lists only the names that
its source spells out is complete for GHC, but not for the fork, which
reports each missing name with `GHC-76037`, at the syntax that needs it.

| Syntax                                                          | Names it needs in scope  |
| --------------------------------------------------------------- | ------------------------ |
| An integer literal, in an expression or a pattern (`3`)         | `fromInteger`            |
| A fractional literal in an expression (`1.5`)                   | `fromRational`           |
| A negation or a negative literal (`-x`, `-1`, a pattern `(-1)`) | `negate`                 |
| A numeric literal in a pattern (`0`)                            | `(==)`, beside the above |
| A bind statement in a `do` block (`x <- e`)                     | `(>>=)`                  |
| A bind statement whose pattern can fail (`Just x <- e`)         | `fail`, beside `(>>=)`   |
| Any other statement of a `do` block but the last or a `let`     | `(>>)`                   |

A `let` statement, a string literal or a string pattern, an arithmetic
sequence (`[1 .. n]`) and a list comprehension need no name beyond those
that they spell out, and neither does an `if`, unless the module brings a
function named `ifThenElse` into scope, which the `if` then calls. The
overloaded syntaxes behave like the table's: under OverloadedStrings, for
instance, a string literal needs `fromString` in scope.

### Literals

An integer literal is `fromInteger` applied to the literal's value, so
each one is reported until `fromInteger` is imported.

```{.haskell example=literal-needs-frominteger variant=before ghc=ok fork=fail:GHC-76037 run=yes}
module Main (main) where

import Prelude (IO, Int, print, (+))

main :: IO ()
main = print (1 + 2 :: Int)
```

The rewrite adds the name to the import list, as the fork's message
suggests.

```{.haskell example=literal-needs-frominteger variant=after ghc=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (+))

main :: IO ()
main = print (1 + 2 :: Int)
```

A numeric literal in a pattern is compared with the argument by `(==)`,
so a function that matches a literal needs `(==)` too, even when the
module never compares anything itself.

```{.haskell example=literal-pattern-needs-eq variant=before ghc=ok fork=fail:GHC-76037 run=yes}
module Main (main) where

import Prelude (Bool (False, True), IO, Int, fromInteger, print)

isZero :: Int -> Bool
isZero 0 = True
isZero _ = False

main :: IO ()
main = print (isZero 0)
```

```{.haskell example=literal-pattern-needs-eq variant=after ghc=ok fork=ok run=yes}
module Main (main) where

import Prelude (Bool (False, True), IO, Int, fromInteger, print, (==))

isZero :: Int -> Bool
isZero 0 = True
isZero _ = False

main :: IO ()
main = print (isZero 0)
```

### `do` blocks

A `do` block is a chain of `(>>=)` and `(>>)`: a bind statement needs
`(>>=)`, and any other statement but the last or a `let` needs `(>>)`.

```{.haskell example=do-needs-then variant=before ghc=ok fork=fail:GHC-76037 run=yes}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = do
  putStrLn "one"
  putStrLn "two"
```

```{.haskell example=do-needs-then variant=after ghc=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn, (>>))

main :: IO ()
main = do
  putStrLn "one"
  putStrLn "two"
```

A bind statement whose pattern can fail calls `fail` when the value does
not match, so it needs `fail` beside `(>>=)`. A pattern that cannot fail,
such as a variable or a tuple, needs no `fail`.

```{.haskell example=do-pattern-needs-fail variant=before ghc=ok fork=fail:GHC-76037 run=yes}
module Main (main) where

import Prelude (IO, Int, Maybe (Just), fromInteger, print, pure, (>>=))

main :: IO ()
main = do
  Just n <- pure (Just (3 :: Int))
  print n
```

```{.haskell example=do-pattern-needs-fail variant=after ghc=ok fork=ok run=yes}
module Main (main) where

import Prelude
  ( IO, Int, Maybe (Just), fail, fromInteger, print, pure, (>>=)
  )

main :: IO ()
main = do
  Just n <- pure (Just (3 :: Int))
  print n
```

### Names that GHC calls unused

GHC does not use these names, so with `-Wunused-imports` it reports each
of them as a redundant import. The warning is harmless, and the name must
stay: ghc-condensed needs it.
