---
title: Classes and instances
summary: >-
  An instance says what it must and nothing that is implied: a missing
  method, a non-canonical Monad or Monoid instance, a derived Typeable
  and a deriving clause that leaves its strategy open are errors, and an
  instance overlaps another only by its own pragma.
flags:
  - -Wderiving-typeable
  - -Wmissing-methods
  - -Wnoncanonical-monad-instances
  - -Wnoncanonical-monoid-instances
  - -Wderiving-defaults
  - OverlappingInstances
  - IncoherentInstances
codes:
  - GHC-90584
  - GHC-06201
  - GHC-08585
  - GHC-22705
  - GHC-50928
  - GHC-20042
  - GHC-43085
  - GHC-46537
---

GHC accepts several instance declarations that it warns about: one that
leaves a method out, one that defines a method the wrong way round, one that
derives what every type already has. In ghc-condensed each is an error.

## Derived `Typeable`

Every type has a `Typeable` instance, which the compiler supplies, so a
deriving clause that names `Typeable`, or a standalone
`deriving instance Typeable T`, does nothing. GHC skips it, with a warning
under `-Wderiving-typeable` (in `-Wall`); ghc-condensed makes it an error,
`GHC-90584`.

```{.haskell example=derived-typeable variant=before ghc=ok staging-options="-Werror=deriving-typeable" ghc-staged=fail:GHC-90584 fork=fail:GHC-90584 run=yes}
module Main (main) where

import Data.Proxy (Proxy (Proxy))
import Data.Typeable (Typeable, typeRep)
import Prelude (IO, Show, print, (>>))

data Colour = Red | Green
  deriving (Show, Typeable)

main :: IO ()
main = do
  print [Red, Green]
  print (typeRep (Proxy :: Proxy Colour))
```

The rewrite deletes `Typeable` from the clause, and from the import list
when nothing else uses it. `typeRep` and `cast` work as before.

```{.haskell example=derived-typeable variant=after staging-options="-Werror=deriving-typeable" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.Proxy (Proxy (Proxy))
import Data.Typeable (typeRep)
import Prelude (IO, Show, print, (>>))

data Colour = Red | Green
  deriving (Show)

main :: IO ()
main = do
  print [Red, Green]
  print (typeRep (Proxy :: Proxy Colour))
```

### Staging with GHC

GHC's `-Werror=deriving-typeable` makes its warning an error with the fork's
code, `GHC-90584`.

## Missing methods

An instance that leaves out a method of its class's minimal complete
definition is reported by GHC under `-Wmissing-methods`, which is on by
default, and is an error in ghc-condensed, `GHC-06201`. So is an instance
that leaves out an associated type without a default, `GHC-08585`. An
instance whose context has an `Unsatisfiable` or a `TypeError` constraint is
exempt, since it can never be used.

```{.haskell example=missing-method variant=before ghc=ok staging-options="-Werror=missing-methods" ghc-staged=fail:GHC-06201 fork=fail:GHC-06201 run=yes}
module Main (main) where

import Prelude (IO, String, putStrLn, (>>))

class Describe a where
  name :: a -> String
  detail :: a -> String

data Box = Box

data Bag = Bag

instance Describe Box where
  name _ = "box"
  detail _ = "a wooden box"

instance Describe Bag where
  name _ = "bag"

main :: IO ()
main = do
  putStrLn (name Bag)
  putStrLn (detail Box)
```

If the method has a real definition, write it. If the program relies on the
method never being called, write what GHC put there, a call of `error`; the
program then behaves as before.

```{.haskell example=missing-method variant=after staging-options="-Werror=missing-methods" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, String, error, putStrLn, (>>))

class Describe a where
  name :: a -> String
  detail :: a -> String

data Box = Box

data Bag = Bag

instance Describe Box where
  name _ = "box"
  detail _ = "a wooden box"

instance Describe Bag where
  name _ = "bag"
  detail = error "Describe Bag: detail is not defined"

main :: IO ()
main = do
  putStrLn (name Bag)
  putStrLn (detail Box)
```

