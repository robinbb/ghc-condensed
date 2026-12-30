---
title: Types and signatures
summary: >-
  Fewer types are inferred, and more must be written: a local binding used
  at two types, a type variable that an instance head now binds, an
  ambiguous top-level binding, an identity conversion, a function that deep
  subsumption converted, the kind star, a complete kind signature, a kind
  that is now generalised and an implicit parameter each take a rewrite.
flags:
  - MonoLocalBinds
  - -Wgadt-mono-local-binds
  - -Wsimplifiable-class-constraints
  - ScopedTypeVariables
  - MonomorphismRestriction
  - -Widentities
  - DeepSubsumption
  - StarIsType
  - CUSKs
  - StandaloneKindSignatures
  - PolyKinds
  - ImpredicativeTypes
  - ImplicitParams
codes:
  - GHC-83865
  - GHC-39999
  - GHC-04214
  - GHC-24180
  - GHC-25897
  - GHC-63397
  - GHC-46537
  - GHC-46956
  - GHC-61689
  - GHC-87224
---

GHC's language editions differ in how much they infer. ghc-condensed fixes
the choice for every module, whatever edition it names, mostly as GHC2024
makes it. A module of an older edition, or one whose pragmas turn an
extension on or off, may then no longer typecheck. The answer is nearly
always a signature.

## Local bindings used at two types

A local binding without a signature that mentions a variable of the function
around it has one type in ghc-condensed, not a type for each use:
MonoLocalBinds is always on. GHC2024 includes the extension; GHC2021,
Haskell2010 and Haskell98 do not, so a module of those editions may rely on
its absence. In the example, `tag` mentions `n` and is used at `Bool` and at
`Char`, a type error in ghc-condensed, `GHC-83865`.

```{.haskell example=local-signature variant=before ghc=ok staging-options="-XMonoLocalBinds" ghc-staged=fail:GHC-83865 fork=fail:GHC-83865 run=yes}
{-# LANGUAGE GHC2021 #-}
module Main (main) where

import Prelude
  (Bool (True), IO, Int, String, fromInteger, print, show, (++))

describe :: Int -> (String, String)
describe n = (tag True, tag 'x')
  where
    tag x = show x ++ "#" ++ show n

main :: IO ()
main = print (describe 3)
```

A signature gives the binding its general type again. The message reports a
use that does not fit, not the binding, so look for the binding's definition
first.

```{.haskell example=local-signature variant=after staging-options="-XMonoLocalBinds" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE GHC2021 #-}
module Main (main) where

import Prelude
  (Bool (True), IO, Int, Show, String, fromInteger, print, show, (++))

describe :: Int -> (String, String)
describe n = (tag True, tag 'x')
  where
    tag :: Show a => a -> String
    tag x = show x ++ "#" ++ show n

main :: IO ()
main = print (describe 3)
```

A signature that must name a type variable of the enclosing function needs
that function's signature to bind it with an explicit `forall`. A binding
that mentions no variable of the enclosing function is generalised as
before.

### A single use that needs a polymorphic type

One use is enough where the use itself needs a polymorphic function. In the
next example, the field of `Step` has the type
`forall r. (s -> r) -> s -> r`, so what `Step` is given must work for every
`r`. The local `f` mentions `g`, so it is not generalised and works for one
`r` only. The error is `GHC-46956`: a type variable "would escape its
scope". The words do not suggest a missing signature, but that is the cause.

```{.haskell example=local-signature-field variant=before ghc=ok staging-options="-XMonoLocalBinds" ghc-staged=fail:GHC-46956 fork=fail:GHC-46956 run=yes}
{-# LANGUAGE GHC2021 #-}
module Main (main) where

import Prelude (IO, Int, String, fromInteger, id, print, show, (+))

newtype Step s = Step (forall r. (s -> r) -> s -> r)

run :: Step Int -> (Int, String)
run (Step f) = (f id 3, f show 3)

change :: (s -> s) -> Step s
change g = Step f
  where
    f k s = k (g s)

main :: IO ()
main = print (run (change (+ 1)))
```

The signature of `f` names `s`, which belongs to `change`, so the signature
of `change` now binds it with `forall s.`. Without that, the `s` of `f` is a
new variable, and the error is `GHC-25897`. The variable `r` belongs to `f`
alone, and must not be bound outside it.

