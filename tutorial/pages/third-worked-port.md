---
title: A third worked port
summary: >-
  A program ported in five rounds, most of them the typechecker's: a
  non-canonical monad, a derived Typeable, a missing field with a local
  binding used at two types, and a discarded result with an identity
  conversion.
codes:
  - GHC-22705
  - GHC-90584
  - GHC-20125
  - GHC-83865
  - GHC-81995
  - GHC-04214
---

This port follows [the porting loop](porting.md) through a program with a
small monad of its own, `Tally`, which keeps a running count, and a record,
`Report`, which it fills. It combines the chapters on
[`do` notation](transformations/do-notation.md),
[classes and instances](transformations/classes.md),
[types and signatures](transformations/types.md) and
[records](transformations/records.md). The module names GHC2021, as many
packages do; ghc-condensed accepts the pragma, but not all that the edition
leaves off. Every round shows the whole module, the fork's messages and the
output, which stays the same throughout.

## The renamer: a non-canonical monad

`Applicative` takes `pure` from `Monad`'s `return`. The renamer reports both
halves of the pair and stops there.

```{.haskell example=third-worked-port variant=before ghc=ok staging-options="-XMonoLocalBinds -Werror=noncanonical-monad-instances -Werror=deriving-typeable -Werror=missing-fields -Werror=unused-do-bind -Werror=identities" ghc-staged=fail:GHC-83865 fork=fail:GHC-22705 run=yes}
{-# LANGUAGE GHC2021 #-}
module Main (Report (..), main) where

import Data.Typeable (Typeable)
import Prelude
  ( Applicative (pure, (<*>)), Functor (fmap), IO, Int
  , Monad (return, (>>=)), String, fromInteger, fromIntegral, length
  , putStrLn, show, (+), (++), (>>)
  )

data Report = Report { title :: String, total :: Int, note :: String }
  deriving (Typeable)

newtype Tally a = Tally (Int -> (a, Int))

instance Functor Tally where
  fmap f (Tally g) = Tally (\n -> case g n of (a, m) -> (f a, m))

instance Applicative Tally where
  pure = return
  Tally f <*> Tally g = Tally (\n -> case f n of
    (h, m) -> case g m of (a, k) -> (h a, k))

instance Monad Tally where
  return a = Tally (\n -> (a, n))
  Tally g >>= f = Tally (\n -> case g n of
    (a, m) -> case f a of Tally h -> h m)

add :: Int -> Tally Int
add k = Tally (\n -> (n, n + k))

runTally :: Tally a -> (a, Int)
runTally (Tally f) = f 0

report :: [String] -> Report
report ws = Report { title = part "words" ++ part (length ws), total = n }
  where
    (_, n) = runTally (do
      add (fromIntegral (length ws))
      add 1)
    part x = show x ++ " of " ++ show (length ws) ++ "; "

main :: IO ()
main = putStrLn (title r ++ show (total r))
  where
    r = report ["a", "b", "c"]
```

The body of `return` moves to `pure`, and `return` goes, from the import
list as well
([Non-canonical `Monad` instances](transformations/classes.md)).

## The declarations: a derived `Typeable`

The typechecker checks type declarations, with their deriving clauses,
before any value, so this round reports the `Typeable` clause alone.

