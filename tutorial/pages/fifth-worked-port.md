---
title: A fifth worked port
summary: >-
  A program that uses three deleted extensions, ported in six rounds: the
  pragma, a pattern that no longer parses, a composition without spaces, a
  do block that needs a monad that does not exist, and a literal that
  overflows.
codes:
  - GHC-46537
  - GHC-07626
  - GHC-47082
  - GHC-76037
  - GHC-63397
  - GHC-97441
---

This port follows [the porting loop](porting.md) through a program that
checks and prints the settings of a picture. It combines [Syntax and
literals](transformations/syntax.md), [`do`
notation](transformations/do-notation.md) and
[Patterns](transformations/patterns.md) with [Names and
bindings](transformations/bindings.md) and [Imports and
exports](transformations/imports.md). It shows three things that a program
with deleted extensions has in common: the rounds are many, since the parser
stops at its first error; a pragma tells which sections to read before any
error does; and the fork's hint can name the wrong repair.

## The pragma

ghc-condensed reports the first extension that it does not have, and reads
nothing further.

```{.haskell example=fifth-worked-port variant=before ghc=ok staging-options="-XRebindableSyntax -XNoApplicativeDo -XNoNPlusKPatterns -XNoNumDecimals -Werror=operator-whitespace-ext-conflict -Werror=name-shadowing -Werror=overflowed-literals" ghc-staged=fail:GHC-76037 fork=fail:GHC-46537 run=yes}
{-# LANGUAGE ApplicativeDo, NPlusKPatterns, NumDecimals #-}
module Main (main) where

import Data.Word (Word8)
import Prelude
  ( Applicative (pure, (<*>)), Functor (fmap), IO, Int, String, fromInteger
  , fromIntegral, mapM_, otherwise, putStrLn, show, unwords, (++), (-)
  , (.), (==), (>), (>=)
  )

data Check a = Failed [String] | Passed a

instance Functor Check where
  fmap _ (Failed es) = Failed es
  fmap f (Passed a) = Passed (f a)

instance Applicative Check where
  pure = Passed
  Failed es <*> Failed fs = Failed (es ++ fs)
  Failed es <*> Passed _ = Failed es
  Passed f <*> c = fmap f c

data Settings = Settings Int Word8

limit :: Int
limit = 2.5e3

atMost :: String -> Int -> Int -> Check Int
atMost name limit n
  | n > limit = Failed [name]
  | otherwise = Passed n

shade :: Int -> Word8
shade 0 = 255
shade (n + 2) = fromIntegral n
shade _ = 256

settings :: Int -> Int -> Check Settings
settings width depth = do
  w <- atMost "width" limit width
  d <- atMost "depth" 12 depth
  pure (Settings w (shade d))

render :: Check Settings -> String
render (Failed es) = "too large: " ++ unwords es
render (Passed (Settings w s)) = show w ++ " " ++ show s

main :: IO ()
main = mapM_ (putStrLn.render)
  [settings 3000 20, settings 640 1, settings 800 7]
```

The pragma goes, all three names at once. Before deleting it, note what it
says: the module may hold a `do` block without a monad ([Applicative `do`
blocks](transformations/do-notation.md)), an `n+k` pattern ([n+k
patterns](transformations/patterns.md)) and an integer written as a fraction
([Integers with a decimal point or an exponent](transformations/syntax.md)).

## The parser: an n+k pattern

```{.haskell example=fifth-worked-port variant=second staging-options="-XRebindableSyntax -XNoApplicativeDo -XNoNPlusKPatterns -XNoNumDecimals -Werror=operator-whitespace-ext-conflict -Werror=name-shadowing -Werror=overflowed-literals" ghc-staged=fail:GHC-07626 fork=fail:GHC-07626}
module Main (main) where

import Data.Word (Word8)
import Prelude
  ( Applicative (pure, (<*>)), Functor (fmap), IO, Int, String, fromInteger
  , fromIntegral, mapM_, otherwise, putStrLn, show, unwords, (++), (-)
  , (.), (==), (>), (>=)
  )

data Check a = Failed [String] | Passed a

instance Functor Check where
  fmap _ (Failed es) = Failed es
  fmap f (Passed a) = Passed (f a)

instance Applicative Check where
  pure = Passed
  Failed es <*> Failed fs = Failed (es ++ fs)
  Failed es <*> Passed _ = Failed es
  Passed f <*> c = fmap f c

data Settings = Settings Int Word8

limit :: Int
limit = 2.5e3

atMost :: String -> Int -> Int -> Check Int
atMost name limit n
  | n > limit = Failed [name]
  | otherwise = Passed n

shade :: Int -> Word8
shade 0 = 255
shade (n + 2) = fromIntegral n
shade _ = 256

settings :: Int -> Int -> Check Settings
settings width depth = do
  w <- atMost "width" limit width
  d <- atMost "depth" 12 depth
  pure (Settings w (shade d))

render :: Check Settings -> String
render (Failed es) = "too large: " ++ unwords es
render (Passed (Settings w s)) = show w ++ " " ++ show s

main :: IO ()
main = mapM_ (putStrLn.render)
  [settings 3000 20, settings 640 1, settings 800 7]
```

