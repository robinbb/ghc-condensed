---
title: A fourth worked port
summary: >-
  A program ported in four rounds: an impossible constructor, the
  definition that its deletion leaves unused, four errors of the
  pattern-match checker's round, and the helpers that their rewrites leave
  unused.
codes:
  - GHC-40564
  - GHC-40910
  - GHC-62161
  - GHC-17335
  - GHC-53633
  - GHC-81995
---

This port follows [the porting loop](porting.md) through a program that
labels the events of an account. It combines the later sections of
[Patterns](transformations/patterns.md) and
[Records](transformations/records.md) with
[Names and bindings](transformations/bindings.md) and
[`do` notation](transformations/do-notation.md), and shows how a rewrite
that deletes code leaves more code to delete. Every round shows the whole
module, the fork's messages and the output, which stays the same throughout.

## The typechecker: an impossible constructor

`answer` takes a `Query Int`, and `Owner` makes only a `Query String`. The
typechecker reports the clause, and nothing after it is checked yet.

```{.haskell example=fourth-worked-port variant=before ghc=ok staging-options="-XRebindableSyntax -Werror=inaccessible-code -Werror=unused-top-binds -Werror=overlapping-patterns -Werror=incomplete-record-updates -Werror=incomplete-record-selectors -Werror=unused-do-bind -Werror=unused-imports" ghc-staged=fail:GHC-40564,GHC-62161,GHC-17335,GHC-53633,GHC-81995 fork=fail:GHC-40564 run=yes}
module Main (main) where

import Data.Kind (Type)
import Prelude
  ( Bool (False, True), IO, Int, String, fromInteger, map, mapM, putStrLn
  , show, (*), (++), (>>)
  )

data Event
  = Deposit { amount :: Int }
  | Transfer { amount :: Int, target :: String }
  | Close

data Query :: Type -> Type where
  Balance :: Query Int
  Owner :: Query String

answer :: Query Int -> Int -> Int
answer Balance n = n
answer Owner _ = 0

double :: Event -> Event
double e = e { amount = amount e * 2 }

isTransfer :: Event -> Bool
isTransfer (Transfer _ _) = True
isTransfer _ = False

label :: Event -> String
label Close = "close"
label e | isTransfer e = "to " ++ target e
label e = "amount " ++ show (amount e)
label _ = fallback

fallback :: String
fallback = "unknown"

main :: IO ()
main = do
  mapM putStrLn
    (map label [double (Deposit 5), double (Transfer 3 "ann"), Close])
  putStrLn ("balance " ++ show (answer Balance 10))
```

The clause is deleted
([Inaccessible code](transformations/patterns.md)).

## The unused constructor behind it

That clause held the only use of `Owner`, so the next compilation reports
the constructor.

```{.haskell example=fourth-worked-port variant=second staging-options="-XRebindableSyntax -Werror=inaccessible-code -Werror=unused-top-binds -Werror=overlapping-patterns -Werror=incomplete-record-updates -Werror=incomplete-record-selectors -Werror=unused-do-bind -Werror=unused-imports" ghc-staged=fail:GHC-40910,GHC-62161,GHC-17335,GHC-53633,GHC-81995 fork=fail:GHC-40910 run=yes}
module Main (main) where

import Data.Kind (Type)
import Prelude
  ( Bool (False, True), IO, Int, String, fromInteger, map, mapM, putStrLn
  , show, (*), (++), (>>)
  )

data Event
  = Deposit { amount :: Int }
  | Transfer { amount :: Int, target :: String }
  | Close

data Query :: Type -> Type where
  Balance :: Query Int
  Owner :: Query String

answer :: Query Int -> Int -> Int
answer Balance n = n

double :: Event -> Event
double e = e { amount = amount e * 2 }

isTransfer :: Event -> Bool
isTransfer (Transfer _ _) = True
isTransfer _ = False

label :: Event -> String
label Close = "close"
label e | isTransfer e = "to " ++ target e
label e = "amount " ++ show (amount e)
label _ = fallback

fallback :: String
fallback = "unknown"

main :: IO ()
main = do
  mapM putStrLn
    (map label [double (Deposit 5), double (Transfer 3 "ann"), Close])
  putStrLn ("balance " ++ show (answer Balance 10))
```

The constructor is deleted
([Unused top-level definitions](transformations/bindings.md)).

## The checker: fields, a redundant clause and a discarded result

The module now reaches the last phase, which reports five faults at once:

- `double` updates `amount`, which `Close` does not have, and reads it with
  a selector in the same line.
- `label` reads `target` after the guard `isTransfer e`. The checker does
  not look into `isTransfer`, so it cannot tell that `e` is a transfer.
- The last clause of `label` is redundant.
- `mapM` returns a list that the `do` block discards.