```{.haskell example=local-signature-field variant=after staging-options="-XMonoLocalBinds" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE GHC2021 #-}
module Main (main) where

import Prelude (IO, Int, String, fromInteger, id, print, show, (+))

newtype Step s = Step (forall r. (s -> r) -> s -> r)

run :: Step Int -> (Int, String)
run (Step f) = (f id 3, f show 3)

change :: forall s. (s -> s) -> Step s
change g = Step f
  where
    f :: (s -> r) -> s -> r
    f k s = k (g s)

main :: IO ()
main = print (run (change (+ 1)))
```

```{.haskell .hidden example=local-signature-field variant=wrong staging-options="-XMonoLocalBinds" ghc-staged=fail:GHC-25897 fork=fail:GHC-25897}
{-# LANGUAGE GHC2021 #-}
module Main (main) where

import Prelude (IO, Int, String, fromInteger, id, print, show, (+))

newtype Step s = Step (forall r. (s -> r) -> s -> r)

run :: Step Int -> (Int, String)
run (Step f) = (f id 3, f show 3)

change :: (s -> s) -> Step s
change g = Step f
  where
    f :: (s -> r) -> s -> r
    f k s = k (g s)

main :: IO ()
main = print (run (change (+ 1)))
```

If the function has one use, it can instead be written there as a lambda,
which takes its type from the field and needs no signature:
`change g = Step (\k s -> k (g s))`.

```{.haskell .hidden example=local-signature-field variant=inline staging-options="-XMonoLocalBinds" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE GHC2021 #-}
module Main (main) where

import Prelude (IO, Int, String, fromInteger, id, print, show, (+))

newtype Step s = Step (forall r. (s -> r) -> s -> r)

run :: Step Int -> (Int, String)
run (Step f) = (f id 3, f show 3)

change :: (s -> s) -> Step s
change g = Step (\k s -> k (g s))

main :: IO ()
main = print (run (change (+ 1)))
```

The same error arises at a type that a `case` opens. In the next example,
the type of `a` exists only inside the alternative, but `tag` is defined
outside it, so the one type of `tag` cannot be that of `a`. Since `tag`
needs a `Show` instance, a second error follows at its definition,
`GHC-39999`, for a type that is not known. One signature removes both.

```{.haskell example=local-signature-opened variant=before ghc=ok staging-options="-XMonoLocalBinds" ghc-staged=fail:GHC-46956 fork=fail:GHC-46956 run=yes}
{-# LANGUAGE GHC2021 #-}
module Main (main) where

import Prelude
  (Bool (True), IO, Int, Show, String, fromInteger, putStrLn, show, (++))

data Shown = forall a. Show a => Shown a

label :: Int -> Shown -> String
label n shown = case shown of
  Shown a -> tag a
  where
    tag x = show x ++ "#" ++ show n

main :: IO ()
main = putStrLn (label 3 (Shown True))
```

```{.haskell example=local-signature-opened variant=after staging-options="-XMonoLocalBinds" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE GHC2021 #-}
module Main (main) where

import Prelude
  (Bool (True), IO, Int, Show, String, fromInteger, putStrLn, show, (++))

data Shown = forall a. Show a => Shown a

label :: Int -> Shown -> String
label n shown = case shown of
  Shown a -> tag a
  where
    tag :: Show a => a -> String
    tag x = show x ++ "#" ++ show n

main :: IO ()
main = putStrLn (label 3 (Shown True))
```

The code of the error thus depends on the use, while the answer is the same
for all three:

| The local function is used                                                                                               | Code        |
| ------------------------------------------------------------------------------------------------------------------------ | ----------- |
| at two known types, such as `Bool` and `Char`                                                                            | `GHC-83865` |
| at two type variables, such as the `a` and the `b` of the enclosing signature                                            | `GHC-25897` |
| as a polymorphic field, as an argument of a type such as `forall a. a -> (Int, a)`, or at a type that a `case` opens      | `GHC-46956` |

```{.haskell .hidden example=local-signature-variables variant=before ghc=ok staging-options="-XMonoLocalBinds" ghc-staged=fail:GHC-25897 fork=fail:GHC-25897 run=yes}
{-# LANGUAGE GHC2021 #-}
module Main (main) where

import Prelude (Bool (True), IO, Int, fromInteger, print)

pair :: Int -> a -> b -> ((Int, a), (Int, b))
pair n a b = (tag a, tag b)
  where
    tag x = (n, x)

main :: IO ()
main = print (pair 3 True 'x')
```