The clause binds the number itself and tests it with a guard. The last
clause of `shade` becomes the guard's alternative.

## The parser: a composition without spaces

The `n+k` pattern hid a second fault of the parser's round.

```{.haskell example=fifth-worked-port variant=third staging-options="-XRebindableSyntax -XNoApplicativeDo -XNoNPlusKPatterns -XNoNumDecimals -Werror=operator-whitespace-ext-conflict -Werror=name-shadowing -Werror=overflowed-literals" ghc-staged=fail:GHC-76037 fork=fail:GHC-47082}
module Main (main) where

import Data.Word (Word8)
import Prelude
  ( Applicative (pure, (<*>)), Functor (fmap), IO, Int, String, fromInteger
  , fromIntegral, mapM_, otherwise, putStrLn, show, unwords, (++), (-)
  , (.), (==), (>), (>=)
  )

data Check a = Failed [String] | Passed a

instance Functor Check where
  fmap _ (Failed es) = Failed es
  fmap f (Passed a) = Passed (f a)

instance Applicative Check where
  pure = Passed
  Failed es <*> Failed fs = Failed (es ++ fs)
  Failed es <*> Passed _ = Failed es
  Passed f <*> c = fmap f c

data Settings = Settings Int Word8

limit :: Int
limit = 2.5e3

atMost :: String -> Int -> Int -> Check Int
atMost name limit n
  | n > limit = Failed [name]
  | otherwise = Passed n

shade :: Int -> Word8
shade 0 = 255
shade n
  | n >= 2 = fromIntegral (n - 2)
  | otherwise = 256

settings :: Int -> Int -> Check Settings
settings width depth = do
  w <- atMost "width" limit width
  d <- atMost "depth" 12 depth
  pure (Settings w (shade d))

render :: Check Settings -> String
render (Failed es) = "too large: " ++ unwords es
render (Passed (Settings w s)) = show w ++ " " ++ show s

main :: IO ()
main = mapM_ (putStrLn.render)
  [settings 3000 20, settings 640 1, settings 800 7]
```

`putStrLn.render` gets its spaces ([Composition without
spaces](transformations/syntax.md)).

## The renamer: names that should not be imported

```{.haskell example=fifth-worked-port variant=fourth staging-options="-XRebindableSyntax -XNoApplicativeDo -XNoNPlusKPatterns -XNoNumDecimals -Werror=operator-whitespace-ext-conflict -Werror=name-shadowing -Werror=overflowed-literals" ghc-staged=fail:GHC-76037 fork=fail:GHC-76037,GHC-63397}
module Main (main) where

import Data.Word (Word8)
import Prelude
  ( Applicative (pure, (<*>)), Functor (fmap), IO, Int, String, fromInteger
  , fromIntegral, mapM_, otherwise, putStrLn, show, unwords, (++), (-)
  , (.), (==), (>), (>=)
  )

data Check a = Failed [String] | Passed a

instance Functor Check where
  fmap _ (Failed es) = Failed es
  fmap f (Passed a) = Passed (f a)

instance Applicative Check where
  pure = Passed
  Failed es <*> Failed fs = Failed (es ++ fs)
  Failed es <*> Passed _ = Failed es
  Passed f <*> c = fmap f c

data Settings = Settings Int Word8

limit :: Int
limit = 2.5e3

atMost :: String -> Int -> Int -> Check Int
atMost name limit n
  | n > limit = Failed [name]
  | otherwise = Passed n

shade :: Int -> Word8
shade 0 = 255
shade n
  | n >= 2 = fromIntegral (n - 2)
  | otherwise = 256

settings :: Int -> Int -> Check Settings
settings width depth = do
  w <- atMost "width" limit width
  d <- atMost "depth" 12 depth
  pure (Settings w (shade d))

render :: Check Settings -> String
render (Failed es) = "too large: " ++ unwords es
render (Passed (Settings w s)) = show w ++ " " ++ show s

main :: IO ()
main = mapM_ (putStrLn . render)
  [settings 3000 20, settings 640 1, settings 800 7]
```

The renamer reports four faults. Three are about names that are not in
scope, and the messages suggest importing them from the Prelude, which is
what a port usually does. Here it would be wrong each time:

- `fromRational` is asked for by `2.5e3`, the value of an `Int`. The literal
  becomes `2500`.
