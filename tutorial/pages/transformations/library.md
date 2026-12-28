---
title: Library changes
summary: >-
  The partial list functions head, tail, init and last are gone from the
  Prelude and Data.List; a use is rewritten with Data.List.NonEmpty, with
  a pattern match, or with drop.
flags:
  - -Wx-partial
codes:
  - GHC-61689
  - GHC-88464
---

Most of the fork's changes are to the compiler, but a few are to the
libraries that it ships. This chapter treats those.

## `head`, `tail`, `init` and `last`

GHC's Prelude and `Data.List` export `head`, `tail`, `init` and `last`,
which fail at run time on an empty list; GHC warns about uses of all four
under the `x-partial` warning category. ghc-condensed's libraries do not
define the four functions at all: they are absent from `Prelude`,
`Data.List`, `GHC.List` and `GHC.OldList`. An import item that names one is
an error, `GHC-61689` (the module does not export it), and a use under a
whole import is a name not in scope, `GHC-88464`. The functions of the same
names in `Data.List.NonEmpty`, `Data.Text`, `Data.ByteString` and other
libraries are unaffected.

```{.haskell example=head-of-list variant=before ghc=ok staging-options="-Werror=x-partial" ghc-staged=fail:GHC-63394 fork=fail:GHC-61689 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, head, print)

main :: IO ()
main = print (head [1, 2, 3 :: Int])
```

The general rewrite goes through `Data.List.NonEmpty`, whose `head`,
`tail`, `init` and `last` take a list that cannot be empty.
`NE.nonEmpty` returns `Nothing` for an empty list, and `maybe` turns that
case into the error that the old function raised, written out.

```{.haskell example=head-of-list variant=after staging-options="-Werror=x-partial" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import qualified Data.List.NonEmpty as NE
import Prelude (IO, Int, error, fromInteger, maybe, print)

main :: IO ()
main = print (firstOf [1, 2, 3 :: Int])
  where
    firstOf xs =
      maybe (error "Prelude.head: empty list") NE.head (NE.nonEmpty xs)
```

The same shape serves the other three: `NE.tail`, `NE.init` and
`NE.last`, each with its own message.

### The same message on an empty list

All four functions raised an `ErrorCall` whose text names the function in
the Prelude, wherever it was imported from. A program that shows the text
keeps its output when the rewrite's `error` call has the same one. The call
stack is no part of that text, in `show` or in `displayException`; only the
report of an exception that nothing catches prints it, and there it names
the place of the new `error` call.

```{.haskell example=empty-list-message variant=before ghc=ok staging-options="-Werror=x-partial" ghc-staged=fail:GHC-63394 fork=fail:GHC-61689 run=yes}
module Main (main) where

import Control.Exception (ErrorCall, displayException, handle)
import Prelude
  ( IO, Int, head, init, last, length, print, putStrLn, tail, (>>)
  )

attempt :: Int -> IO ()
attempt n =
  handle (\e -> putStrLn (displayException (e :: ErrorCall))) (print n)

none :: [Int]
none = []

main :: IO ()
main = do
  attempt (head none)
  attempt (length (tail none))
  attempt (length (init none))
  attempt (last none)
```

```{.haskell example=empty-list-message variant=after staging-options="-Werror=x-partial" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Control.Exception (ErrorCall, displayException, handle)
import qualified Data.List.NonEmpty as NE
import Prelude
  ( IO, Int, String, error, length, maybe, print, putStrLn, (++), (>>)
  )

attempt :: Int -> IO ()
attempt n =
  handle (\e -> putStrLn (displayException (e :: ErrorCall))) (print n)

none :: [Int]
none = []

partial :: String -> (NE.NonEmpty a -> b) -> [a] -> b
partial name f xs =
  maybe (error ("Prelude." ++ name ++ ": empty list")) f (NE.nonEmpty xs)

main :: IO ()
main = do
  attempt (partial "head" NE.head none)
  attempt (length (partial "tail" NE.tail none))
  attempt (length (partial "init" NE.init none))
  attempt (partial "last" NE.last none)
```

### When the code already knows that the list is not empty

A use often sits where the code has just tested the list. A pattern
match states the test and the access at once, and needs no error at all.

```{.haskell example=head-by-pattern variant=before ghc=ok staging-options="-Werror=x-partial" ghc-staged=fail:GHC-63394 fork=fail:GHC-61689 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, head, null, print)

firstOr :: Int -> [Int] -> Int
firstOr d xs = if null xs then d else head xs

main :: IO ()
main = print (firstOr 0 [7, 8])
```

```{.haskell example=head-by-pattern variant=after staging-options="-Werror=x-partial" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print)

firstOr :: Int -> [Int] -> Int
firstOr d xs = case xs of
  x : _ -> x
  [] -> d

main :: IO ()
main = print (firstOr 0 [7, 8])
```

A pattern reaches only the front of a list. For `last` and `init` after
such a test, a `case` on `NE.nonEmpty` makes the test and gives the
non-empty list to `NE.last` or `NE.init`.

```{.haskell example=last-after-test variant=before ghc=ok staging-options="-Werror=x-partial" ghc-staged=fail:GHC-63394 fork=fail:GHC-61689 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, last, null, print)

lastOr :: Int -> [Int] -> Int
lastOr d xs = if null xs then d else last xs

main :: IO ()
main = print (lastOr 0 [7, 8])
```

```{.haskell example=last-after-test variant=after staging-options="-Werror=x-partial" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import qualified Data.List.NonEmpty as NE
import Prelude (IO, Int, Maybe (Just, Nothing), fromInteger, print)

lastOr :: Int -> [Int] -> Int
lastOr d xs = case NE.nonEmpty xs of
  Just ys -> NE.last ys
  Nothing -> d

main :: IO ()
main = print (lastOr 0 [7, 8])
```

### `drop 1` for `tail`

`drop 1` is total: on an empty list it returns the empty list, where
`tail` failed. It is the rewrite of a `tail` whose list cannot be empty,
or whose program is better served by an empty result than by an error.
Elsewhere it changes what the program does, and the `NE.tail` form keeps
the failure.

```{.haskell example=tail-by-drop variant=before ghc=ok staging-options="-Werror=x-partial" ghc-staged=fail:GHC-63394 fork=fail:GHC-61689 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, tail)

main :: IO ()
main = print (tail [1, 2, 3 :: Int])
```

```{.haskell example=tail-by-drop variant=after staging-options="-Werror=x-partial" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, drop, fromInteger, print)

main :: IO ()
main = print (drop 1 [1, 2, 3 :: Int])
```

### Staging with GHC

GHC's `-Werror=x-partial` makes its warning about these four functions an
error, `GHC-63394`. GHC reports each use, where the fork reports the import
item that names the function (`GHC-61689`), or, under a whole import of the
Prelude, the use itself as a name not in scope (`GHC-88464`). The rewrites
are the same, and GHC accepts each *after* variant under the option.
