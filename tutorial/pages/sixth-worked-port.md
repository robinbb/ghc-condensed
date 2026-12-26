---
title: A sixth worked port
summary: >-
  A module with an old header, ported in five rounds: deleted extension
  names, old spellings of warning flags, a pragma below the module line, and
  then the faults that the flags had hidden.
codes:
  - GHC-46537
  - GHC-04924
  - GHC-28007
  - GHC-76037
  - GHC-63397
  - GHC-81995
---

This port follows [the porting loop](porting.md) through a module whose
header has grown over the years. It combines [Pragmas and
options](pragmas-and-options.md) with [Names and
bindings](transformations/bindings.md), [`do`
notation](transformations/do-notation.md) and [Imports and
exports](transformations/imports.md). Three of its five rounds never look
below the imports. The header still tells what the later rounds will find.

## The extensions

ghc-condensed reports `LambdaCase`, and stops.

```{.haskell example=sixth-worked-port variant=before ghc=ok staging-options="-XRebindableSyntax -XLambdaCase -XNamedFieldPuns -XScopedTypeVariables -Werror=deprecated-flags -Werror=misplaced-pragmas -Werror=unrecognised-pragmas -Werror=name-shadowing -Werror=unused-do-bind" ghc-staged=fail:GHC-28007 fork=fail:GHC-46537 run=yes}
{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE LambdaCase, RecordPuns #-}
{-# LANGUAGE ScopedTypeVariables #-}
{-# OPTIONS_GHC -Wall -fno-warn-name-shadowing #-}
{-# OPTIONS_GHC -fno-warn-unused-do-bind -Wmissing-local-sigs #-}
module Main (main) where

{-# LANGUAGE OverloadedStrings #-}

import Data.IORef (IORef, modifyIORef, newIORef, readIORef)
import Prelude
  ( IO, Int, Maybe (Just, Nothing), String, lookup, mapM, putStrLn, show
  , (++), (+), (>>=)
  )

data Item = Item { name :: String, count :: Int }

stock :: String -> Maybe Int
stock name = lookup name [("nail", 12), ("screw", 0)]

status :: Maybe Int -> String
status = \case
  Nothing -> "unknown"
  Just 0 -> "sold out"
  Just n -> show n ++ " left"

add :: IORef Int -> Item -> IO ()
add total Item { name, count } = do
  modifyIORef total (+ count)
  putStrLn (name ++ ": " ++ status (stock name))

main :: IO ()
main = do
  total <- newIORef 0
  mapM (add total) [Item "nail" 3, Item "bolt" 2, Item "screw" 1]
  readIORef total >>= \total -> putStrLn (show total)
```

It would report one name per compilation, so look up all of them at once
([Deleted extension names](pragmas-and-options.md)). `LambdaCase` and
`ScopedTypeVariables` are always on, and go. `RecordPuns` is an old name of
NamedFieldPuns, which is always on too, so it goes as well. The edition,
`Haskell2010`, stays: the fork's puns do not depend on it, nor does its
rule that `stock name`, a variable named like the field `name`, shadows
nothing.

## The warning flags

```{.haskell example=sixth-worked-port variant=second staging-options="-XRebindableSyntax -XLambdaCase -XNamedFieldPuns -XScopedTypeVariables -Werror=deprecated-flags -Werror=misplaced-pragmas -Werror=unrecognised-pragmas -Werror=name-shadowing -Werror=unused-do-bind" ghc-staged=fail:GHC-28007 fork=fail:GHC-04924}
{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -Wall -fno-warn-name-shadowing #-}
{-# OPTIONS_GHC -fno-warn-unused-do-bind -Wmissing-local-sigs #-}
module Main (main) where

{-# LANGUAGE OverloadedStrings #-}

import Data.IORef (IORef, modifyIORef, newIORef, readIORef)
import Prelude
  ( IO, Int, Maybe (Just, Nothing), String, lookup, mapM, putStrLn, show
  , (++), (+), (>>=)
  )

data Item = Item { name :: String, count :: Int }

stock :: String -> Maybe Int
stock name = lookup name [("nail", 12), ("screw", 0)]

status :: Maybe Int -> String
status = \case
  Nothing -> "unknown"
  Just 0 -> "sold out"
  Just n -> show n ++ " left"

add :: IORef Int -> Item -> IO ()
add total Item { name, count } = do
  modifyIORef total (+ count)
  putStrLn (name ++ ": " ++ status (stock name))

main :: IO ()
main = do
  total <- newIORef 0
  mapM (add total) [Item "nail" 3, Item "bolt" 2, Item "screw" 1]
  readIORef total >>= \total -> putStrLn (show total)
```

