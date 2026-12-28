---
title: "`do` notation"
summary: >-
  A statement of a do block that throws a result away says so, with an
  underscore pattern, void, or the function that returns no result. There
  are no applicative, recursive or qualified do blocks: the operators,
  or mfix, are written out.
flags:
  - -Wunused-do-bind
  - -Wwrong-do-bind
  - ApplicativeDo
  - RecursiveDo
  - QualifiedDo
codes:
  - GHC-81995
  - GHC-08838
  - GHC-46537
  - GHC-39999
  - GHC-07626
  - GHC-40280
  - GHC-76037
---

A `do` block runs its statements in order, and the result of each statement
but the last is either bound, `x <- e`, or thrown away. GHC accepts either,
with a warning if it is asked for one; ghc-condensed requires that the
program say that it throws a result away. The names that a `do` block itself
needs, `(>>)` and `(>>=)`, are the subject of
[Imports and exports](imports.md). Three extensions that give `do` blocks
other meanings are deleted, and the later sections write them out.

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

Two rewrites say that the result is not wanted: `_ <- e`, which needs
`(>>=)` in scope, and `void e`, with `void` from `Data.Functor`, which needs
`(>>)`. In `IO`, as here, both do the same as the original statement, so use
the form that the code base uses already. In a monad that defines its own
`(>>)`, only `void` is sure to do so, as the next part shows.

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

### A monad with its own `(>>)`

A statement that binds nothing is joined to the rest of its block by `(>>)`,
and `_ <- e` is joined by `(>>=)`. The default `(>>)` calls `(>>=)`, so the
two agree in every monad that leaves `(>>)` alone. A monad may define
`(>>) = (*>)` instead, with a `(*>)` that does something else. `Fetch` in
the example counts rounds of requests: two requests joined by `(*>)` share a
round, and `(>>=)` must wait for the first before it starts the second.

```{.haskell example=discarded-in-batch variant=before ghc=ok staging-options="-Werror=unused-do-bind -Werror=wrong-do-bind" ghc-staged=fail:GHC-81995 fork=fail:GHC-81995 run=yes}
module Main (main) where

import Prelude
  ( Applicative (pure, (*>), (<*>)), Functor (fmap), IO, Int
  , Monad ((>>), (>>=)), String, fromInteger, length, max, print, (+)
  )

-- | A result, and the number of rounds of requests that it takes.
data Fetch a = Fetch Int a

instance Functor Fetch where
  fmap f (Fetch n x) = Fetch n (f x)

-- | Requests that do not depend on each other share a round.
instance Applicative Fetch where
  pure = Fetch 0
  Fetch m f <*> Fetch n x = Fetch (max m n) (f x)

instance Monad Fetch where
  Fetch m x >>= k = case k x of Fetch n y -> Fetch (m + n) y
  (>>) = (*>)

fetch :: String -> Fetch Int
fetch key = Fetch 1 (length key)

warmUp :: Fetch Int
warmUp = do
  fetch "users"
  fetch "orders"

rounds :: Fetch a -> Int
rounds (Fetch n _) = n

main :: IO ()
main = print (rounds warmUp)
```

`void e` changes only the result of `e`, by the monad's `Functor` instance,
and leaves the statement joined by `(>>)`. The program still needs one
round.

```{.haskell example=discarded-in-batch variant=after staging-options="-Werror=unused-do-bind -Werror=wrong-do-bind" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.Functor (void)
import Prelude
  ( Applicative (pure, (*>), (<*>)), Functor (fmap), IO, Int
  , Monad ((>>), (>>=)), String, fromInteger, length, max, print, (+)
  )

-- | A result, and the number of rounds of requests that it takes.
data Fetch a = Fetch Int a

instance Functor Fetch where
  fmap f (Fetch n x) = Fetch n (f x)

-- | Requests that do not depend on each other share a round.
instance Applicative Fetch where
  pure = Fetch 0
  Fetch m f <*> Fetch n x = Fetch (max m n) (f x)

instance Monad Fetch where
  Fetch m x >>= k = case k x of Fetch n y -> Fetch (m + n) y
  (>>) = (*>)

fetch :: String -> Fetch Int
fetch key = Fetch 1 (length key)

warmUp :: Fetch Int
warmUp = do
  void (fetch "users")
  fetch "orders"

rounds :: Fetch a -> Int
rounds (Fetch n _) = n

main :: IO ()
main = print (rounds warmUp)
```

