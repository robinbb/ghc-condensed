---
title: Optimisation pragmas
summary: >-
  A pragma that the compiler cannot act on is an error: a rewrite rule that
  may never fire, a specialisation that serves nothing, an UNPACK or a
  strictness flag on a field that cannot take it.
flags:
  - -Winline-rule-shadowing
  - -Wrule-lhs-equalities
  - -Wuseless-specialisations
  - -Wdeprecated-pragmas
  - -Wunusable-unpack-pragmas
  - -Wredundant-strictness-flags
codes:
  - GHC-95396
  - GHC-87502
  - GHC-53522
  - GHC-38524
  - GHC-73026
  - GHC-40091
  - GHC-55666
  - GHC-71444
---

A pragma for the optimiser changes how fast a program runs, not what it
computes. GHC ignores one that it cannot act on, usually with a warning;
ghc-condensed makes it an error. So the rewrite is a choice: delete the
pragma, which keeps the program as it was, or repair it, which may make the
program do for the first time what its author wanted. Measure before you
prefer the repair.

The errors come from different phases. A SPECIALISE pragma with several
types stops the parser, fields and rules with equalities stop the
typechecker, and the others come last, from the desugarer.

## Rules that may never fire

A rewrite rule matches the text of a call, so it needs the call to be still
there. If a function on the rule's left-hand side can be inlined first, the
rule may never fire. GHC warns by default (`-Winline-rule-shadowing`), and
ghc-condensed makes it an error, `GHC-95396`.

```{.haskell example=rule-inlined-first variant=before ghc=ok staging-options="-Werror=inline-rule-shadowing" ghc-staged=fail:GHC-95396 fork=fail:GHC-95396 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (*), (+))

double :: Int -> Int
double n = n * 2

add2 :: Int -> Int
add2 n = n + 2

{-# RULES "double/add2" forall n. double (add2 n) = double n + 4 #-}

main :: IO ()
main = print (double (add2 3))
```

The repair keeps every function of the left-hand side from being inlined
until a late phase. `NOINLINE [1]` says: not before phase 1. The rule can
then fire in the phases before it.

```{.haskell example=rule-inlined-first variant=after staging-options="-Werror=inline-rule-shadowing" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (*), (+))

double :: Int -> Int
double n = n * 2
{-# NOINLINE [1] double #-}

add2 :: Int -> Int
add2 n = n + 2
{-# NOINLINE [1] add2 #-}

{-# RULES "double/add2" forall n. double (add2 n) = double n + 4 #-}

main :: IO ()
main = print (double (add2 3))
```

A rule for a function of another package cannot be repaired this way, since
its pragma is not yours to change. Delete the rule, or give the function a
name of your own, with the pragma, and write the rule for that.

### A competing rule

A class method has a rule of its own, which replaces the method by the
instance's definition as soon as the type is known. It competes with any
rule that names the method on its left-hand side, `GHC-87502`. Here the
method is `(+)`.

```{.haskell example=rule-on-method variant=before ghc=ok staging-options="-Werror=inline-rule-shadowing" ghc-staged=fail:GHC-87502 fork=fail:GHC-87502 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (*), (+))

double :: Int -> Int
double n = n * 2
{-# NOINLINE [1] double #-}

{-# RULES "double/plus" forall a b. double (a + b) = double a + double b #-}

main :: IO ()
main = print (double (1 + 2))
```

The rewrite deletes the rule, and with it the `NOINLINE` that served only
the rule.

```{.haskell example=rule-on-method variant=after staging-options="-Werror=inline-rule-shadowing" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (*), (+))

double :: Int -> Int
double n = n * 2

main :: IO ()
main = print (double (1 + 2))
```

A literal on the left-hand side has the same fault, since it stands for a
call of `fromInteger`, a method.

### Staging with GHC

GHC's `-Werror=inline-rule-shadowing` makes both warnings errors with the
fork's codes, `GHC-95396` and `GHC-87502`. No optimisation level is needed.

## Rules that need equalities

Some rules hold only when two types are equal, and nothing on the left-hand
side proves that they are. In the example, the rule means `joinWith` at
lists, but its left-hand side only says that the element type of `c` is a
list. GHC drops such a rule with a warning that is on by default
(`-Wrule-lhs-equalities`).