A class with defaults that call each other makes the missing method worse
than an error: an `instance Eq T` with neither `(==)` nor `(/=)` compiles
in GHC, and loops when it is used.

### Staging with GHC

GHC's `-Werror=missing-methods` makes its warning an error with the fork's
code, `GHC-06201`.

## Non-canonical `Monad` instances

`pure` and `(*>)` belong to `Applicative`; `return` and `(>>)` are in
`Monad` for older programs, and an instance that defines them should define
them as the `Applicative` methods. An instance that does it the other way
round, `pure = return` beside a hand-written `return`, is non-canonical. GHC
warns about it by default (`-Wnoncanonical-monad-instances`); ghc-condensed
makes it an error, `GHC-22705`. Any `return` other than `return = pure` is
reported too, and so, in the fork, is `pure x = return x` beside a `return`
left to its default: there the two call each other, and the program loops.

```{.haskell example=noncanonical-monad variant=before ghc=ok staging-options="-Werror=noncanonical-monad-instances" ghc-staged=fail:GHC-22705 fork=fail:GHC-22705 run=yes}
module Main (main) where

import Prelude
  ( Applicative (pure, (<*>)), Functor (fmap), IO, Int
  , Monad (return, (>>=)), fromInteger, print, (+), (>>)
  )

newtype Counter a = Counter (Int -> (a, Int))

run :: Counter a -> (a, Int)
run (Counter f) = f 0

instance Functor Counter where
  fmap f (Counter g) = Counter (\n -> case g n of (a, m) -> (f a, m))

instance Applicative Counter where
  pure = return
  Counter f <*> Counter g = Counter (\n -> case f n of
    (h, m) -> case g m of (a, k) -> (h a, k))

instance Monad Counter where
  return a = Counter (\n -> (a, n))
  Counter g >>= f = Counter (\n -> case g n of
    (a, m) -> case f a of Counter h -> h m)

tick :: Counter ()
tick = Counter (\n -> ((), n + 1))

main :: IO ()
main = print (run (tick >> tick >> pure "two"))
```

The rewrite moves the body of `return` to `pure` and deletes `return`, whose
default is `pure`. The body of a hand-written `(>>)` moves to `(*>)`, but
the line `(>>) = (*>)` must take its place: the default `(>>)` calls
`(>>=)`, not `(*>)`, and in some monads the two differ ([A monad with its
own `(>>)`](do-notation.md)).

```{.haskell example=noncanonical-monad variant=after staging-options="-Werror=noncanonical-monad-instances" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude
  ( Applicative (pure, (<*>)), Functor (fmap), IO, Int, Monad ((>>=))
  , fromInteger, print, (+), (>>)
  )

newtype Counter a = Counter (Int -> (a, Int))

run :: Counter a -> (a, Int)
run (Counter f) = f 0

instance Functor Counter where
  fmap f (Counter g) = Counter (\n -> case g n of (a, m) -> (f a, m))

instance Applicative Counter where
  pure a = Counter (\n -> (a, n))
  Counter f <*> Counter g = Counter (\n -> case f n of
    (h, m) -> case g m of (a, k) -> (h a, k))

instance Monad Counter where
  Counter g >>= f = Counter (\n -> case g n of
    (a, m) -> case f a of Counter h -> h m)

tick :: Counter ()
tick = Counter (\n -> ((), n + 1))

main :: IO ()
main = print (run (tick >> tick >> pure "two"))
```

### A derived `Monad` instance

A newtype can derive `Monad` from the type that it wraps and still have an
`Applicative` instance written by hand, with `pure = return`. The report is
the same, `GHC-22705`, but `return` has no body to move: deriving supplied
it.