```{.haskell example=fourth-worked-port variant=third staging-options="-XRebindableSyntax -Werror=inaccessible-code -Werror=unused-top-binds -Werror=overlapping-patterns -Werror=incomplete-record-updates -Werror=incomplete-record-selectors -Werror=unused-do-bind -Werror=unused-imports" ghc-staged=fail:GHC-62161,GHC-17335,GHC-53633,GHC-81995 fork=fail:GHC-62161,GHC-17335,GHC-53633,GHC-81995 run=yes}
module Main (main) where

import Data.Kind (Type)
import Prelude
  ( Bool (False, True), IO, Int, String, fromInteger, map, mapM, putStrLn
  , show, (*), (++), (>>)
  )

data Event
  = Deposit { amount :: Int }
  | Transfer { amount :: Int, target :: String }
  | Close

data Query :: Type -> Type where
  Balance :: Query Int

answer :: Query Int -> Int -> Int
answer Balance n = n

double :: Event -> Event
double e = e { amount = amount e * 2 }

isTransfer :: Event -> Bool
isTransfer (Transfer _ _) = True
isTransfer _ = False

label :: Event -> String
label Close = "close"
label e | isTransfer e = "to " ++ target e
label e = "amount " ++ show (amount e)
label _ = fallback

fallback :: String
fallback = "unknown"

main :: IO ()
main = do
  mapM putStrLn
    (map label [double (Deposit 5), double (Transfer 3 "ann"), Close])
  putStrLn ("balance " ++ show (answer Balance 10))
```

The rewrites:

- `double` takes `Close` in a clause of its own, which answers the update
  and the selector together
  ([Updates that may fail](transformations/records.md)).
- `label` matches on `Transfer` in place of the guard and the selector
  ([Selectors that may fail](transformations/records.md)). `amount e` in
  the clause after it needs no change: only a `Deposit` reaches it.
- The redundant clause is deleted
  ([Redundant matches](transformations/patterns.md)).
- `mapM` becomes `mapM_`
  ([Discarded results](transformations/do-notation.md)).

## What the rewrites leave unused

`isTransfer` served only the guard, and `fallback` only the redundant
clause.

```{.haskell example=fourth-worked-port variant=fourth staging-options="-XRebindableSyntax -Werror=inaccessible-code -Werror=unused-top-binds -Werror=overlapping-patterns -Werror=incomplete-record-updates -Werror=incomplete-record-selectors -Werror=unused-do-bind -Werror=unused-imports" ghc-staged=fail:GHC-40910 fork=fail:GHC-40910 run=yes}
module Main (main) where

import Data.Kind (Type)
import Prelude
  ( Bool (False, True), IO, Int, String, error, fromInteger, map, mapM_
  , putStrLn, show, (*), (++), (>>)
  )

data Event
  = Deposit { amount :: Int }
  | Transfer { amount :: Int, target :: String }
  | Close

data Query :: Type -> Type where
  Balance :: Query Int

answer :: Query Int -> Int -> Int
answer Balance n = n

double :: Event -> Event
double Close = error "double: Close has no amount"
double e = e { amount = amount e * 2 }

isTransfer :: Event -> Bool
isTransfer (Transfer _ _) = True
isTransfer _ = False

label :: Event -> String
label Close = "close"
label (Transfer { target = t }) = "to " ++ t
label e = "amount " ++ show (amount e)

fallback :: String
fallback = "unknown"

main :: IO ()
main = do
  mapM_ putStrLn
    (map label [double (Deposit 5), double (Transfer 3 "ann"), Close])
  putStrLn ("balance " ++ show (answer Balance 10))
```

Both definitions are deleted, and with `isTransfer` the last use of `Bool`,
so its import goes in the same rewrite. ghc-condensed now accepts the
module.

```{.haskell example=fourth-worked-port variant=after staging-options="-XRebindableSyntax -Werror=inaccessible-code -Werror=unused-top-binds -Werror=overlapping-patterns -Werror=incomplete-record-updates -Werror=incomplete-record-selectors -Werror=unused-do-bind -Werror=unused-imports" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.Kind (Type)
import Prelude
  ( IO, Int, String, error, fromInteger, map, mapM_
  , putStrLn, show, (*), (++), (>>)
  )

data Event
  = Deposit { amount :: Int }
  | Transfer { amount :: Int, target :: String }
  | Close

data Query :: Type -> Type where
  Balance :: Query Int

answer :: Query Int -> Int -> Int
answer Balance n = n

double :: Event -> Event
double Close = error "double: Close has no amount"
double e = e { amount = amount e * 2 }

label :: Event -> String
label Close = "close"
label (Transfer { target = t }) = "to " ++ t
label e = "amount " ++ show (amount e)

main :: IO ()
main = do
  mapM_ putStrLn
    (map label [double (Deposit 5), double (Transfer 3 "ann"), Close])
  putStrLn ("balance " ++ show (answer Balance 10))
```

## Staging the same port with GHC

Under the staging options of the chapters concerned, as the captions name
them, GHC reports the faults of the first three rounds together, except for
the unused constructor: a warning does not stop a phase, and `Owner` is
still in use while its clause stands. What a rewrite leaves unused appears
only after the rewrite, with GHC as with the fork, so the port ends with the
same round of deletions.