The fork reports the two `-fno-warn-` spellings. The rewrite does the rest
of the two pragmas as well: `-Wmissing-local-sigs` has a new name, and would
be the next error, `GHC-93741`.

The two flags with the old spelling would not survive the new one, since
both warnings are errors now. Note what they were for before you delete
them: the module shadows a name somewhere, and discards a result.

## A pragma below the module line

```{.haskell example=sixth-worked-port variant=third staging-options="-XRebindableSyntax -XLambdaCase -XNamedFieldPuns -XScopedTypeVariables -Werror=deprecated-flags -Werror=misplaced-pragmas -Werror=unrecognised-pragmas -Werror=name-shadowing -Werror=unused-do-bind" ghc-staged=fail:GHC-28007 fork=fail:GHC-28007}
{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -Wall -Wmissing-local-signatures #-}
module Main (main) where

{-# LANGUAGE OverloadedStrings #-}

import Data.IORef (IORef, modifyIORef, newIORef, readIORef)
import Prelude
  ( IO, Int, Maybe (Just, Nothing), String, lookup, mapM, putStrLn, show
  , (++), (+), (>>=)
  )

data Item = Item { name :: String, count :: Int }

stock :: String -> Maybe Int
stock name = lookup name [("nail", 12), ("screw", 0)]

status :: Maybe Int -> String
status = \case
  Nothing -> "unknown"
  Just 0 -> "sold out"
  Just n -> show n ++ " left"

add :: IORef Int -> Item -> IO ()
add total Item { name, count } = do
  modifyIORef total (+ count)
  putStrLn (name ++ ": " ++ status (stock name))

main :: IO ()
main = do
  total <- newIORef 0
  mapM (add total) [Item "nail" 3, Item "bolt" 2, Item "screw" 1]
  readIORef total >>= \total -> putStrLn (show total)
```

GHC ignored this pragma, so the strings of the program have always been of
type `String`. Moving it into the header, as the message suggests, would
compile the module under an extension that it never had. The pragma is
deleted ([Misplaced pragmas](pragmas-and-options.md)).

## What the header had hidden

The renamer now reads the module, and finds the shadowed name that the
second round announced, beside three names that the syntax needs.

```{.haskell example=sixth-worked-port variant=fourth staging-options="-XRebindableSyntax -XLambdaCase -XNamedFieldPuns -XScopedTypeVariables -Werror=deprecated-flags -Werror=misplaced-pragmas -Werror=unrecognised-pragmas -Werror=name-shadowing -Werror=unused-do-bind" ghc-staged=fail:GHC-76037 fork=fail:GHC-76037,GHC-63397}
{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -Wall -Wmissing-local-signatures #-}
module Main (main) where

import Data.IORef (IORef, modifyIORef, newIORef, readIORef)
import Prelude
  ( IO, Int, Maybe (Just, Nothing), String, lookup, mapM, putStrLn, show
  , (++), (+), (>>=)
  )

data Item = Item { name :: String, count :: Int }

stock :: String -> Maybe Int
stock name = lookup name [("nail", 12), ("screw", 0)]

status :: Maybe Int -> String
status = \case
  Nothing -> "unknown"
  Just 0 -> "sold out"
  Just n -> show n ++ " left"

add :: IORef Int -> Item -> IO ()
add total Item { name, count } = do
  modifyIORef total (+ count)
  putStrLn (name ++ ": " ++ status (stock name))

main :: IO ()
main = do
  total <- newIORef 0
  mapM (add total) [Item "nail" 3, Item "bolt" 2, Item "screw" 1]
  readIORef total >>= \total -> putStrLn (show total)
```