```{.haskell example=noncanonical-derived-monad variant=before ghc=ok staging-options="-Werror=noncanonical-monad-instances" ghc-staged=fail:GHC-22705 fork=fail:GHC-22705 run=yes}
module Main (main) where

import Prelude
  ( Applicative (pure, (<*>)), Either (Left, Right), Functor (fmap), IO, Int
  , Monad (return, (>>=)), String, fromInteger, print, (+)
  )

newtype Parser a = P (Either String a)
  deriving (Functor, Monad)

instance Applicative Parser where
  pure = return
  P (Left e) <*> _ = P (Left e)
  P (Right f) <*> p = fmap f p

number :: Int -> Parser Int
number n = P (Right n)

run :: Parser a -> Either String a
run (P r) = r

main :: IO ()
main = print (run (number 1 >>= \n -> pure (n + 1)))
```

The derived `return` is the wrapped type's `return` under the newtype's
constructor, so `pure` is the wrapped type's `pure` under the constructor.
The inner `pure` below is that of `Either String`. A `(*>)` defined as
`(>>)` is rewritten in the same way: `P a *> P b = P (a *> b)`.

```{.haskell example=noncanonical-derived-monad variant=after staging-options="-Werror=noncanonical-monad-instances" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude
  ( Applicative (pure, (<*>)), Either (Left, Right), Functor (fmap), IO, Int
  , Monad ((>>=)), String, fromInteger, print, (+)
  )

newtype Parser a = P (Either String a)
  deriving (Functor, Monad)

instance Applicative Parser where
  pure x = P (pure x)
  P (Left e) <*> _ = P (Left e)
  P (Right f) <*> p = fmap f p

number :: Int -> Parser Int
number n = P (Right n)

run :: Parser a -> Either String a
run (P r) = r

main :: IO ()
main = print (run (number 1 >>= \n -> pure (n + 1)))
```

When the hand-written `(<*>)` also does what the wrapped type's does, as
here, the whole instance can go, and the newtype derives `Applicative`
beside `Monad`. Compare the two definitions first: a `(<*>)` that differs,
such as one that collects errors, would be replaced without a message.

```{.haskell example=noncanonical-derived-monad variant=derived staging-options="-Werror=noncanonical-monad-instances" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude
  ( Applicative (pure), Either (Right), Functor, IO, Int
  , Monad ((>>=)), String, fromInteger, print, (+)
  )

newtype Parser a = P (Either String a)
  deriving (Functor, Applicative, Monad)

number :: Int -> Parser Int
number n = P (Right n)

run :: Parser a -> Either String a
run (P r) = r

main :: IO ()
main = print (run (number 1 >>= \n -> pure (n + 1)))
```

### Staging with GHC

GHC's `-Werror=noncanonical-monad-instances` makes its warning an error with
the fork's code, `GHC-22705`. GHC does not report `pure x = return x` where
`return` is left to its default: search for it by hand.

## Non-canonical `Monoid` instances

`(<>)` belongs to `Semigroup`, and `mappend` is in `Monoid` for older
programs. The rule is the same: a `mappend` other than `mappend = (<>)`, and
a `(<>)` defined through `mappend`, are reported by GHC by default
(`-Wnoncanonical-monoid-instances`) and are errors in ghc-condensed,
`GHC-50928`.

```{.haskell example=noncanonical-monoid variant=before ghc=ok staging-options="-Werror=noncanonical-monoid-instances" ghc-staged=fail:GHC-50928 fork=fail:GHC-50928 run=yes}
module Main (main) where

import Prelude
  ( IO, Int, Monoid (mappend, mempty), Semigroup ((<>)), fromInteger, max
  , print
  )

newtype Peak = Peak Int

instance Semigroup Peak where
  (<>) = mappend

instance Monoid Peak where
  mempty = Peak 0
  mappend (Peak a) (Peak b) = Peak (max a b)

peak :: Peak -> Int
peak (Peak n) = n

main :: IO ()
main = print (peak (Peak 3 <> Peak 7 <> mempty))
```

The body of `mappend` moves to `(<>)`, and `mappend` goes.