```{.haskell .hidden example=local-signature-variables variant=after staging-options="-XMonoLocalBinds" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE GHC2021 #-}
module Main (main) where

import Prelude (Bool (True), IO, Int, fromInteger, print)

pair :: Int -> a -> b -> ((Int, a), (Int, b))
pair n a b = (tag a, tag b)
  where
    tag :: c -> (Int, c)
    tag x = (n, x)

main :: IO ()
main = print (pair 3 True 'x')
```

```{.haskell .hidden example=local-signature-argument variant=before ghc=ok staging-options="-XMonoLocalBinds" ghc-staged=fail:GHC-46956 fork=fail:GHC-46956 run=yes}
{-# LANGUAGE GHC2021 #-}
module Main (main) where

import Prelude (Bool (True), Char, IO, Int, fromInteger, print)

both :: (forall a. a -> (Int, a)) -> ((Int, Bool), (Int, Char))
both f = (f True, f 'x')

tagged :: Int -> ((Int, Bool), (Int, Char))
tagged n = both tag
  where
    tag x = (n, x)

main :: IO ()
main = print (tagged 3)
```

```{.haskell .hidden example=local-signature-argument variant=after staging-options="-XMonoLocalBinds" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE GHC2021 #-}
module Main (main) where

import Prelude (Bool (True), Char, IO, Int, fromInteger, print)

both :: (forall a. a -> (Int, a)) -> ((Int, Bool), (Int, Char))
both f = (f True, f 'x')

tagged :: Int -> ((Int, Bool), (Int, Char))
tagged n = both tag
  where
    tag :: a -> (Int, a)
    tag x = (n, x)

main :: IO ()
main = print (tagged 3)
```

GHC can supply the signature. Build the original module with GHC, without
MonoLocalBinds, and with `-Wmissing-local-signatures`: the warning gives the
type of each local function that is generalised. For the `f` above it is
`forall {t}. (s -> t) -> s -> t`. Leave out the `forall {t}.`, and bind any
variable that it does not list, here `s`, in the enclosing signature.

### Staging with GHC

GHC's `-XMonoLocalBinds` turns the extension on in a module of an older
edition, and GHC then gives the fork's error, with the same code, for each
use in the table above. A module's own `NoMonoLocalBinds` pragma overrides
the option: delete it first, as ghc-condensed rejects it (`GHC-46537`).

## Type variables that are now in scope

ScopedTypeVariables is always on in ghc-condensed, as it is in GHC2021 and
GHC2024; Haskell2010 and Haskell98 leave it off. A type variable of a class
or instance head is then in scope in the methods, and so is one that a
signature binds with an explicit `forall`. A local signature that uses the
same name no longer means "any type" but that very type. In the example,
`size` was written for a list of anything. Its `a` is now the instance's
`a`, and the list of strings does not fit it, `GHC-25897`.

```{.haskell example=scoped-variable variant=before ghc=ok staging-options="-XScopedTypeVariables" ghc-staged=fail:GHC-25897 fork=fail:GHC-25897 run=yes}
{-# LANGUAGE Haskell2010 #-}
module Main (main) where

import Prelude
  (Bool (False, True), IO, Int, String, length, map, print, show, (++))

class Pretty a where
  pretty :: a -> String

instance Pretty Bool where
  pretty True = "yes"
  pretty False = "no"

instance Pretty a => Pretty [a] where
  pretty xs = show (size (map pretty xs)) ++ " items"
    where
      size :: [a] -> Int
      size ys = length ys

main :: IO ()
main = print (pretty [True, False])
```

The rewrite gives the local signature a variable of its own.

```{.haskell example=scoped-variable variant=after staging-options="-XScopedTypeVariables" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE Haskell2010 #-}
module Main (main) where

import Prelude
  (Bool (False, True), IO, Int, String, length, map, print, show, (++))

class Pretty a where
  pretty :: a -> String

instance Pretty Bool where
  pretty True = "yes"
  pretty False = "no"

instance Pretty a => Pretty [a] where
  pretty xs = show (size (map pretty xs)) ++ " items"
    where
      size :: [b] -> Int
      size ys = length ys

main :: IO ()
main = print (pretty [True, False])
```

### A second `forall` of the same name

A local signature with a `forall` of its own does mean any type, but its
variable shadows the outer one, and shadowing is an error in ghc-condensed,
`GHC-63397` ([Shadowing](bindings.md)). The rewrite is the same: another
name for the inner variable.