```{.haskell example=rule-equality variant=before ghc=ok staging-options="-XTypeFamilies -Werror=rule-lhs-equalities" ghc-staged=fail:GHC-53522 fork=fail:GHC-46537 run=yes}
{-# LANGUAGE TypeFamilies #-}
module Main (main) where

import Data.List (intercalate, intersperse)
import Prelude (IO, Monoid (mconcat), putStrLn, (.))

type family Item c

type instance Item [a] = a

class Items c where
  items :: c -> [Item c]

instance Items [a] where
  items xs = xs

joinWith :: (Items c, Monoid (Item c)) => Item c -> c -> Item c
joinWith x c = mconcat (intersperse x (items c))
{-# NOINLINE [0] joinWith #-}

{-# RULES "joinWith/list" forall x. joinWith x = intercalate x . items #-}

main :: IO ()
main = putStrLn (joinWith ", " ["a", "b"])
```

ghc-condensed always has type families, so the pragma goes first ([The
porting loop](../porting.md)). It then makes the rule an error, `GHC-53522`.

```{.haskell example=rule-equality variant=halfway staging-options="-XTypeFamilies -Werror=rule-lhs-equalities" ghc-staged=fail:GHC-53522 fork=fail:GHC-53522}
module Main (main) where

import Data.List (intercalate, intersperse)
import Prelude (IO, Monoid (mconcat), putStrLn, (.))

type family Item c

type instance Item [a] = a

class Items c where
  items :: c -> [Item c]

instance Items [a] where
  items xs = xs

joinWith :: (Items c, Monoid (Item c)) => Item c -> c -> Item c
joinWith x c = mconcat (intersperse x (items c))
{-# NOINLINE [0] joinWith #-}

{-# RULES "joinWith/list" forall x. joinWith x = intercalate x . items #-}

main :: IO ()
main = putStrLn (joinWith ", " ["a", "b"])
```

Since GHC dropped the rule, deleting it changes nothing. The `NOINLINE`
pragma and the import that served only the rule go too.

```{.haskell example=rule-equality variant=after staging-options="-XTypeFamilies -Werror=rule-lhs-equalities" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.List (intersperse)
import Prelude (IO, Monoid (mconcat), putStrLn)

type family Item c

type instance Item [a] = a

class Items c where
  items :: c -> [Item c]

instance Items [a] where
  items xs = xs

joinWith :: (Items c, Monoid (Item c)) => Item c -> c -> Item c
joinWith x c = mconcat (intersperse x (items c))

main :: IO ()
main = putStrLn (joinWith ", " ["a", "b"])
```

### Staging with GHC

GHC's `-Werror=rule-lhs-equalities` makes its warning an error with the
fork's code, `GHC-53522`. `-XTypeFamilies` stands for the pragma of a
program that uses type families.

## SPECIALISE pragmas that serve nothing

A SPECIALISE pragma asks for a copy of an overloaded function at one type.
For a function that is never inlined and never rewritten, under a plain
`NOINLINE`, GHC cannot use the copy. It warns by default
(`-Wuseless-specialisations`), and ghc-condensed makes it an error,
`GHC-38524`.

```{.haskell example=useless-specialise variant=before ghc=ok staging-options="-Werror=useless-specialisations" ghc-staged=fail:GHC-38524 fork=fail:GHC-38524 run=yes}
module Main (main) where

import Prelude (IO, Int, Num, fromInteger, print, (*))

square :: Num a => a -> a
square n = n * n
{-# NOINLINE square #-}
{-# SPECIALISE square :: Int -> Int #-}

main :: IO ()
main = print (square (3 :: Int))
```

The rewrite that changes nothing deletes the pragma.

```{.haskell example=useless-specialise variant=after staging-options="-Werror=useless-specialisations" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, Num, fromInteger, print, (*))

square :: Num a => a -> a
square n = n * n
{-# NOINLINE square #-}

main :: IO ()
main = print (square (3 :: Int))
```

To have the specialisation after all, give the other pragma a phase,
`NOINLINE [0]`. The function is then not inlined early, and the copy can
replace its calls before that.

### Staging with GHC

GHC's `-Werror=useless-specialisations` makes its warning an error with the
fork's code, `GHC-38524`.

## SPECIALISE pragmas with several types

One SPECIALISE pragma could list several types, separated by commas. GHC
deprecates the form, with a warning that is on by default
(`-Wdeprecated-pragmas`); in ghc-condensed it is an error of the parser,
`GHC-73026`.

