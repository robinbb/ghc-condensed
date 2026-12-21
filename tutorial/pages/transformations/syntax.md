---
title: Syntax and literals
summary: >-
  Arrow notation, datatype contexts, integers written with a decimal point
  and qualified string literals are gone, a literal must fit its type, an
  enumeration that is always empty is an error, and an operator has no
  one-sided space where an extension would read it as its own syntax.
flags:
  - Arrows
  - DatatypeContexts
  - NumDecimals
  - QualifiedStrings
  - MultilineStrings
  - -Woverflowed-literals
  - -Wempty-enumerations
  - -Woperator-whitespace-ext-conflict
codes:
  - GHC-46537
  - GHC-58481
  - GHC-87429
  - GHC-39999
  - GHC-88464
  - GHC-47082
  - GHC-97441
  - GHC-10190
---

Four extensions of the syntax are deleted here, and a program that uses one
is rewritten in ordinary Haskell. None of them is on in GHC2021 or GHC2024,
so a program that uses one names it in a pragma, a Cabal file or an option,
except for datatype contexts, which the two oldest editions turn on.
ghc-condensed reports the pragma, `GHC-46537`; with the pragma gone, it
reports the syntax. The other sections are about literals and operators that
GHC accepts with a warning, or with none.

## Arrow notation

Arrows adds `proc` expressions, their commands (`f -< x`) and their own
`do`, `if` and `case`. ghc-condensed deletes the extension, and an arrow
program uses the combinators of Control.Arrow.

```{.haskell example=arrow-notation variant=before ghc=ok staging-options="-XNoArrows" ghc-staged=ok fork=fail:GHC-46537 run=yes}
{-# LANGUAGE Arrows #-}
module Main (main) where

import Control.Arrow (Arrow, arr, first, returnA, (>>>))
import Prelude (IO, Int, fromInteger, print, (+), (*))

both :: Arrow a => a Int Int -> a Int Int -> a Int Int
both f g = proc x -> do
  y <- f -< x
  z <- g -< x
  returnA -< y + z

main :: IO ()
main = print (both (* 2) (+ 1) 10)
```

Without the pragma, the `proc` expression is a parse error in both
compilers.

```{.haskell example=arrow-notation variant=halfway staging-options="-XNoArrows" ghc-staged=fail:GHC-58481 fork=fail:GHC-58481}
module Main (main) where

import Control.Arrow (Arrow, arr, first, returnA, (>>>))
import Prelude (IO, Int, fromInteger, print, (+), (*))

both :: Arrow a => a Int Int -> a Int Int -> a Int Int
both f g = proc x -> do
  y <- f -< x
  z <- g -< x
  returnA -< y + z

main :: IO ()
main = print (both (* 2) (+ 1) 10)
```

The rewrite says how the value flows. Here both arrows take the same input,
`f &&& g`, and `arr` adds the two results.

```{.haskell example=arrow-notation variant=after staging-options="-XNoArrows" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Control.Arrow (Arrow, arr, (&&&), (>>>))
import Prelude (IO, Int, fromInteger, print, (*), (+))

both :: Arrow a => a Int Int -> a Int Int -> a Int Int
both f g = (f &&& g) >>> arr (\(y, z) -> y + z)

main :: IO ()
main = print (both (* 2) (+ 1) 10)
```

Most `proc` blocks are made of a few shapes:

| In a `proc x ->` block                            | With combinators                                    |
| ------------------------------------------------- | --------------------------------------------------- |
| `f -< e`, where `e` mentions `x`                  | `arr (\x -> e) >>> f`                               |
| `y <- f -< x`, with `x` needed later as well      | `returnA &&& f`, whose result is the pair `(x, y)`  |
| `y <- f -< x` and `z <- g -< x`                   | `f &&& g`, whose result is the pair `(y, z)`        |
| `returnA -< e` as the last command                | `arr (\(x, y) -> e)` after the pairs                |
| `if` or `case` between commands                   | `arr` into an `Either`, then ArrowChoice's methods    |

A block with many variables passes a nested tuple of those still needed from
step to step. When the arrow is an ordinary function, or a type that also
has a `Monad` instance for its results, writing the program without arrows
is often shorter.