```{.haskell example=nested-forall variant=before ghc=ok staging-options="-XScopedTypeVariables -Werror=name-shadowing" ghc-staged=fail:GHC-63397 fork=fail:GHC-63397 run=yes}
module Main (main) where

import Prelude (Bool (True), IO, String, print)

pair :: forall a. a -> (a, String)
pair x = (x, same "s")
  where
    same :: forall a. a -> a
    same y = y

main :: IO ()
main = print (pair True)
```

```{.haskell example=nested-forall variant=after staging-options="-XScopedTypeVariables -Werror=name-shadowing" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (Bool (True), IO, String, print)

pair :: forall a. a -> (a, String)
pair x = (x, same "s")
  where
    same :: forall b. b -> b
    same y = y

main :: IO ()
main = print (pair True)
```

### Staging with GHC

GHC's `-XScopedTypeVariables` turns the extension on in a module of an older
edition, and GHC then gives the fork's error, `GHC-25897`. Beside it,
`-Werror=name-shadowing` reports a nested `forall` of the same name with the
fork's code, `GHC-63397`.

## Top-level bindings that were kept monomorphic

A binding without arguments and without a signature, such as
`numbers = map read (words "1 2 3")`, falls under the monomorphism
restriction in GHC: its type is not generalised over a class constraint but
fixed by its uses in the module. Here `sum numbers + (0 :: Int)` makes
`numbers` a list of `Int`, and `length numbers` relies on that. In
ghc-condensed the restriction is always off: `numbers` has the type
`Read a => [a]`, so nothing says at which type `length numbers` reads, an
ambiguous type, `GHC-39999`.

```{.haskell example=monomorphic-binding variant=before ghc=ok staging-options="-XNoMonomorphismRestriction" ghc-staged=fail:GHC-39999 fork=fail:GHC-39999 run=yes}
module Main (main) where

import Prelude
  (IO, Int, fromInteger, length, map, print, read, sum, words, (+), (>>))

numbers = map read (words "1 2 3")

main :: IO ()
main = do
  print (sum numbers + (0 :: Int))
  print (length numbers)
```

The rewrite writes the type that the restriction inferred.

```{.haskell example=monomorphic-binding variant=after staging-options="-XNoMonomorphismRestriction" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude
  (IO, Int, fromInteger, length, map, print, read, sum, words, (+), (>>))

numbers :: [Int]
numbers = map read (words "1 2 3")

main :: IO ()
main = do
  print (sum numbers + (0 :: Int))
  print (length numbers)
```

Two effects raise no error, and a signature prevents both:

- A generalised constant is computed again at each use, since it is a
  function of its class's dictionary. A signature with a fixed type keeps it
  shared.
- A use whose type nothing else fixes may take a default type, `Integer` or
  `Double`, where the restriction had made it, say, `Int`. The program's
  output can then change.

In this example the restriction makes `third` a `Float`, since `twice` takes
one, and GHC's program prints 0.33333334 on its second line. In the fork the
last line fixes no type, so `third` is a `Double` there, and the program
prints 0.3333333333333333.

```{.haskell example=changed-default variant=before ghc=ok staging-options="-XNoMonomorphismRestriction" ghc-staged=ok fork=ok}
module Main (main) where

import Prelude
  (Float, IO, fromInteger, print, (*), (/), (>>))

third = 1 / 3

twice :: Float -> Float
twice x = x * 2

main :: IO ()
main = do
  print (twice third)
  print third
```

```{.haskell example=changed-default variant=after staging-options="-XNoMonomorphismRestriction" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude
  (Float, IO, fromInteger, print, (*), (/), (>>))

third :: Float
third = 1 / 3

twice :: Float -> Float
twice x = x * 2

main :: IO ()
main = do
  print (twice third)
  print third
```

```{.haskell .hidden example=changed-default variant=expected staging-options="-XNoMonomorphismRestriction" fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn, (>>))

main :: IO ()
main = do
  putStrLn "0.6666667"
  putStrLn "0.33333334"
```

```{.haskell .hidden example=changed-default-kept fork=ok run=yes}
module Main (main) where

import Prelude
  (Float, IO, fromInteger, print, (*), (/), (>>))

third = 1 / 3

twice :: Float -> Float
twice x = x * 2

main :: IO ()
main = do
  print (twice third)
  print third
```

```{.haskell .hidden example=changed-default-kept variant=expected fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn, (>>))

main :: IO ()
main = do
  putStrLn "0.6666667"
  putStrLn "0.3333333333333333"
```