With `_ <- e` the fork accepts the program too, but it needs two rounds, and
prints `2`. No compiler reports the difference.

```{.haskell example=discarded-in-batch-bound variant=changed staging-options="-Werror=unused-do-bind -Werror=wrong-do-bind" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude
  ( Applicative (pure, (*>), (<*>)), Functor (fmap), IO, Int
  , Monad ((>>), (>>=)), String, fromInteger, length, max, print, (+)
  )

-- | A result, and the number of rounds of requests that it takes.
data Fetch a = Fetch Int a

instance Functor Fetch where
  fmap f (Fetch n x) = Fetch n (f x)

-- | Requests that do not depend on each other share a round.
instance Applicative Fetch where
  pure = Fetch 0
  Fetch m f <*> Fetch n x = Fetch (max m n) (f x)

instance Monad Fetch where
  Fetch m x >>= k = case k x of Fetch n y -> Fetch (m + n) y
  (>>) = (*>)

fetch :: String -> Fetch Int
fetch key = Fetch 1 (length key)

warmUp :: Fetch Int
warmUp = do
  _ <- fetch "users"
  fetch "orders"

rounds :: Fetch a -> Int
rounds (Fetch n _) = n

main :: IO ()
main = print (rounds warmUp)
```

Before you write `_ <- e`, therefore, look at the `Monad` instance of the
block's monad. If it does not define `(>>)`, the rewrite is exact. If it
does, or if the code is written for any monad (`Monad m =>`), write `void`.
The fork's message suggests `_ <- e` whatever the monad.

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

It can also change how the actions are joined. `mapM`, `forM` and `sequence`
use the `Applicative` methods, and `mapM_`, `forM_` and `sequence_` use
`(>>)`. A monad like `Fetch` above, but without its line `(>>) = (*>)`,
fetches a list in one round with `mapM` and in one round for each element
with `mapM_`. In such a monad write `void (mapM f xs)`, or use `traverse_`
or `sequenceA_` from `Data.Foldable`, which use `(*>)`.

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

## Applicative `do` blocks

Under ApplicativeDo, GHC compiles a `do` block whose statements do not use
each other's results with `<$>` and `<*>`, so the block needs only an
`Applicative`. ghc-condensed deletes the extension: every `do` block uses
`>>=` and `>>`, and needs a `Monad`. `Check` in the example collects every
error, and has no `Monad` instance.

```{.haskell example=applicative-do variant=before ghc=ok staging-options="-XNoApplicativeDo" ghc-staged=ok fork=fail:GHC-46537 run=yes}
{-# LANGUAGE ApplicativeDo #-}
module Main (main) where

import Prelude
  ( Applicative (pure, (<*>)), Functor (fmap), IO, Int, String, print, (++)
  , (>>=)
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

both :: Check Int -> Check Int -> Check (Int, Int)
both a b = do
  x <- a
  y <- b
  pure (x, y)

errors :: Check a -> [String]
errors (Failed es) = es
errors (Passed _) = []

main :: IO ()
main = print (errors (both (Failed ["no name"]) (Failed ["no age"])))
```

With the pragma deleted and `(>>=)` imported, both compilers report the
instance that is missing.

```{.haskell example=applicative-do variant=halfway staging-options="-XNoApplicativeDo" ghc-staged=fail:GHC-39999 fork=fail:GHC-39999}
module Main (main) where

import Prelude
  ( Applicative (pure, (<*>)), Functor (fmap), IO, Int, String, print, (++)
  , (>>=)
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

both :: Check Int -> Check Int -> Check (Int, Int)
both a b = do
  x <- a
  y <- b
  pure (x, y)

errors :: Check a -> [String]
errors (Failed es) = es
errors (Passed _) = []

main :: IO ()
main = print (errors (both (Failed ["no name"]) (Failed ["no age"])))
```