```{.haskell example=noncanonical-monoid variant=after staging-options="-Werror=noncanonical-monoid-instances" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude
  (IO, Int, Monoid (mempty), Semigroup ((<>)), fromInteger, max, print)

newtype Peak = Peak Int

instance Semigroup Peak where
  Peak a <> Peak b = Peak (max a b)

instance Monoid Peak where
  mempty = Peak 0

peak :: Peak -> Int
peak (Peak n) = n

main :: IO ()
main = print (peak (Peak 3 <> Peak 7 <> mempty))
```

### Staging with GHC

GHC's `-Werror=noncanonical-monoid-instances` makes its warning an error
with the fork's code, `GHC-50928`.

## Deriving without a strategy

With DeriveAnyClass on, a newtype that derives a class which GHC has no
stock deriving for can take the instance in two ways: from the class's
defaults (`anyclass`) or from the type inside (`newtype`), since GHC2021 and
GHC2024 turn GeneralizedNewtypeDeriving on. Without a strategy GHC takes the
defaults and warns, by default (`-Wderiving-defaults`). In ghc-condensed the
choice is an error, `GHC-20042`.

```{.haskell example=deriving-strategy variant=before ghc=ok staging-options="-Werror=deriving-defaults" ghc-staged=fail:GHC-20042 fork=fail:GHC-20042 run=yes}
{-# LANGUAGE DeriveAnyClass #-}
module Main (main) where

import Prelude (IO, Int, String, fromInteger, putStrLn, show)

class Label a where
  label :: a -> String
  label _ = "unlabelled"

instance Label Int where
  label n = show n

newtype Age = Age Int
  deriving (Label)

main :: IO ()
main = putStrLn (label (Age 3))
```

The strategy that keeps the program's behaviour is `anyclass`, which is
what GHC chose: the program prints `unlabelled`. With `newtype` it would
print `3`, which may be what the author wanted, but is a change to the
program.

```{.haskell example=deriving-strategy variant=after staging-options="-Werror=deriving-defaults" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE DeriveAnyClass #-}
module Main (main) where

import Prelude (IO, Int, String, fromInteger, putStrLn, show)

class Label a where
  label :: a -> String
  label _ = "unlabelled"

instance Label Int where
  label n = show n

newtype Age = Age Int
  deriving anyclass (Label)

main :: IO ()
main = putStrLn (label (Age 3))
```

### Staging with GHC

GHC's `-Werror=deriving-defaults` makes its warning an error with the fork's
code, `GHC-20042`.

## Overlapping instances

Two instances overlap when both match a type, as `Name a` and `Name Bool`
both match `Name Bool`. GHC takes the more specific one if the instances
allow it. OverlappingInstances, long deprecated, allowed it for every
instance of a module. ghc-condensed deletes the extension: an instance
overlaps only by its own pragma.

```{.haskell example=overlapping-instances variant=before ghc=ok staging-options="-Werror=deprecated-flags" ghc-staged=fail:GHC-53692 fork=fail:GHC-46537 run=yes}
{-# LANGUAGE OverlappingInstances #-}
module Main (main) where

import Prelude (Bool (True), IO, String, putStrLn, (>>))

class Name a where
  name :: a -> String

instance Name a where
  name _ = "something"

instance Name Bool where
  name _ = "a truth value"

main :: IO ()
main = putStrLn (name True) >> putStrLn (name 'x')
```

Without the extension the choice is an error, `GHC-43085`, in both
compilers. It is reported where the instance is used, not where it is
declared, so a library can compile and leave the error to the modules that
use it.

```{.haskell example=overlapping-instances variant=halfway staging-options="-Werror=deprecated-flags" ghc-staged=fail:GHC-43085 fork=fail:GHC-43085}
module Main (main) where

import Prelude (Bool (True), IO, String, putStrLn, (>>))

class Name a where
  name :: a -> String

instance Name a where
  name _ = "something"

instance Name Bool where
  name _ = "a truth value"

main :: IO ()
main = putStrLn (name True) >> putStrLn (name 'x')
```

