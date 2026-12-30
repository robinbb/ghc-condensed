---
title: Syntax and literals
summary: >-
  Arrow notation, datatype contexts, integers written with a decimal point
  and qualified string literals are gone, a literal must fit its type, an
  enumeration that is always empty is an error, and an operator has no
  one-sided space where an extension would read it as its own syntax. The
  spaces around a minus sign decide whether it negates or subtracts.
flags:
  - Arrows
  - DatatypeContexts
  - NumDecimals
  - QualifiedStrings
  - MultilineStrings
  - LexicalNegation
  - NegativeLiterals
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
  - GHC-83865
  - GHC-88747
  - GHC-46878
  - GHC-76037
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

Where nothing fixes the literal's type and `fromRational` is in scope, no
error comes. Under NumDecimals, `print 1e6` prints 1000000. Without it, the
literal takes the default type `Double`, and the output is 1000000.0. Look
at every literal with a decimal point or an exponent in a module that turned
the extension on.

```{.haskell .hidden example=defaulted-decimal fork=ok run=yes}
module Main (main) where

import Prelude (IO, fromRational, print)

main :: IO ()
main = print 1e6
```

```{.haskell .hidden example=defaulted-decimal variant=expected fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "1000000.0"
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

## Negation and subtraction

A minus sign is a negation in ghc-condensed when a space or an opening
bracket comes before it and neither a space nor a closing bracket comes
after it. Every other minus sign is the operator. GHC has the same rule
under LexicalNegation, which is off by default; otherwise it reads a minus
sign as a negation wherever nothing stands to its left. Five forms
therefore mean something else in the fork:

| Written so     | In GHC                  | In ghc-condensed                           |
| -------------- | ----------------------- | ------------------------------------------ |
| `f -1`, `f -x` | `f - 1`, a subtraction  | `f (-1)`, an application                   |
| `(- x)`        | `x` negated             | a section: the function that subtracts `x` |
| `y = - 5`      | the number -5           | a parse error                              |
| `-f x`         | `-(f x)`                | an error: `-` negates the function `f`     |
| `-x ^ 2`       | `-(x ^ 2)`              | an error: `-` now binds tighter            |

The first form is the commonest. Most often the result is a type error,
`GHC-83865`, since a number is not a function. Where a name or a bracket
follows the sign, as in `length s -n`, a module that does not import
`negate` gets `GHC-76037` instead, with the suggestion to import it. Where
a number stands to the left, as in `1 -(x / 2)`, the error is `GHC-39999`:
the number would have to be a function. The repair is the same for all
three, and `negate` stays out of the import list.

```{.haskell example=minus-argument variant=before ghc=ok staging-options="-XLexicalNegation" ghc-staged=fail:GHC-83865 fork=fail:GHC-83865 run=yes}
module Main (main) where

import Prelude (IO, Int, String, fromInteger, length, print, (-))

lastIndex :: String -> Int
lastIndex s = length s -1

main :: IO ()
main = print (lastIndex "abc")
```

The rewrite puts a space on both sides of an operator, or on neither.

```{.haskell example=minus-argument variant=after staging-options="-XLexicalNegation" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, String, fromInteger, length, print, (-))

lastIndex :: String -> Int
lastIndex s = length s - 1

main :: IO ()
main = print (lastIndex "abc")
```

In the other direction, a negation has no space after its sign. In brackets
the space makes a section, and the error is again one of types, or, as
here, one of scope: the module never imported the operator.

```{.haskell example=minus-section variant=before ghc=ok staging-options="-XLexicalNegation" ghc-staged=fail:GHC-88464 fork=fail:GHC-88464 run=yes}
module Main (main) where

import Prelude (IO, Int, abs, fromInteger, negate, print, (+))

distance :: Int -> Int -> Int
distance a b = abs (a + (- b))

main :: IO ()
main = print (distance 3 5)
```

```{.haskell example=minus-section variant=after staging-options="-XLexicalNegation" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, abs, fromInteger, negate, print, (+))

distance :: Int -> Int -> Int
distance a b = abs (a + (-b))

main :: IO ()
main = print (distance 3 5)
```

Without brackets there is nothing for the operator to subtract from, and
the minus sign is a parse error.

```{.haskell example=minus-apart variant=before ghc=ok staging-options="-XLexicalNegation" ghc-staged=fail:GHC-58481 fork=fail:GHC-58481 run=yes}
module Main (main) where

import Prelude (IO, Int, print)

lowest :: Int
lowest = - 5

main :: IO ()
main = print lowest
```

```{.haskell example=minus-apart variant=after staging-options="-XLexicalNegation" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print)

lowest :: Int
lowest = -5

main :: IO ()
main = print lowest
```

### A negated function call

In GHC, `-log x` negates the result of the call. In the fork the sign takes
only the name after it, so the program would negate the function `log` and
apply the result to `x`. The error is `GHC-39999`: a function type has no
`Num` instance. The message speaks of a "syntactic negation" and suggests a
missing argument, but the fault is the missing brackets. This is a common
form in numeric code.

```{.haskell example=negated-call variant=before ghc=ok staging-options="-XLexicalNegation" ghc-staged=fail:GHC-39999 fork=fail:GHC-39999 run=yes}
module Main (main) where