```{.haskell .hidden example=shared-constant fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, putStrLn, (*), (+), (>>))
import System.IO.Unsafe (unsafePerformIO)

total :: Int
total = unsafePerformIO (putStrLn "computed") `after` (20 * 2)
  where
    after () n = n

main :: IO ()
main = do
  print (total + (1 :: Int))
  print (total + (2 :: Int))
```

```{.haskell .hidden example=shared-constant variant=expected fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn, (>>))

main :: IO ()
main = do
  putStrLn "computed"
  putStrLn "41"
  putStrLn "42"
```

```{.haskell .hidden example=recomputed-constant fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, putStrLn, (*), (+), (>>))
import System.IO.Unsafe (unsafePerformIO)

total = unsafePerformIO (putStrLn "computed") `after` (20 * 2)
  where
    after () n = n

main :: IO ()
main = do
  print (total + (1 :: Int))
  print (total + (2 :: Int))
```

```{.haskell .hidden example=recomputed-constant variant=expected fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn, (>>))

main :: IO ()
main = do
  putStrLn "computed"
  putStrLn "41"
  putStrLn "computed"
  putStrLn "42"
```

Both effects reach local constants too. To find the places, compile with
`-Wmissing-local-signatures`, which the fork still has. It prints the
inferred type of each binding, local or top-level, that has no signature and
a polymorphic type. Those to look at have a class constraint and no
argument, such as `third :: Fractional a => a`. Give a signature to each one
whose value is costly and used more than once, or whose uses do not all fix
its type. `-Wtype-defaults` reports each use that took a default type.

### Staging with GHC

GHC's `-XNoMonomorphismRestriction` turns the restriction off, and GHC then
gives the fork's error, `GHC-39999`. The two silent effects appear under the
option as well. Add `-Wmissing-local-signatures` and `-Wtype-defaults` while
staging, to see the constants and the uses concerned.

## Identity conversions

A call of `fromIntegral`, `realToFrac`, `toInteger` or `toRational` that
converts a type to itself does nothing. GHC reports it under `-Widentities`,
which is off by default and not in `-Wall`; ghc-condensed makes it an error,
`GHC-04214`.

```{.haskell example=identity-conversion variant=before ghc=ok staging-options="-Werror=identities" ghc-staged=fail:GHC-04214 fork=fail:GHC-04214 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, fromIntegral, length, print, (*))

area :: [Int] -> Int
area xs = fromIntegral (length xs) * 2

main :: IO ()
main = print (area [1, 2, 3])
```

The conversion is deleted, and its import with it if nothing else uses it.

```{.haskell example=identity-conversion variant=after staging-options="-Werror=identities" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, length, print, (*))

area :: [Int] -> Int
area xs = length xs * 2

main :: IO ()
main = print (area [1, 2, 3])
```

Where CPP makes the two types equal in one configuration only, keep the
conversion in the branch that needs it.

### Staging with GHC

GHC's `-Werror=identities` makes its warning an error with the fork's code,
`GHC-04214`.

## Functions that deep subsumption converted

Haskell2010 and Haskell98 turn DeepSubsumption on: GHC then accepts a
function of the type `Int -> forall a. a -> (Int, a)` where one of the type
`Int -> String -> (Int, String)` is wanted, by eta-expanding it silently.
GHC2021 and GHC2024 do not, and neither does ghc-condensed, whatever the
edition: the types do not match, `GHC-83865`.

```{.haskell example=deep-subsumption variant=before ghc=ok staging-options="-XNoDeepSubsumption" ghc-staged=ok fork=fail:GHC-46537 run=yes}
{-# LANGUAGE DeepSubsumption #-}
module Main (main) where

import Prelude (IO, Int, String, fromInteger, print)

label :: Int -> forall a. a -> (Int, a)
label n x = (n, x)

apply :: (Int -> String -> (Int, String)) -> (Int, String)
apply f = f 1 "one"

main :: IO ()
main = print (apply label)
```

ghc-condensed rejects the pragma first (`GHC-46537`). With the pragma
deleted, it reports the argument.

```{.haskell example=deep-subsumption variant=halfway staging-options="-XNoDeepSubsumption" ghc-staged=fail:GHC-83865 fork=fail:GHC-83865}
module Main (main) where

import Prelude (IO, Int, String, fromInteger, print)

label :: Int -> forall a. a -> (Int, a)
label n x = (n, x)

apply :: (Int -> String -> (Int, String)) -> (Int, String)
apply f = f 1 "one"

main :: IO ()
main = print (apply label)
```

The rewrite writes the eta-expansion that GHC inserted.

