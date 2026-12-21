---
title: "`do` notation"
summary: >-
  A statement of a do block that throws a result away says so: it takes
  an underscore pattern, void, or the function that returns no result.
flags:
  - -Wunused-do-bind
  - -Wwrong-do-bind
codes:
  - GHC-81995
  - GHC-08838
---

A `do` block runs its statements in order, and the result of each statement
but the last is either bound, `x <- e`, or thrown away. GHC accepts either,
with a warning if it is asked for one; ghc-condensed requires that the
program say that it throws a result away. The names that a `do` block itself
needs, `(>>)` and `(>>=)`, are the subject of
[Imports and exports](imports.md).

## Discarded results

A statement other than the last whose result is not of type `()` discards a
value. GHC reports it under `-Wunused-do-bind` (in `-Wall`); ghc-condensed
makes it an error, `GHC-81995`. In the example, `next` returns the counter's
old value, which the first two calls throw away.

```{.haskell example=discarded-result variant=before ghc=ok staging-options="-Werror=unused-do-bind -Werror=wrong-do-bind" ghc-staged=fail:GHC-81995 fork=fail:GHC-81995 run=yes}
module Main (main) where

import Data.IORef (IORef, atomicModifyIORef', newIORef, readIORef)
import Prelude (IO, Int, fromInteger, print, (+), (>>), (>>=))

next :: IORef Int -> IO Int
next r = atomicModifyIORef' r (\n -> (n + 1, n))

main :: IO ()
main = do
  r <- newIORef 0
  next r
  next r
  readIORef r >>= print
```

Two rewrites say that the result is not wanted, and do the same: `_ <- e`,
which needs `(>>=)` in scope, and `void e`, with `void` from
`Data.Functor`, which needs `(>>)`. Use the form that the code base uses
already.

```{.haskell example=discarded-result variant=after staging-options="-Werror=unused-do-bind -Werror=wrong-do-bind" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.Functor (void)
import Data.IORef (IORef, atomicModifyIORef', newIORef, readIORef)
import Prelude (IO, Int, fromInteger, print, (+), (>>), (>>=))

next :: IORef Int -> IO Int
next r = atomicModifyIORef' r (\n -> (n + 1, n))

main :: IO ()
main = do
  r <- newIORef 0
  void (next r)
  _ <- next r
  readIORef r >>= print
```

### `mapM_` for `mapM`

When the discarded value is the list of results of `mapM`, `forM`,
`sequence` or `replicateM`, the function with an underscore in its name does
the same work and returns `()`: `mapM_`, `forM_`, `sequence_`,
`replicateM_`. It also builds no list of results.

```{.haskell example=discarded-map variant=before ghc=ok staging-options="-Werror=unused-do-bind -Werror=wrong-do-bind" ghc-staged=fail:GHC-81995 fork=fail:GHC-81995 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, mapM, print, putStrLn, (>>))

main :: IO ()
main = do
  mapM print [1, 2, 3 :: Int]
  putStrLn "done"
```

```{.haskell example=discarded-map variant=after staging-options="-Werror=unused-do-bind -Werror=wrong-do-bind" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, mapM_, print, putStrLn, (>>))

main :: IO ()
main = do
  mapM_ print [1, 2, 3 :: Int]
  putStrLn "done"
```

The rewrite changes the call, not only its result, so the whole statement
must be the call: in `mapM f xs >>= g`, `g` uses the list.

### A function without a signature

A function without a signature can have a more general type than its author
meant. Here `twice` accepts an action that returns any type, so its first
`act` discards a value of that unknown type. No statement is at fault: the
signature that the author meant, an action that returns `()`, answers the
error.

```{.haskell example=discarded-by-inference variant=before ghc=ok staging-options="-Werror=unused-do-bind -Werror=wrong-do-bind" ghc-staged=fail:GHC-81995 fork=fail:GHC-81995 run=yes}
module Main (main) where

import Prelude (IO, putStrLn, (>>))

twice act = do
  act
  act

main :: IO ()
main = twice (putStrLn "hello")
```

```{.haskell example=discarded-by-inference variant=after staging-options="-Werror=unused-do-bind -Werror=wrong-do-bind" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn, (>>))

twice :: IO () -> IO ()
twice act = do
  act
  act

main :: IO ()
main = twice (putStrLn "hello")
```

### Staging with GHC

GHC's `-Werror=unused-do-bind` makes its warning about a discarded result an
error with the fork's code, `GHC-81995`.

## A discarded action

A statement whose result is itself an action of the block's monad is almost
always a mistake: the inner action is built and never run. GHC reports it
under `-Wwrong-do-bind`, which is on by default, and ghc-condensed makes it
an error with a code of its own, `GHC-08838`. In the example,
`pure (step 20)` looks as if it stops the block, since `step 20` is
`Nothing`, but the block never consults it.

```{.haskell example=discarded-action variant=before ghc=ok staging-options="-Werror=unused-do-bind -Werror=wrong-do-bind" ghc-staged=fail:GHC-81995 fork=fail:GHC-08838 run=yes}
module Main (main) where

import Prelude
  ( IO, Int, Maybe (Just, Nothing), Ord ((>)), fromInteger, print, pure
  , (+), (>>)
  )

step :: Int -> Maybe Int
step n = if n > 9 then Nothing else Just (n + 1)

main :: IO ()
main = print (do
  pure (step 20)
  step 1)
```

The rewrite that keeps the program's behaviour deletes the statement, which
did nothing. If the inner action was meant to run, the statement is
`_ <- step 20`, and the program then prints `Nothing`: that is a repair of
the program, made in a commit of its own.

```{.haskell example=discarded-action variant=after staging-options="-Werror=unused-do-bind -Werror=wrong-do-bind" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude
  ( IO, Int, Maybe (Just, Nothing), Ord ((>)), fromInteger, print, (+)
  )

step :: Int -> Maybe Int
step n = if n > 9 then Nothing else Just (n + 1)

main :: IO ()
main = print (step 1)
```

In a monad that is a newtype, `IO` among them, the fork reports a discarded
action with the general code, `GHC-81995`.

### Staging with GHC

GHC's `-Werror=wrong-do-bind` makes this warning an error with the fork's
code, `GHC-08838`. With `-Werror=unused-do-bind` beside it, as in the
captions, GHC reports the same statement as a discarded result,
`GHC-81995`; the rewrite is the same.

## Putting it together

[A third worked port](../third-worked-port.md) takes one program through
errors of this chapter together with those of its neighbours, in the rounds
in which the fork reports them.