### Staging with GHC

Arrows is in no edition, so deleting the pragma makes GHC reject the
notation with the fork's code, `GHC-58481`. `-XNoArrows` serves against an
`-X` option of a build tool.

## Datatype contexts

`data Ord a => Range a = ..` puts a context on a data declaration. The
context gives a match on the constructor nothing: it only makes every
construction and match ask for `Ord a` too. GHC accepts it under
DatatypeContexts, which the Haskell98 and Haskell2010 editions turn on, and
calls the extension deprecated. ghc-condensed deletes it.

```{.haskell example=datatype-context variant=before ghc=ok staging-options="-XNoDatatypeContexts" ghc-staged=ok fork=fail:GHC-46537 run=yes}
{-# LANGUAGE DatatypeContexts #-}
module Main (main) where

import Prelude (IO, Int, Ord, fromInteger, max, print)

data Ord a => Range a = Range a a

top :: Ord a => Range a -> a
top (Range a b) = max a b

main :: IO ()
main = print (top (Range 3 (5 :: Int)))
```

Without the pragma, the declaration is rejected with `GHC-87429` in both
compilers.

```{.haskell example=datatype-context variant=halfway staging-options="-XNoDatatypeContexts" ghc-staged=fail:GHC-87429 fork=fail:GHC-87429}
module Main (main) where

import Prelude (IO, Int, Ord, fromInteger, max, print)

data Ord a => Range a = Range a a

top :: Ord a => Range a -> a
top (Range a b) = max a b

main :: IO ()
main = print (top (Range 3 (5 :: Int)))
```

The rewrite deletes the context. The functions that compare values keep
their own constraints, and no function needs a new one.

```{.haskell example=datatype-context variant=after staging-options="-XNoDatatypeContexts" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, Ord, fromInteger, max, print)

data Range a = Range a a

top :: Ord a => Range a -> a
top (Range a b) = max a b

main :: IO ()
main = print (top (Range 3 (5 :: Int)))
```

If every value of the type should carry the instance, so that a match
supplies it, move the constraint into the constructor:
`data Range a = Ord a => Range a a`. That is a different type: its
constructor stores the instance, and a match on it brings `Ord a` into
scope.

### Staging with GHC

GHC's `-XNoDatatypeContexts` turns the contexts off for a module of the two
oldest editions, and GHC then rejects them with the fork's code. A pragma
overrides the option, so delete the extension's name first.

## Integers with a decimal point or an exponent

Under NumDecimals, a literal such as `1.5e3`, whose value is whole, may have
an integral type. ghc-condensed deletes the extension: a literal with a
decimal point or an exponent is always fractional.

```{.haskell example=integral-decimal variant=before ghc=ok staging-options="-XNoNumDecimals" ghc-staged=ok fork=fail:GHC-46537 run=yes}
{-# LANGUAGE NumDecimals #-}
module Main (main) where

import Prelude (IO, Int, fromInteger, fromRational, print)

limit :: Int
limit = 1.5e3

main :: IO ()
main = print limit
```

Once the pragma is gone and `fromRational` is in scope, as a fractional
literal needs, `Int` has no `Fractional` instance.

```{.haskell example=integral-decimal variant=halfway staging-options="-XNoNumDecimals" ghc-staged=fail:GHC-39999 fork=fail:GHC-39999}
module Main (main) where

import Prelude (IO, Int, fromInteger, fromRational, print)

limit :: Int
limit = 1.5e3

main :: IO ()
main = print limit
```

Before `fromRational` is in scope, ghc-condensed reports that name instead,
`GHC-76037`. Do not import it for a literal that should be an integer. The
rewrite writes the digits out; underscores keep a long literal readable,
`1_000_000` for `1e6`.

```{.haskell example=integral-decimal variant=after staging-options="-XNoNumDecimals" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print)

limit :: Int
limit = 1500

main :: IO ()
main = print limit
```

### Staging with GHC

NumDecimals is in no edition, so deleting the pragma makes GHC reject the
literal as the fork does. `-XNoNumDecimals` serves against an `-X` option of
a build tool.