```{.haskell example=several-specialisations variant=before ghc=ok staging-options="-Werror=deprecated-pragmas" ghc-staged=fail:GHC-73026 fork=fail:GHC-73026 run=yes}
module Main (main) where

import Prelude (Double, IO, Int, Num, fromInteger, print, (*), (>>))

square :: Num a => a -> a
square n = n * n
{-# SPECIALISE square :: Int -> Int, Double -> Double #-}

main :: IO ()
main = print (square (3 :: Int)) >> print (square (2 :: Double))
```

The rewrite writes one pragma for each type.

```{.haskell example=several-specialisations variant=after staging-options="-Werror=deprecated-pragmas" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (Double, IO, Int, Num, fromInteger, print, (*), (>>))

square :: Num a => a -> a
square n = n * n
{-# SPECIALISE square :: Int -> Int #-}
{-# SPECIALISE square :: Double -> Double #-}

main :: IO ()
main = print (square (3 :: Int)) >> print (square (2 :: Double))
```

### Staging with GHC

GHC's `-Werror=deprecated-pragmas` makes its warning an error with the
fork's code, `GHC-73026`.

## Unusable UNPACK pragmas

`{-# UNPACK #-}` stores the contents of a field in the constructor itself. A
function has no contents to store, nor has a field of the type that is being
defined. GHC ignores the pragma there, with a warning that is on by default
(`-Wunusable-unpack-pragmas`); in ghc-condensed it is an error, `GHC-40091`.

```{.haskell example=unusable-unpack variant=before ghc=ok staging-options="-Werror=unusable-unpack-pragmas" ghc-staged=fail:GHC-40091 fork=fail:GHC-40091 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (+))

data Step = Step {-# UNPACK #-} !(Int -> Int) {-# UNPACK #-} !Int

run :: Step -> Int
run (Step f n) = f n

main :: IO ()
main = print (run (Step (+ 1) 2))
```

The rewrite deletes the pragma and keeps the strictness flag, which does
have an effect.

```{.haskell example=unusable-unpack variant=after staging-options="-Werror=unusable-unpack-pragmas" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (+))

data Step = Step !(Int -> Int) {-# UNPACK #-} !Int

run :: Step -> Int
run (Step f n) = f n

main :: IO ()
main = print (run (Step (+ 1) 2))
```

### Staging with GHC

GHC's `-Werror=unusable-unpack-pragmas` makes its warning an error with the
fork's code, `GHC-40091`.

## Strictness flags on unlifted fields

A field of an unlifted type, such as `Int#`, holds a value and never a
computation, so a `!` on it says nothing, and a `~` says something false.
GHC reports either under `-Wredundant-strictness-flags`, which is off by
default. In ghc-condensed both are errors, `GHC-55666` for `!` and
`GHC-71444` for `~`.

```{.haskell example=strict-unlifted-field variant=before ghc=ok staging-options="-Werror=redundant-strictness-flags" ghc-staged=fail:GHC-55666 fork=fail:GHC-55666 run=yes}
{-# LANGUAGE MagicHash #-}
module Main (main) where

import GHC.Exts (Int (I#), Int#)
import Prelude (IO, fromInteger, print)

data Count = Count !Int#

count :: Count -> Int
count (Count n) = I# n

main :: IO ()
main = print (count (Count 3#))
```

```{.haskell example=strict-unlifted-field variant=after staging-options="-Werror=redundant-strictness-flags" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE MagicHash #-}
module Main (main) where

import GHC.Exts (Int (I#), Int#)
import Prelude (IO, print)

data Count = Count Int#

count :: Count -> Int
count (Count n) = I# n

main :: IO ()
main = print (count (Count 3#))
```

### Staging with GHC

GHC's `-Werror=redundant-strictness-flags` makes its warning an error with
the fork's code, `GHC-55666`. Since the warning is off by default, and in no
group, a program that compiles without warnings under `-Wall` can still have
such fields.

## Putting it together

One program has four of these faults, and meets them in three rounds, one
for each phase. The parser reports the SPECIALISE pragma alone.

```{.haskell example=pragmas-together variant=before ghc=ok staging-options="-Werror=deprecated-pragmas -Werror=unusable-unpack-pragmas -Werror=redundant-strictness-flags -Werror=inline-rule-shadowing" ghc-staged=fail:GHC-40091,GHC-55666,GHC-73026,GHC-95396 fork=fail:GHC-73026 run=yes}
{-# LANGUAGE MagicHash #-}
module Main (main) where

import GHC.Exts (Int (I#), Int#)
import Prelude
  (Double, IO, Num, fromInteger, fromRational, print, (*), (+), (>>))

data Tally = Tally !Int# {-# UNPACK #-} !(Int -> Int)

square :: Num a => a -> a
square n = n * n
{-# SPECIALISE square :: Int -> Int, Double -> Double #-}

double :: Int -> Int
double n = n * 2

add2 :: Int -> Int
add2 n = n + 2

{-# RULES "double/add2" forall n. double (add2 n) = double n + 4 #-}

total :: Tally -> Int
total (Tally n f) = f (I# n)

main :: IO ()
main = do
  print (total (Tally 3# (\n -> double (add2 n))))
  print (square (5 :: Int))
  print (square (1.5 :: Double))
```