The rewrite says in the source what the extension did: a function of the
bound variables, `<$>`, and one `<*>` between each two statements.

```{.haskell example=applicative-do variant=after staging-options="-XNoApplicativeDo" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude
  ( Applicative (pure, (<*>)), Functor (fmap), IO, Int, String, print, (++)
  , (<$>)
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

both :: Check Int -> Check Int -> Check (Int, Int)
both a b = (,) <$> a <*> b

errors :: Check a -> [String]
errors (Failed es) = es
errors (Passed _) = []

main :: IO ()
main = print (errors (both (Failed ["no name"]) (Failed ["no age"])))
```

Do not add a `Monad` instance to make the block compile. It is accepted, but
this version prints `["no name"]` alone: `>>=` cannot look at the second
check once the first has failed.

```{.haskell example=applicative-do variant=monadic staging-options="-XNoApplicativeDo" fork=ok}
module Main (main) where

import Prelude
  ( Applicative (pure, (<*>)), Functor (fmap), IO, Int, Monad ((>>=))
  , String, print, (++)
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

instance Monad Check where
  Failed es >>= _ = Failed es
  Passed a >>= f = f a

both :: Check Int -> Check Int -> Check (Int, Int)
both a b = do
  x <- a
  y <- b
  pure (x, y)

errors :: Check a -> [String]
errors (Failed es) = es
errors (Passed _) = []

main :: IO ()
main = print (errors (both (Failed ["no name"]) (Failed ["no age"])))
```

The same danger is silent where the type has a `Monad` instance already. The
block then compiles as soon as the pragma is gone, and runs its statements
one after the other. That is no change for a type whose `<*>` does what
`>>=` does, and a real one for a type whose `<*>` does more, such as
collecting errors or running both sides at once. So look at every `do` block
of a module that turned ApplicativeDo on, not only at those that an error
names.

### Staging with GHC

The extension is in no edition, so it is off in GHC too unless a pragma, a
Cabal file or an option names it. Delete those, and GHC compiles every `do`
block as the fork does. `-XNoApplicativeDo` after a build tool's own options
turns off an `-X` option that you cannot delete, but not a module's pragma.

## Recursive `do` blocks

RecursiveDo gives `do` blocks a `rec` statement, whose bindings may use each
other, and an `mdo` block, in which every binding may. ghc-condensed deletes
the extension and both forms; `rec` and `mdo` are ordinary names.

```{.haskell example=recursive-do variant=before ghc=ok staging-options="-XNoRecursiveDo" ghc-staged=ok fork=fail:GHC-46537 run=yes}
{-# LANGUAGE RecursiveDo #-}
module Main (main) where

import Control.Monad.Fix (mfix)
import Prelude (IO, Int, fromInteger, print, pure, return, take, (>>=))

ones :: IO [Int]
ones = do
  rec
    xs <- pure (1 : ys)
    ys <- pure (2 : xs)
  pure xs

main :: IO ()
main = ones >>= \xs -> print (take 5 xs)
```

Without the pragma the `rec` line is a parse error, `GHC-07626`, in both
compilers. The rewrite calls `mfix`, which `rec` stood for. Its argument is
a function of the variables that the group defines, taken as one lazy tuple,
and it returns the same tuple.

```{.haskell example=recursive-do variant=after staging-options="-XNoRecursiveDo" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Control.Monad.Fix (mfix)
import Prelude (IO, Int, fromInteger, print, pure, take, (>>=))

ones :: IO [Int]
ones = do
  (xs, _) <- mfix (\ ~(xs, ys) -> do
    xs' <- pure (1 : ys)
    ys' <- pure (2 : xs)
    pure (xs', ys'))
  pure xs

main :: IO ()
main = ones >>= \xs -> print (take 5 xs)
```

Three details matter:

- The tuple pattern is lazy, `~(xs, ys)`. A strict one would ask for the
  result before it exists, and the program would fail or loop.
- The inner names differ from the lambda's, since shadowing is an error
  ([Names and bindings](bindings.md)).
- The tuple holds each variable that a later statement or the group itself
  uses, and the outer pattern takes a wildcard for one that only the group
  uses.

For an `mdo` block, find the smallest group of statements that use each
other's results, and rewrite that group alone. The type needs a `MonadFix`
instance, as it did for `rec`.

### Staging with GHC

RecursiveDo is in no edition, so deleting the pragma is the whole of the
staging. GHC then reports the parse error that the fork reports.
`-XNoRecursiveDo` serves against an `-X` option of a build tool.

## Qualified `do` blocks

Under QualifiedDo, `M.do` starts a block that uses the operations of module
`M`, whatever the block's type. ghc-condensed deletes the extension. `Lines`
in the example exports a `(>>)` that joins two strings.

```{.haskell example=qualified-do variant=before ghc=ok staging-options="-XNoQualifiedDo" ghc-staged=ok fork=fail:GHC-46537 run=yes}
module Lines ((>>)) where

import Prelude (String, (++))

(>>) :: String -> String -> String
a >> b = a ++ "\n" ++ b
```

```{.haskell example=qualified-do variant=before ghc=ok staging-options="-XNoQualifiedDo" ghc-staged=ok fork=fail:GHC-46537 run=yes}
{-# LANGUAGE QualifiedDo #-}
module Main (main) where

import qualified Lines
import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn (Lines.do
  "first"
  "second")
```

Without the pragma, GHC and the fork both take `Lines.do` for a name. Their
codes differ, as the captions show.

```{.haskell example=qualified-do variant=halfway staging-options="-XNoQualifiedDo" ghc-staged=fail:GHC-40280 fork=fail:GHC-76037}
module Lines ((>>)) where

import Prelude (String, (++))

(>>) :: String -> String -> String
a >> b = a ++ "\n" ++ b
```

```{.haskell example=qualified-do variant=halfway staging-options="-XNoQualifiedDo" ghc-staged=fail:GHC-40280 fork=fail:GHC-76037}
module Main (main) where

import qualified Lines
import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn (Lines.do
  "first"
  "second")
```

The rewrite that works in every module writes the operators out, as the
desugarer did: each statement that binds nothing becomes a `M.>>`, and each
`x <- e` a `e M.>>= \x ->`.

```{.haskell example=qualified-do variant=after staging-options="-XNoQualifiedDo" ghc-staged=ok fork=ok run=yes}
module Lines ((>>)) where

import Prelude (String, (++))

(>>) :: String -> String -> String
a >> b = a ++ "\n" ++ b
```

```{.haskell example=qualified-do variant=after staging-options="-XNoQualifiedDo" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import qualified Lines
import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn ("first" Lines.>> "second")
```

When every `do` block of the module uses the same operations, there is a
shorter one. ghc-condensed's plain `do` uses the operators in scope
([Imports and exports](imports.md)), so the module imports the operators of
`Lines` by name, and none from the Prelude.

```{.haskell example=qualified-do-unqualified variant=after staging-options="-XRebindableSyntax" ghc-staged=ok fork=ok run=yes}
module Lines ((>>)) where

import Prelude (String, (++))

(>>) :: String -> String -> String
a >> b = a ++ "\n" ++ b
```

```{.haskell example=qualified-do-unqualified variant=after staging-options="-XRebindableSyntax" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Lines ((>>))
import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn (do
  "first"
  "second")
```

### Staging with GHC

QualifiedDo is in no edition, so deleting the pragma is enough, and
`-XNoQualifiedDo` serves against an `-X` option. The first rewrite then
means the same in GHC. The second does so only under `-XRebindableSyntax`.
Without it, GHC still compiles that example, whose text it takes for a `do`
block over lists, and the program prints something else.

## Putting it together

[A third worked port](../third-worked-port.md) takes one program through
errors of this chapter together with those of its neighbours, in the rounds
in which the fork reports them.