## Qualified string literals

Under QualifiedStrings, `Name."alice"` calls the `fromString` of the module
`Name`. ghc-condensed deletes the extension.

```{.haskell example=qualified-string variant=before ghc=ok staging-options="-XNoQualifiedStrings" ghc-staged=ok fork=fail:GHC-46537 run=yes}
module Name (Name, fromString, size) where

import Prelude (Int, String, length)

newtype Name = Name String

fromString :: String -> Name
fromString s = Name s

size :: Name -> Int
size (Name s) = length s
```

```{.haskell example=qualified-string variant=before ghc=ok staging-options="-XNoQualifiedStrings" ghc-staged=ok fork=fail:GHC-46537 run=yes}
{-# LANGUAGE QualifiedStrings #-}
module Main (main) where

import qualified Name
import Prelude (IO, print)

main :: IO ()
main = print (Name.size Name."alice")
```

Without the pragma, the text is the constructor `Name`, the operator `.` and
a string. GHC reports a constructor that is not in scope. ghc-condensed
reports the operator first, for a reason that the section "Operators with a
space on one side" below explains.

```{.haskell example=qualified-string variant=halfway staging-options="-XNoQualifiedStrings" ghc-staged=fail:GHC-88464 fork=fail:GHC-47082}
module Name (Name, fromString, size) where

import Prelude (Int, String, length)

newtype Name = Name String

fromString :: String -> Name
fromString s = Name s

size :: Name -> Int
size (Name s) = length s
```

```{.haskell example=qualified-string variant=halfway staging-options="-XNoQualifiedStrings" ghc-staged=fail:GHC-88464 fork=fail:GHC-47082}
module Main (main) where

import qualified Name
import Prelude (IO, print)

main :: IO ()
main = print (Name.size Name."alice")
```

The rewrite writes the call.

```{.haskell example=qualified-string variant=after staging-options="-XNoQualifiedStrings" ghc-staged=ok fork=ok run=yes}
module Name (Name, fromString, size) where

import Prelude (Int, String, length)

newtype Name = Name String

fromString :: String -> Name
fromString s = Name s

size :: Name -> Int
size (Name s) = length s
```

```{.haskell example=qualified-string variant=after staging-options="-XNoQualifiedStrings" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import qualified Name
import Prelude (IO, print)

main :: IO ()
main = print (Name.size (Name.fromString "alice"))
```

### Staging with GHC

QualifiedStrings is in no edition, so deleting the pragma makes GHC reject
the literal, with another code than the fork's. `-XNoQualifiedStrings`
serves against an `-X` option of a build tool.

## String literals over several lines

MultilineStrings is the one extension of this chapter that ghc-condensed
turns on for good: `"""` always starts a string that may span lines. A
program that uses such strings only deletes the pragma.

```{.haskell example=multiline-string variant=before ghc=ok staging-options="-XMultilineStrings" ghc-staged=ok fork=fail:GHC-46537 run=yes}
{-# LANGUAGE MultilineStrings #-}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn """
  usage:
    tool FILE
  """
```

```{.haskell example=multiline-string variant=after staging-options="-XMultilineStrings" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn """
  usage:
    tool FILE
  """
```

No program that GHC accepts without the extension changes its meaning, since
`"""` was an empty string applied to another string, which is a type error.

### Staging with GHC

GHC's `-XMultilineStrings` turns the extension on everywhere, as the *after*
variant shows.

## Literals that do not fit their type

GHC compiles a literal that is too large for its type and wraps the value
around, with a warning that is on by default (`-Woverflowed-literals`).
ghc-condensed makes it an error, `GHC-97441`, in patterns as in expressions.

```{.haskell example=overflowed-literal variant=before ghc=ok staging-options="-Werror=overflowed-literals" ghc-staged=fail:GHC-97441 fork=fail:GHC-97441 run=yes}
module Main (main) where

import Data.Word (Word8)
import Prelude (IO, fromInteger, print)

main :: IO ()
main = print (300 :: Word8)
```

The rewrite that keeps the program's behaviour writes the value that the
program really used, 300 less 256.