import Prelude (Double, IO, fromInteger, log, negate, print, (/), (+))

score :: Double -> Double
score x = -log x / 2 + 1

main :: IO ()
main = print (score 4)
```

The rewrite puts the call in brackets, with whatever multiplies or divides
it.

```{.haskell example=negated-call variant=after staging-options="-XLexicalNegation" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (Double, IO, fromInteger, log, negate, print, (/), (+))

score :: Double -> Double
score x = -(log x / 2) + 1

main :: IO ()
main = print (score 4)
```

A module that does not import `negate` gets `GHC-76037` first. Here the
negation is meant, so `negate` joins the import list, and the brackets are
needed as well.

### A negation before a tighter operator

In GHC a negation binds as loosely as a subtraction, so `-t ^ 2` negates
the square. In the fork it binds tighter than every operator, which would
square the negated number and change the result without a word. The fork
therefore rejects a negation that begins the left operand of an operator
tighter than `+` and `-`, with `GHC-88747`, or with `GHC-46878` in a
section such as `(-x ^)`. The operators `*` and `/` are exempt; [the next
part](#a-negated-product-or-quotient) treats them. In ``-x * y `mod` z`` the
fork still sees the negation before `mod`.

```{.haskell example=negation-before-power variant=before ghc=ok staging-options="-XLexicalNegation" fork=fail:GHC-88747 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, negate, print, (+), (^))

height :: Int -> Int
height t = -t ^ 2 + 100

main :: IO ()
main = print (height 3)
```

Brackets say which of the two is meant. To keep what the program did, open
them after the sign and close them before the next operator that binds no
tighter than `+`, or at the end of the expression if there is none.

```{.haskell example=negation-before-power variant=after staging-options="-XLexicalNegation" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, negate, print, (+), (^))

height :: Int -> Int
height t = -(t ^ 2) + 100

main :: IO ()
main = print (height 3)
```

The same goes for ``-x `div` y`` and ``-x `mod` y``, whose two readings
round differently, and for an operator that takes an element out of a
structure, such as `!`. There the brackets hold more than the operand of
`!`, since the quotient binds tighter than `+` too.

```{.haskell example=negated-element variant=before ghc=ok staging-options="-XLexicalNegation" ghc-staged=fail:GHC-39999 fork=fail:GHC-88747 run=yes}
module Main (main) where

import Data.Array (Array, listArray, (!))
import Prelude (Double, IO, Int, fromInteger, negate, print, (/), (+))

offset :: Array Int Double -> Double
offset r = -r!1 / r!0 + 1

main :: IO ()
main = print (offset (listArray (0, 1) [4, 3]))
```

```{.haskell example=negated-element variant=after staging-options="-XLexicalNegation" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.Array (Array, listArray, (!))
import Prelude (Double, IO, Int, fromInteger, negate, print, (/), (+))

offset :: Array Int Double -> Double
offset r = -(r!1 / r!0) + 1

main :: IO ()
main = print (offset (listArray (0, 1) [4, 3]))
```

The fork accepts `-(r!1) / r!0` as well, but that negates the element and
not the quotient, which is a change for some types, as the next part shows.

### A negated product or quotient

The fork reports nothing for a negation before `*` or `/`. It negates the
first operand, where GHC negates the result. For `Int`, `Integer`,
`Rational`, `Float` and `Double` the two are the same. For two groups of
types they are not, and neither compiler says so:

- **The types of Data.Fixed**, and `NominalDiffTime` and `DiffTime` of the
  time package, which are built on them. Their products and quotients are
  rounded down, so the result differs in its last decimal.
- **`Complex`**. A zero part of the result can have the other sign, and
  functions such as `phase`, `sqrt` and `log` then give an answer on the
  other side of their cut.

A numeric type that a package defines can behave in either way. In a type of
expressions, whose `negate` builds a node of a tree, the node moves.

This program compiles with both compilers. GHC's prints -0.33 and
-3.141592653589793, and the fork's prints -0.34 and 3.141592653589793.

```{.haskell example=negated-quotient variant=before ghc=ok staging-options="-XLexicalNegation" ghc-staged=ok fork=ok}
module Main (main) where

import Data.Complex (Complex ((:+)), phase)
import Data.Fixed (Centi)
import Prelude (Double, IO, fromInteger, negate, print, (/), (>>))

refund :: Centi -> Centi
refund price = -price / 3

direction :: Complex Double -> Double
direction z = phase (-z / 2)

main :: IO ()
main = do
  print (refund 1)
  print (direction (3 :+ 0))
```

The rewrite puts the whole product or quotient in brackets.

```{.haskell example=negated-quotient variant=after staging-options="-XLexicalNegation" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.Complex (Complex ((:+)), phase)
import Data.Fixed (Centi)
import Prelude (Double, IO, fromInteger, negate, print, (/), (>>))

refund :: Centi -> Centi
refund price = -(price / 3)

direction :: Complex Double -> Double
direction z = phase (-(z / 2))

main :: IO ()
main = do
  print (refund 1)
  print (direction (3 :+ 0))
```

```{.haskell .hidden example=negated-quotient variant=expected staging-options="-XLexicalNegation" fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn, (>>))

main :: IO ()
main = do
  putStrLn "-0.33"
  putStrLn "-3.141592653589793"
```

```{.haskell .hidden example=negated-quotient-unbracketed fork=ok run=yes}
module Main (main) where

import Data.Complex (Complex ((:+)), phase)
import Data.Fixed (Centi)
import Prelude (Double, IO, fromInteger, negate, print, (/), (>>))

refund :: Centi -> Centi
refund price = -price / 3

direction :: Complex Double -> Double
direction z = phase (-z / 2)

main :: IO ()
main = do
  print (refund 1)
  print (direction (3 :+ 0))
```

```{.haskell .hidden example=negated-quotient-unbracketed variant=expected fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn, (>>))

main :: IO ()
main = do
  putStrLn "-0.34"
  putStrLn "3.141592653589793"
```

No compiler finds these places, so search for them before the port. Look at
each negation before `*` or `/` in a function whose signature names one of
these types, and in an overloaded function, which a caller can use at one
of them unless its constraints include `Integral` or `RealFloat`. The
brackets are right for every type, so where the type is in doubt, add them.

### Negative literals

A number with its minus sign is one literal in the fork: `-5` is
`fromInteger (-5)`, where GHC negates `fromInteger 5`. A module whose only
negations are such literals does not use `negate`, and an import list that
names it is reported, `GHC-38856`. A negative zero is the exception: `-0.0`
still calls `negate`.

Some results change without a report. A type whose `fromRational` rounds
down now rounds the negative number: `-38.001 :: Centi`, from Data.Fixed,
is -38.01 in the fork and -38.00 in GHC. Look for negative literals of
Data.Fixed's types that have more decimals than the type holds, and write
the rounded value.

At `Complex`, the imaginary part of a negative literal is 0 in the fork and
-0 in GHC, so `phase` of the literal is π in the fork and -π in GHC.

```{.haskell example=negative-complex-literal variant=before ghc=ok staging-options="-XLexicalNegation" ghc-staged=ok fork=ok}
module Main (main) where

import Data.Complex (Complex, phase)
import Prelude (Double, IO, fromInteger, print)

start :: Complex Double
start = -2

main :: IO ()
main = print (phase start)
```

The rewrite calls `negate`.

```{.haskell example=negative-complex-literal variant=after staging-options="-XLexicalNegation" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.Complex (Complex, phase)
import Prelude (Double, IO, fromInteger, negate, print)

start :: Complex Double
start = negate 2

main :: IO ()
main = print (phase start)
```

```{.haskell .hidden example=negative-complex-literal variant=expected staging-options="-XLexicalNegation" fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "-3.141592653589793"
```

```{.haskell .hidden example=negative-complex-literal-kept fork=ok run=yes}
module Main (main) where

import Data.Complex (Complex, phase)
import Prelude (Double, IO, fromInteger, print)

start :: Complex Double
start = -2

main :: IO ()
main = print (phase start)
```

```{.haskell .hidden example=negative-complex-literal-kept variant=expected fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "3.141592653589793"
```

A type of a package's own can tell the two apart as well. Where
`fromInteger` builds a node `Lit` and `negate` a node `Neg`, `-5` is
`Lit (-5)` in the fork and `Neg (Lit 5)` in GHC. The same rewrite keeps the
old tree, if the program depends on it.

```{.haskell .hidden example=negative-symbolic-literal fork=ok run=yes}
module Main (main) where

import Prelude
  ( IO, Integer, Num (abs, fromInteger, negate, signum, (*), (+)), Show
  , error, print, (>>)
  )

data Expr = Lit Integer | Neg Expr | Expr :+: Expr | Expr :*: Expr
  deriving Show

instance Num Expr where
  fromInteger = Lit
  negate = Neg
  (+) = (:+:)
  (*) = (:*:)
  abs _ = error "abs"
  signum _ = error "signum"

product2 :: Expr -> Expr
product2 x = -x * 2

main :: IO ()
main = do
  print (-5 :: Expr)
  print (product2 (Lit 7))
```

```{.haskell .hidden example=negative-symbolic-literal variant=expected fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn, (>>))

main :: IO ()
main = do
  putStrLn "Lit (-5)"
  putStrLn "Neg (Lit 7) :*: Lit 2"
```


### Staging with GHC

GHC's `-XLexicalNegation` gives the minus sign the fork's meaning, with the
fork's codes for the first four forms and the same negative literals. It
does not report the fifth: under the option GHC accepts `-t ^ 2` and
squares the negated number. Find these before you turn the option on, by
searching for a minus sign before `^`, `^^`, `**`, `div`, `mod`, `quot`,
`rem` and the operators that the package defines or imports with a
precedence above 6, or leave them for the fork to find. Before `!` GHC does
report it, as `GHC-39999`, since an array cannot be negated.

The option also changes the products, quotients and literals of Data.Fixed's
types and of `Complex` as the fork does, and as silently. A test of the
program's output that passes with GHC and fails under the option points to
one of them.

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