With one pragma for each type, the typechecker reports both fields of
`Tally`.

```{.haskell example=pragmas-together variant=halfway staging-options="-Werror=deprecated-pragmas -Werror=unusable-unpack-pragmas -Werror=redundant-strictness-flags -Werror=inline-rule-shadowing" ghc-staged=fail:GHC-40091,GHC-55666,GHC-95396 fork=fail:GHC-40091,GHC-55666 run=yes}
{-# LANGUAGE MagicHash #-}
module Main (main) where

import GHC.Exts (Int (I#), Int#)
import Prelude
  (Double, IO, Num, fromInteger, fromRational, print, (*), (+), (>>))

data Tally = Tally !Int# {-# UNPACK #-} !(Int -> Int)

square :: Num a => a -> a
square n = n * n
{-# SPECIALISE square :: Int -> Int #-}
{-# SPECIALISE square :: Double -> Double #-}

double :: Int -> Int
double n = n * 2

add2 :: Int -> Int
add2 n = n + 2

{-# RULES "double/add2" forall n. double (add2 n) = double n + 4 #-}

total :: Tally -> Int
total (Tally n f) = f (I# n)

main :: IO ()
main = do
  print (total (Tally 3# (\n -> double (add2 n))))
  print (square (5 :: Int))
  print (square (1.5 :: Double))
```

The fields lose the flag and the pragma that have no effect, and `!` stays
on the function. The rule is what remains.

```{.haskell example=pragmas-together variant=third staging-options="-Werror=deprecated-pragmas -Werror=unusable-unpack-pragmas -Werror=redundant-strictness-flags -Werror=inline-rule-shadowing" ghc-staged=fail:GHC-95396 fork=fail:GHC-95396 run=yes}
{-# LANGUAGE MagicHash #-}
module Main (main) where

import GHC.Exts (Int (I#), Int#)
import Prelude
  (Double, IO, Num, fromInteger, fromRational, print, (*), (+), (>>))

data Tally = Tally Int# !(Int -> Int)

square :: Num a => a -> a
square n = n * n
{-# SPECIALISE square :: Int -> Int #-}
{-# SPECIALISE square :: Double -> Double #-}

double :: Int -> Int
double n = n * 2

add2 :: Int -> Int
add2 n = n + 2

{-# RULES "double/add2" forall n. double (add2 n) = double n + 4 #-}

total :: Tally -> Int
total (Tally n f) = f (I# n)

main :: IO ()
main = do
  print (total (Tally 3# (\n -> double (add2 n))))
  print (square (5 :: Int))
  print (square (1.5 :: Double))
```

Both functions of the rule get their phases.

```{.haskell example=pragmas-together variant=after staging-options="-Werror=deprecated-pragmas -Werror=unusable-unpack-pragmas -Werror=redundant-strictness-flags -Werror=inline-rule-shadowing" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE MagicHash #-}
module Main (main) where

import GHC.Exts (Int (I#), Int#)
import Prelude
  (Double, IO, Num, fromInteger, fromRational, print, (*), (+), (>>))

data Tally = Tally Int# !(Int -> Int)

square :: Num a => a -> a
square n = n * n
{-# SPECIALISE square :: Int -> Int #-}
{-# SPECIALISE square :: Double -> Double #-}

double :: Int -> Int
double n = n * 2
{-# NOINLINE [1] double #-}

add2 :: Int -> Int
add2 n = n + 2
{-# NOINLINE [1] add2 #-}

{-# RULES "double/add2" forall n. double (add2 n) = double n + 4 #-}

total :: Tally -> Int
total (Tally n f) = f (I# n)

main :: IO ()
main = do
  print (total (Tally 3# (\n -> double (add2 n))))
  print (square (5 :: Int))
  print (square (1.5 :: Double))
```

Under the staging options GHC reports all four faults in the first round:
each is a warning that the options turn into an error, and GHC goes on to
the next phase after one. This is the kind of port for which staging saves
the most rounds.