```{.haskell example=deep-subsumption variant=after staging-options="-XNoDeepSubsumption" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, String, fromInteger, print)

label :: Int -> forall a. a -> (Int, a)
label n x = (n, x)

apply :: (Int -> String -> (Int, String)) -> (Int, String)
apply f = f 1 "one"

main :: IO ()
main = print (apply (\n -> label n))
```

### Staging with GHC

GHC's `-XNoDeepSubsumption` turns the extension off for a package whose
default language is Haskell2010 or Haskell98. A `DeepSubsumption` pragma in
a module overrides the option, as the *before* variant shows: delete such
pragmas, and GHC then gives the fork's error, `GHC-83865`.

## `Type` for `*`

`*` in a kind meant the kind of types, and in ghc-condensed it is an
ordinary type operator: StarIsType is always off. A kind that uses `*` for
types is an operator without its operands, an error, `GHC-24180`.

```{.haskell example=star-kind variant=before ghc=ok staging-options="-XNoStarIsType" ghc-staged=fail:GHC-24180 fork=fail:GHC-24180 run=yes}
module Main (main) where

import Prelude (IO, Int, Maybe (Just), fromInteger, print)

newtype Wrap (f :: * -> *) a = Wrap (f a)

unwrap :: Wrap f a -> f a
unwrap (Wrap x) = x

main :: IO ()
main = print (unwrap (Wrap (Just (3 :: Int))))
```

The kind is written `Type`, from `Data.Kind`.

```{.haskell example=star-kind variant=after staging-options="-XNoStarIsType" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.Kind (Type)
import Prelude (IO, Int, Maybe (Just), fromInteger, print)

newtype Wrap (f :: Type -> Type) a = Wrap (f a)

unwrap :: Wrap f a -> f a
unwrap (Wrap x) = x

main :: IO ()
main = print (unwrap (Wrap (Just (3 :: Int))))
```

### A type that the program prints

The text of a type changes too, and no compiler reports it. `show` of what
`typeOf` or `typeRep` returns includes the kind arguments of a type with an
open kind, such as `Proxy`, `Const` or `Compose`, and the fork's base writes
the kind of types as `Type`, not `*`. This program prints `Const * Char Int`
with GHC and `Const Type Char Int` with the fork.

```{.haskell example=printed-kind variant=before ghc=ok fork=ok}
module Main (main) where

import Data.Functor.Const (Const (Const))
import Data.Typeable (typeOf)
import Prelude (Char, IO, Int, print)

main :: IO ()
main = print (typeOf (Const 'x' :: Const Char Int))
```

```{.haskell .hidden example=printed-kind-kept fork=ok run=yes}
module Main (main) where

import Data.Functor.Const (Const (Const))
import Data.Typeable (typeOf)
import Prelude (Char, IO, Int, print)

main :: IO ()
main = print (typeOf (Const 'x' :: Const Char Int))
```

```{.haskell .hidden example=printed-kind-kept variant=expected fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "Const Type Char Int"
```

There is no rewrite that brings the old text back. Search for `typeOf`,
`typeRep` and `TypeRep`, and see where the text goes: a recorded output of a
test needs the new text, and a program that stores the text, or compares it
with stored text, needs a name of its own for each type.

### Staging with GHC

GHC's `-XNoStarIsType` makes GHC read `*` as the fork does, and reject it
with the fork's code, `GHC-24180`. It does not change the text that a
program prints.

## Kind signatures where a complete declaration served

Haskell2010 and Haskell98 turn CUSKs on: a declaration whose type variables
all carry kinds is then taken as its own kind signature, which lets it use
itself at another kind. ghc-condensed never does: CUSKs is always off, as in
GHC2021 and GHC2024. In the example, a `Rose` at any kind `k` contains a
`Rose Maybe Int`, whose `k` is `Type`.

```{.haskell example=complete-kind variant=before ghc=ok staging-options="-XNoCUSKs" ghc-staged=ok fork=fail:GHC-46537 run=yes}
{-# LANGUAGE CUSKs #-}
module Main (main) where

import Data.Kind (Type)
import Prelude (IO, Int, Maybe (Just), fromInteger, print, (+))

data Rose (f :: k -> Type) (a :: k) = Leaf (f a) | Wide (Rose Maybe Int)

main :: IO ()
main = print (size (Wide (Leaf (Just 3)) :: Rose Maybe Int))
  where
    size :: Rose f a -> Int
    size (Leaf _) = 1
    size (Wide r) = 1 + size r
```