The rewrite marks the general instance `OVERLAPPABLE`, which lets any more
specific instance win. Its counterpart, `OVERLAPPING`, on the specific
instance does the same for that one instance, and serves when the general
instance is in a module that you cannot change.

```{.haskell example=overlapping-instances variant=after staging-options="-Werror=deprecated-flags" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (Bool (True), IO, String, putStrLn, (>>))

class Name a where
  name :: a -> String

instance {-# OVERLAPPABLE #-} Name a where
  name _ = "something"

instance Name Bool where
  name _ = "a truth value"

main :: IO ()
main = putStrLn (name True) >> putStrLn (name 'x')
```

The extension marked every instance of the module, in both ways. A module
with many instances that overlap each other can say exactly that with
`{-# OVERLAPS #-}` on each of them.

### Staging with GHC

OverlappingInstances is in no edition, and GHC deprecates its name.
`-Werror=deprecated-flags` makes GHC reject the pragma, `GHC-53692`, and
once the pragma is deleted GHC gives the fork's error for the instances. GHC
deprecates `-XNoOverlappingInstances` too, so delete an `-X` option where it
is written.

## Incoherent instances

IncoherentInstances went further. In the example, `describe` works for a
list of any element type, so GHC cannot know whether `Name [Bool]` is the
instance that a caller needs. Under the extension it takes `Name [a]` all
the same, and `describe [True]` and `name [True]` give different answers.
ghc-condensed deletes the extension.

```{.haskell example=incoherent-instances variant=before ghc=ok staging-options="-XNoIncoherentInstances" ghc-staged=ok fork=fail:GHC-46537 run=yes}
{-# LANGUAGE IncoherentInstances #-}
module Main (main) where

import Prelude (Bool (True), IO, String, putStrLn, (>>))

class Name a where
  name :: a -> String

instance Name [a] where
  name _ = "a list"

instance Name [Bool] where
  name _ = "truth values"

describe :: [a] -> String
describe xs = name xs

main :: IO ()
main = putStrLn (describe [True]) >> putStrLn (name [True])
```

Without it, both uses are errors.

```{.haskell example=incoherent-instances variant=halfway staging-options="-XNoIncoherentInstances" ghc-staged=fail:GHC-43085 fork=fail:GHC-43085}
module Main (main) where

import Prelude (Bool (True), IO, String, putStrLn, (>>))

class Name a where
  name :: a -> String

instance Name [a] where
  name _ = "a list"

instance Name [Bool] where
  name _ = "truth values"

describe :: [a] -> String
describe xs = name xs

main :: IO ()
main = putStrLn (describe [True]) >> putStrLn (name [True])
```

The rewrite that keeps the program's behaviour marks the specific instance
`INCOHERENT`, which lets GHC and the fork pass over it.

```{.haskell example=incoherent-instances variant=after staging-options="-XNoIncoherentInstances" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (Bool (True), IO, String, putStrLn, (>>))

class Name a where
  name :: a -> String

instance Name [a] where
  name _ = "a list"

instance {-# INCOHERENT #-} Name [Bool] where
  name _ = "truth values"

describe :: [a] -> String
describe xs = name xs

main :: IO ()
main = putStrLn (describe [True]) >> putStrLn (name [True])
```

A better program usually says what it needs,
`describe :: Name [a] => [a] -> String`, with `OVERLAPPING` on the specific
instance. The caller then chooses the instance, and `describe [True]` gives
`truth values`. That changes the output, so make it a commit of its own.

### Staging with GHC

IncoherentInstances is in no edition, so deleting the pragma makes GHC give
the fork's error. `-XNoIncoherentInstances` serves against an `-X` option of
a build tool.

## Putting it together

[A third worked port](../third-worked-port.md) takes one program through
errors of this chapter together with those of its neighbours, in the rounds
in which the fork reports them.