```{.haskell example=third-worked-port variant=second staging-options="-XMonoLocalBinds -Werror=noncanonical-monad-instances -Werror=deriving-typeable -Werror=missing-fields -Werror=unused-do-bind -Werror=identities" ghc-staged=fail:GHC-83865 fork=fail:GHC-90584 run=yes}
{-# LANGUAGE GHC2021 #-}
module Main (Report (..), main) where

import Data.Typeable (Typeable)
import Prelude
  ( Applicative (pure, (<*>)), Functor (fmap), IO, Int
  , Monad ((>>=)), String, fromInteger, fromIntegral, length
  , putStrLn, show, (+), (++), (>>)
  )

data Report = Report { title :: String, total :: Int, note :: String }
  deriving (Typeable)

newtype Tally a = Tally (Int -> (a, Int))

instance Functor Tally where
  fmap f (Tally g) = Tally (\n -> case g n of (a, m) -> (f a, m))

instance Applicative Tally where
  pure a = Tally (\n -> (a, n))
  Tally f <*> Tally g = Tally (\n -> case f n of
    (h, m) -> case g m of (a, k) -> (h a, k))

instance Monad Tally where
  Tally g >>= f = Tally (\n -> case g n of
    (a, m) -> case f a of Tally h -> h m)

add :: Int -> Tally Int
add k = Tally (\n -> (n, n + k))

runTally :: Tally a -> (a, Int)
runTally (Tally f) = f 0

report :: [String] -> Report
report ws = Report { title = part "words" ++ part (length ws), total = n }
  where
    (_, n) = runTally (do
      add (fromIntegral (length ws))
      add 1)
    part x = show x ++ " of " ++ show (length ws) ++ "; "

main :: IO ()
main = putStrLn (title r ++ show (total r))
  where
    r = report ["a", "b", "c"]
```

The clause is deleted, and so is the import, which nothing else used
([Derived `Typeable`](transformations/classes.md)).

## The values: a missing field and a local binding

With the declarations accepted, the typechecker reaches `report`, and finds
two errors in it. The construction leaves out `note`. And `part`, which
mentions `ws`, is used both at `String` and at `Int`, which GHC2021 allows
and ghc-condensed does not.

```{.haskell example=third-worked-port variant=third staging-options="-XMonoLocalBinds -Werror=noncanonical-monad-instances -Werror=deriving-typeable -Werror=missing-fields -Werror=unused-do-bind -Werror=identities" ghc-staged=fail:GHC-83865 fork=fail:GHC-20125,GHC-83865 run=yes}
{-# LANGUAGE GHC2021 #-}
module Main (Report (..), main) where

import Prelude
  ( Applicative (pure, (<*>)), Functor (fmap), IO, Int
  , Monad ((>>=)), String, fromInteger, fromIntegral, length
  , putStrLn, show, (+), (++), (>>)
  )

data Report = Report { title :: String, total :: Int, note :: String }

newtype Tally a = Tally (Int -> (a, Int))

instance Functor Tally where
  fmap f (Tally g) = Tally (\n -> case g n of (a, m) -> (f a, m))

instance Applicative Tally where
  pure a = Tally (\n -> (a, n))
  Tally f <*> Tally g = Tally (\n -> case f n of
    (h, m) -> case g m of (a, k) -> (h a, k))

instance Monad Tally where
  Tally g >>= f = Tally (\n -> case g n of
    (a, m) -> case f a of Tally h -> h m)

add :: Int -> Tally Int
add k = Tally (\n -> (n, n + k))

runTally :: Tally a -> (a, Int)
runTally (Tally f) = f 0

report :: [String] -> Report
report ws = Report { title = part "words" ++ part (length ws), total = n }
  where
    (_, n) = runTally (do
      add (fromIntegral (length ws))
      add 1)
    part x = show x ++ " of " ++ show (length ws) ++ "; "

main :: IO ()
main = putStrLn (title r ++ show (total r))
  where
    r = report ["a", "b", "c"]
```

Nothing in the program reads `note`, so it takes a call of `error`, as GHC
gave it ([Missing fields](transformations/records.md)). `part` takes a
signature, for which `Show` joins the import list
([Local bindings used at two types](transformations/types.md)).

## The desugarer: one statement, two errors

The last checks run once the types are right. The statement
`add (fromIntegral (length ws))` discards the count that `add` returns, and
converts an `Int` to an `Int`.