With the pragma deleted, `k` is fixed by the declaration's own body, and the
recursive use does not fit it, `GHC-25897`.

```{.haskell example=complete-kind variant=halfway staging-options="-XNoCUSKs" ghc-staged=fail:GHC-25897 fork=fail:GHC-25897}
module Main (main) where

import Data.Kind (Type)
import Prelude (IO, Int, Maybe (Just), fromInteger, print, (+))

data Rose (f :: k -> Type) (a :: k) = Leaf (f a) | Wide (Rose Maybe Int)

main :: IO ()
main = print (size (Wide (Leaf (Just 3)) :: Rose Maybe Int))
  where
    size :: Rose f a -> Int
    size (Leaf _) = 1
    size (Wide r) = 1 + size r
```

A standalone kind signature states the kind, and the declaration's variables
then need no annotations.

```{.haskell example=complete-kind variant=after staging-options="-XNoCUSKs" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.Kind (Type)
import Prelude (IO, Int, Maybe (Just), fromInteger, print, (+))

type Rose :: forall k. (k -> Type) -> k -> Type
data Rose f a = Leaf (f a) | Wide (Rose Maybe Int)

main :: IO ()
main = print (size (Wide (Leaf (Just 3)) :: Rose Maybe Int))
  where
    size :: Rose f a -> Int
    size (Leaf _) = 1
    size (Wide r) = 1 + size r
```

### Staging with GHC

GHC's `-XNoCUSKs` turns the extension off for a package whose default
language is Haskell2010 or Haskell98. A `CUSKs` pragma in a module overrides
the option: delete it, and GHC then gives the fork's error, `GHC-25897`.

## Kinds that are now generalised

PolyKinds is always on in ghc-condensed, as it is in GHC2021 and GHC2024.
Haskell2010 and Haskell98 leave it off, and there a type parameter that a
declaration does not use has the kind `Type`. With PolyKinds its kind is
left open. In the example, `Tag` takes a type of any kind `k`, so the
instance needs a `Typeable k` that nothing supplies, `GHC-39999`.

```{.haskell example=generalised-kind variant=before ghc=ok staging-options="-XPolyKinds" ghc-staged=fail:GHC-39999 fork=fail:GHC-39999 run=yes}
{-# LANGUAGE Haskell2010 #-}
module Main (main) where

import Data.Typeable (Typeable, typeOf)
import Prelude (IO, Int, String, putStrLn, show)

data Tag a = Tag

class Describe a where
  describe :: a -> String

instance Typeable a => Describe (Tag a) where
  describe t = show (typeOf t)

main :: IO ()
main = putStrLn (describe (Tag :: Tag Int))
```

The rewrite writes the kind that the older edition took by default, at the
declaration.

```{.haskell example=generalised-kind variant=after staging-options="-XPolyKinds" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE Haskell2010 #-}
module Main (main) where

import Data.Kind (Type)
import Data.Typeable (Typeable, typeOf)
import Prelude (IO, Int, String, putStrLn, show)

data Tag (a :: Type) = Tag

class Describe a where
  describe :: a -> String

instance Typeable a => Describe (Tag a) where
  describe t = show (typeOf t)

main :: IO ()
main = putStrLn (describe (Tag :: Tag Int))
```

When the type comes from a package that you do not control, write the kind
in the instance head instead, `Describe (Tag (a :: Type))`. `Tag` itself
then keeps its open kind, and what `typeOf` shows for it includes the kind,
`Tag Type Int`, where the program printed `Tag Int`. The parameters
to look at are those that a declaration never uses, or uses only as the
argument of another parameter; `Typeable` constraints, deriving clauses and
`hs-boot` files are where the open kind shows.

### Staging with GHC

GHC's `-XPolyKinds` turns the extension on in a module of an older edition,
and GHC then gives the fork's error, `GHC-39999`.

## Polymorphic types inside other types

ImpredicativeTypes lets a `forall` stand under any type constructor, as in
`Maybe (forall a. a -> a)`. No edition of GHC includes it, and in
ghc-condensed it is always on. It accepts more programs and asks for no
rewrite; a module that enables it only loses the pragma, which ghc-condensed
rejects, `GHC-46537`.

```{.haskell example=impredicative variant=before ghc=ok staging-options="-XImpredicativeTypes" ghc-staged=ok fork=fail:GHC-46537 run=yes}
{-# LANGUAGE ImpredicativeTypes #-}
module Main (main) where

import Prelude (Bool (True), IO, Maybe (Just, Nothing), print)

apply :: Maybe (forall a. a -> a) -> (Bool, Bool)
apply (Just f) = (f True, f True)
apply Nothing = (True, True)

main :: IO ()
main = print (apply (Just (\x -> x)))
```