The Prelude's import gets `fromInteger`, `(==)` for the literal pattern `0`,
and `(>>)` ([Syntax uses the names in scope](transformations/imports.md)).
The lambda's `total` gets another name
([Shadowing](transformations/bindings.md)).

## The discarded result

```{.haskell example=sixth-worked-port variant=fifth staging-options="-XRebindableSyntax -XLambdaCase -XNamedFieldPuns -XScopedTypeVariables -Werror=deprecated-flags -Werror=misplaced-pragmas -Werror=unrecognised-pragmas -Werror=name-shadowing -Werror=unused-do-bind" ghc-staged=fail:GHC-81995 fork=fail:GHC-81995}
{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -Wall -Wmissing-local-signatures #-}
module Main (main) where

import Data.IORef (IORef, modifyIORef, newIORef, readIORef)
import Prelude
  ( IO, Int, Maybe (Just, Nothing), String, fromInteger, lookup, mapM
  , putStrLn, show, (++), (+), (==), (>>), (>>=)
  )

data Item = Item { name :: String, count :: Int }

stock :: String -> Maybe Int
stock name = lookup name [("nail", 12), ("screw", 0)]

status :: Maybe Int -> String
status = \case
  Nothing -> "unknown"
  Just 0 -> "sold out"
  Just n -> show n ++ " left"

add :: IORef Int -> Item -> IO ()
add total Item { name, count } = do
  modifyIORef total (+ count)
  putStrLn (name ++ ": " ++ status (stock name))

main :: IO ()
main = do
  total <- newIORef 0
  mapM (add total) [Item "nail" 3, Item "bolt" 2, Item "screw" 1]
  readIORef total >>= \n -> putStrLn (show n)
```

This is what `-fno-warn-unused-do-bind` had hidden. `mapM` becomes `mapM_`
([Discarded results](transformations/do-notation.md)), and ghc-condensed
accepts the module.

```{.haskell example=sixth-worked-port variant=after staging-options="-XRebindableSyntax -XLambdaCase -XNamedFieldPuns -XScopedTypeVariables -Werror=deprecated-flags -Werror=misplaced-pragmas -Werror=unrecognised-pragmas -Werror=name-shadowing -Werror=unused-do-bind" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -Wall -Wmissing-local-signatures #-}
module Main (main) where

import Data.IORef (IORef, modifyIORef, newIORef, readIORef)
import Prelude
  ( IO, Int, Maybe (Just, Nothing), String, fromInteger, lookup, mapM_
  , putStrLn, show, (++), (+), (==), (>>), (>>=)
  )

data Item = Item { name :: String, count :: Int }

stock :: String -> Maybe Int
stock name = lookup name [("nail", 12), ("screw", 0)]

status :: Maybe Int -> String
status = \case
  Nothing -> "unknown"
  Just 0 -> "sold out"
  Just n -> show n ++ " left"

add :: IORef Int -> Item -> IO ()
add total Item { name, count } = do
  modifyIORef total (+ count)
  putStrLn (name ++ ": " ++ status (stock name))

main :: IO ()
main = do
  total <- newIORef 0
  mapM_ (add total) [Item "nail" 3, Item "bolt" 2, Item "screw" 1]
  readIORef total >>= \n -> putStrLn (show n)
```

## Staging the same port with GHC

GHC, under the staging options, starts with the misplaced pragma, and
reports nothing else until it is gone. The old extension name comes next, as
an error of `-Werror=deprecated-flags`. Once it goes, `-XNamedFieldPuns`
keeps this Haskell2010 module's puns accepted, and the variable named like
a field in `stock name`. No option makes GHC reject `LambdaCase`, or the
spelling `-fno-warn-`. That matters more for the flags than for the
extension: a `-fno-warn-` flag in the module overrides the staging option
for its warning, so GHC would then accept the shadowed name and the
discarded result without a word. This is the case that [the porting
loop](porting.md) warns of. Delete the flags of the header first, and let
GHC report what they hid.