```{.haskell example=overflowed-literal variant=after staging-options="-Werror=overflowed-literals" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.Word (Word8)
import Prelude (IO, fromInteger, print)

main :: IO ()
main = print (44 :: Word8)
```

A literal that overflows is usually a mistake in the program, though. Look
at what the number was for before you write the wrapped value: the intended
rewrite may be `maxBound`, a larger type or another number, and any of these
is a repair of the program, made in a commit of its own. A negative literal
is checked with its sign, so `-128 :: Int8` is accepted.

### Staging with GHC

GHC's `-Werror=overflowed-literals` makes its warning an error with the
fork's code, `GHC-97441`.

## Enumerations that are always empty

An enumeration whose bounds are literals and run the wrong way is empty. GHC
warns about it by default (`-Wempty-enumerations`), and ghc-condensed makes
it an error, `GHC-10190`.

```{.haskell example=empty-enumeration variant=before ghc=ok staging-options="-Werror=empty-enumerations" ghc-staged=fail:GHC-10190 fork=fail:GHC-10190 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print)

main :: IO ()
main = print ([5 .. 1] :: [Int])
```

The rewrite writes the empty list, which needs a type where nothing else
gives one.

```{.haskell example=empty-enumeration variant=after staging-options="-Werror=empty-enumerations" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, print)

main :: IO ()
main = print ([] :: [Int])
```

As with an overflowed literal, the program probably meant something else.
`[5, 4 .. 1]` counts down, and is accepted; writing it changes what the
program does. An enumeration with a bound that is not a literal is not
checked.

### Staging with GHC

GHC's `-Werror=empty-enumerations` makes its warning an error with the
fork's code, `GHC-10190`.

## Operators with a space on one side

Several extensions give an operator a second meaning that depends on the
spaces around it: `$x` is a splice under TemplateHaskell, and `r.x` a field
selection under OverloadedRecordDot. Without the extension, GHC reads the
ordinary operator, and warns about `$x` by default
(`-Woperator-whitespace-ext-conflict`). ghc-condensed makes it an error,
`GHC-47082`.

```{.haskell example=prefix-dollar variant=before ghc=ok staging-options="-Werror=operator-whitespace-ext-conflict" ghc-staged=fail:GHC-47082 fork=fail:GHC-47082 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, ($))

n :: Int
n = 4

main :: IO ()
main = print $n
```

The rewrite puts a space on both sides of the operator.

```{.haskell example=prefix-dollar variant=after staging-options="-Werror=operator-whitespace-ext-conflict" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, ($))

n :: Int
n = 4

main :: IO ()
main = print $ n
```

These are the operators that it concerns, each in a module that does not
have the extension:

| Written so  | Would mean, under the extension                              |
| ----------- | ------------------------------------------------------------ |
| `$x`, `$$x` | a splice, under TemplateHaskell                              |
| `%x`        | a multiplicity or a modifier, under LinearTypes or Modifiers |
| `(.x)`      | a selector section, under OverloadedRecordDot                |
| `f.g`       | a field selection, under OverloadedRecordDot                 |

### Composition without spaces

The last two rows are the fork's own. A program that composes functions
without spaces meets them, and GHC has no warning for it.

```{.haskell example=tight-composition variant=before ghc=ok staging-options="-Werror=operator-whitespace-ext-conflict" ghc-staged=ok fork=fail:GHC-47082 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, negate, print, (.))

twice :: Int -> Int
twice = negate.negate

main :: IO ()
main = print (twice 4)
```

```{.haskell example=tight-composition variant=after staging-options="-Werror=operator-whitespace-ext-conflict" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, negate, print, (.))

twice :: Int -> Int
twice = negate . negate

main :: IO ()
main = print (twice 4)
```

A qualified name, `Map.insert`, is not a composition and stays as it is.
ghc-condensed reports every such operator of a module at once.

### Staging with GHC

GHC's `-Werror=operator-whitespace-ext-conflict` makes its warning an error
with the fork's code, `GHC-47082`, for `$`, `$$` and `%`. No option of GHC
reports a composition without spaces, as the last *before* variant's caption
shows; that remains for the fork to find.