```{.haskell example=third-worked-port variant=fourth staging-options="-XMonoLocalBinds -Werror=noncanonical-monad-instances -Werror=deriving-typeable -Werror=missing-fields -Werror=unused-do-bind -Werror=identities" ghc-staged=fail:GHC-81995,GHC-04214 fork=fail:GHC-81995,GHC-04214 run=yes}
{-# LANGUAGE GHC2021 #-}
module Main (Report (..), main) where

import Prelude
  ( Applicative (pure, (<*>)), Functor (fmap), IO, Int
  , Monad ((>>=)), Show, String, error, fromInteger, fromIntegral, length
  , putStrLn, show, (+), (++), (>>)
  )

data Report = Report { title :: String, total :: Int, note :: String }

newtype Tally a = Tally (Int -> (a, Int))

instance Functor Tally where
  fmap f (Tally g) = Tally (\n -> case g n of (a, m) -> (f a, m))

instance Applicative Tally where
  pure a = Tally (\n -> (a, n))
  Tally f <*> Tally g = Tally (\n -> case f n of
    (h, m) -> case g m of (a, k) -> (h a, k))

instance Monad Tally where
  Tally g >>= f = Tally (\n -> case g n of
    (a, m) -> case f a of Tally h -> h m)

add :: Int -> Tally Int
add k = Tally (\n -> (n, n + k))

runTally :: Tally a -> (a, Int)
runTally (Tally f) = f 0

report :: [String] -> Report
report ws = Report
  { title = part "words" ++ part (length ws)
  , total = n
  , note = error "Report: no note"
  }
  where
    (_, n) = runTally (do
      add (fromIntegral (length ws))
      add 1)
    part :: Show a => a -> String
    part x = show x ++ " of " ++ show (length ws) ++ "; "

main :: IO ()
main = putStrLn (title r ++ show (total r))
  where
    r = report ["a", "b", "c"]
```

`void` discards the result
([Discarded results](transformations/do-notation.md)), and the conversion
goes, with its import
([Identity conversions](transformations/types.md)). ghc-condensed now
accepts the module.

```{.haskell example=third-worked-port variant=after staging-options="-XMonoLocalBinds -Werror=noncanonical-monad-instances -Werror=deriving-typeable -Werror=missing-fields -Werror=unused-do-bind -Werror=identities" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE GHC2021 #-}
module Main (Report (..), main) where

import Data.Functor (void)
import Prelude
  ( Applicative (pure, (<*>)), Functor (fmap), IO, Int
  , Monad ((>>=)), Show, String, error, fromInteger, length
  , putStrLn, show, (+), (++), (>>)
  )

data Report = Report { title :: String, total :: Int, note :: String }

newtype Tally a = Tally (Int -> (a, Int))

instance Functor Tally where
  fmap f (Tally g) = Tally (\n -> case g n of (a, m) -> (f a, m))

instance Applicative Tally where
  pure a = Tally (\n -> (a, n))
  Tally f <*> Tally g = Tally (\n -> case f n of
    (h, m) -> case g m of (a, k) -> (h a, k))

instance Monad Tally where
  Tally g >>= f = Tally (\n -> case g n of
    (a, m) -> case f a of Tally h -> h m)

add :: Int -> Tally Int
add k = Tally (\n -> (n, n + k))

runTally :: Tally a -> (a, Int)
runTally (Tally f) = f 0

report :: [String] -> Report
report ws = Report
  { title = part "words" ++ part (length ws)
  , total = n
  , note = error "Report: no note"
  }
  where
    (_, n) = runTally (do
      void (add (length ws))
      add 1)
    part :: Show a => a -> String
    part x = show x ++ " of " ++ show (length ws) ++ "; "

main :: IO ()
main = putStrLn (title r ++ show (total r))
  where
    r = report ["a", "b", "c"]
```

## Staging the same port with GHC

Under the staging options of the chapters concerned, as the captions name
them, GHC's first compilation reports only `part`, at its use at a second
type. That is a type error to GHC as well, and it hides the warnings that
the options turn into errors, so the port starts there instead: with the
signature written, GHC reports the other faults in one round, since a
warning does not stop its phase. The rewrites are the same, in another
order.