```{.haskell example=impredicative variant=after staging-options="-XImpredicativeTypes" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (Bool (True), IO, Maybe (Just, Nothing), print)

apply :: Maybe (forall a. a -> a) -> (Bool, Bool)
apply (Just f) = (f True, f True)
apply Nothing = (True, True)

main :: IO ()
main = print (apply (Just (\x -> x)))
```

### Staging with GHC

GHC's `-XImpredicativeTypes` turns the extension on in every module, so the
pragmas can be deleted while GHC still builds the program.

## Implicit parameters

ImplicitParams adds parameters that a function receives from the context
of its call: a constraint `?name :: String` in the signature, a use
`?name` in the body, and a binding `let ?name = e in ...` at the call.
Every function on the way that has the constraint passes the value on
without naming it. ghc-condensed deletes the extension with the syntax.

```{.haskell example=implicit-param variant=before ghc=ok staging-options="-XNoImplicitParams" ghc-staged=ok fork=fail:GHC-46537 run=yes}
{-# LANGUAGE ImplicitParams #-}
module Main (main) where

import Prelude (IO, String, putStrLn, (++))

greet :: (?name :: String) => String
greet = "hello, " ++ ?name

welcome :: (?name :: String) => String
welcome = greet ++ "!"

main :: IO ()
main = let ?name = "world" in putStrLn welcome
```

Without the pragma, the constraint is a parse error in both compilers.

```{.haskell example=implicit-param variant=halfway staging-options="-XNoImplicitParams" ghc-staged=fail:GHC-24180 fork=fail:GHC-24180}
module Main (main) where

import Prelude (IO, String, putStrLn, (++))

greet :: (?name :: String) => String
greet = "hello, " ++ ?name

welcome :: (?name :: String) => String
welcome = greet ++ "!"

main :: IO ()
main = let ?name = "world" in putStrLn welcome
```

The rewrite makes the parameter an ordinary argument. Each constraint
`?name :: T` becomes an argument of type `T`, in every function whose
signature has it, including those that only pass it on, and each binding
`let ?name = e` becomes that argument at the call. Several parameters that
travel together can become one record.

```{.haskell example=implicit-param variant=after staging-options="-XNoImplicitParams" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, String, putStrLn, (++))

greet :: String -> String
greet name = "hello, " ++ name

welcome :: String -> String
welcome name = greet name ++ "!"

main :: IO ()
main = putStrLn (welcome "world")
```

`HasCallStack` is the use that stays: it is still the class
`IP "callStack" CallStack` inside the libraries, and call stacks behave
as in GHC. A program that reads `?callStack` itself takes `callStack`
from GHC.Stack, which returns the same stack.

```{.haskell example=call-stack-param variant=before ghc=ok staging-options="-XNoImplicitParams" ghc-staged=ok fork=fail:GHC-46537 run=yes}
{-# LANGUAGE ImplicitParams #-}
module Main (main) where

import GHC.Stack (HasCallStack, getCallStack)
import Prelude (IO, String, fst, map, print)

callers :: HasCallStack => [String]
callers = map fst (getCallStack ?callStack)

main :: IO ()
main = print callers
```

```{.haskell example=call-stack-param variant=after staging-options="-XNoImplicitParams" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import GHC.Stack (HasCallStack, callStack, getCallStack)
import Prelude (IO, String, fst, map, print)

callers :: HasCallStack => [String]
callers = map fst (getCallStack callStack)

main :: IO ()
main = print callers
```

A program that writes the class out, `IP "name" String` with the `IP`
that GHC.Base exports, fails at that import, `GHC-61689`: no exposed
module of base exports the class any more. The rewrite is the argument
above. Through ghc-internal's GHC.Internal.Classes.IP the class can still
be named, but every `IP` constraint other than the two behind
`HasCallStack` and `HasExceptionContext` is then an error, `GHC-87224`.

### Staging with GHC

ImplicitParams is in no edition, so deleting the pragma makes GHC reject
the syntax, as the fork does: here at the constraint, with the fork's
code, `GHC-24180`. `-XNoImplicitParams` serves against an `-X` option of a
build tool; a module's own pragma overrides it.

## Putting it together

[A third worked port](../third-worked-port.md) takes one program through
errors of this chapter together with those of its neighbours, in the rounds
in which the fork reports them.