- `(>>=)` is asked for, twice, by the `do` block of `settings`, whose type
  `Check` has no `Monad` instance, and could not have one that collects
  every error. The block becomes `<$>` and `<*>`.

The fourth is a parameter named `limit`, like the top-level definition. The
parameter is renamed ([Shadowing](transformations/bindings.md)).

## The checker: a literal that overflows

```{.haskell example=fifth-worked-port variant=fifth staging-options="-XRebindableSyntax -XNoApplicativeDo -XNoNPlusKPatterns -XNoNumDecimals -Werror=operator-whitespace-ext-conflict -Werror=name-shadowing -Werror=overflowed-literals" ghc-staged=fail:GHC-97441 fork=fail:GHC-97441}
module Main (main) where

import Data.Word (Word8)
import Prelude
  ( Applicative (pure, (<*>)), Functor (fmap), IO, Int, String, fromInteger
  , fromIntegral, mapM_, otherwise, putStrLn, show, unwords, (++), (-)
  , (.), (<$>), (==), (>), (>=)
  )

data Check a = Failed [String] | Passed a

instance Functor Check where
  fmap _ (Failed es) = Failed es
  fmap f (Passed a) = Passed (f a)

instance Applicative Check where
  pure = Passed
  Failed es <*> Failed fs = Failed (es ++ fs)
  Failed es <*> Passed _ = Failed es
  Passed f <*> c = fmap f c

data Settings = Settings Int Word8

limit :: Int
limit = 2500

atMost :: String -> Int -> Int -> Check Int
atMost name most n
  | n > most = Failed [name]
  | otherwise = Passed n

shade :: Int -> Word8
shade 0 = 255
shade n
  | n >= 2 = fromIntegral (n - 2)
  | otherwise = 256

settings :: Int -> Int -> Check Settings
settings width depth =
  (\w d -> Settings w (shade d))
    <$> atMost "width" limit width
    <*> atMost "depth" 12 depth

render :: Check Settings -> String
render (Failed es) = "too large: " ++ unwords es
render (Passed (Settings w s)) = show w ++ " " ++ show s

main :: IO ()
main = mapM_ (putStrLn . render)
  [settings 3000 20, settings 640 1, settings 800 7]
```

256 does not fit a `Word8`. GHC wrapped it to 0, as the line `640 0` of the
output shows, so the port writes 0. The author probably meant 255; that
repair changes the output, and belongs in a commit of its own ([Literals
that do not fit their type](transformations/syntax.md)).

```{.haskell example=fifth-worked-port variant=after staging-options="-XRebindableSyntax -XNoApplicativeDo -XNoNPlusKPatterns -XNoNumDecimals -Werror=operator-whitespace-ext-conflict -Werror=name-shadowing -Werror=overflowed-literals" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.Word (Word8)
import Prelude
  ( Applicative (pure, (<*>)), Functor (fmap), IO, Int, String, fromInteger
  , fromIntegral, mapM_, otherwise, putStrLn, show, unwords, (++), (-)
  , (.), (<$>), (==), (>), (>=)
  )

data Check a = Failed [String] | Passed a

instance Functor Check where
  fmap _ (Failed es) = Failed es
  fmap f (Passed a) = Passed (f a)

instance Applicative Check where
  pure = Passed
  Failed es <*> Failed fs = Failed (es ++ fs)
  Failed es <*> Passed _ = Failed es
  Passed f <*> c = fmap f c

data Settings = Settings Int Word8

limit :: Int
limit = 2500

atMost :: String -> Int -> Int -> Check Int
atMost name most n
  | n > most = Failed [name]
  | otherwise = Passed n

shade :: Int -> Word8
shade 0 = 255
shade n
  | n >= 2 = fromIntegral (n - 2)
  | otherwise = 0

settings :: Int -> Int -> Check Settings
settings width depth =
  (\w d -> Settings w (shade d))
    <$> atMost "width" limit width
    <*> atMost "depth" 12 depth

render :: Check Settings -> String
render (Failed es) = "too large: " ++ unwords es
render (Passed (Settings w s)) = show w ++ " " ++ show s

main :: IO ()
main = mapM_ (putStrLn . render)
  [settings 3000 20, settings 640 1, settings 800 7]
```

## Staging the same port with GHC

The staging options do not help before the pragma is gone, since a pragma
overrides them: under the options, GHC reports the *before* variant only
because `-XRebindableSyntax` makes the applicative `do` block ask for names
too. From the second round on, GHC reports what the fork reports, with two
differences. No option reports the composition without spaces, so GHC goes
on to the renamer in the third round. In the fourth it leaves the shadowed
name out, since the errors come first and hide a warning.

Without `-XRebindableSyntax`, GHC would report not the missing names but the
missing instances behind them, `GHC-39999`, which here point more directly
at the right repairs.
