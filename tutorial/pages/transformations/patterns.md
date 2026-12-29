---
title: Patterns
summary: >-
  Every match must cover every case. A match that can fail is an error,
  whatever its shape (equations, case alternatives, guards, lambdas,
  pattern bindings, lazy patterns), and is rewritten with the alternative
  that the program lacked. A clause that can never match, and a match too
  large to check, are errors too, and there are no n+k patterns.
flags:
  - -Wincomplete-patterns
  - -Wincomplete-uni-patterns
  - -Woverlapping-patterns
  - -Winaccessible-code
  - -fmax-pmcheck-models
  - NPlusKPatterns
codes:
  - GHC-62161
  - GHC-83865
  - GHC-53633
  - GHC-94210
  - GHC-40564
  - GHC-28129
  - GHC-61505
  - GHC-63397
  - GHC-46537
  - GHC-07626
  - GHC-37316
  - GHC-50841
---

GHC's pattern-match checker runs after the typechecker and reports a
match that can fail as a warning, when asked to (`-Wincomplete-patterns`
and `-Wincomplete-uni-patterns`, both in `-Wall`). In ghc-condensed a
match that can fail is an error, `GHC-62161`, for every shape on this
page, and `-w` does not silence it. A clause that can never match is an
error as well. The checker reports only once the module has no error from an
earlier phase, so these errors often appear late in a port
([The porting loop](../porting.md)).

## A match that can fail

GHC accepts a function whose equations do not cover every value of their
arguments' types; the program fails at run time if it meets a value that
no equation matches. In ghc-condensed such a match is an error: the
`-Wincomplete-patterns` flag is deleted, and its check always applies.

```{.haskell example=incomplete-equation variant=before ghc=ok staging-options="-Werror=incomplete-patterns" ghc-staged=fail:GHC-62161 fork=fail:GHC-62161 run=yes}
module Main (main) where

import Prelude (IO, Int, Maybe (Just), fromInteger, print)

fromJust' :: Maybe Int -> Int
fromJust' (Just n) = n

main :: IO ()
main = print (fromJust' (Just 3))
```

The rewrite adds the missing case. When the program has a real answer for
it, that answer is the rewrite. When it has none, the new equation calls
`error`, and the program stops where it stopped before, with the same exit
status and the same standard output. The exception is not the same:
`error` raises an `ErrorCall`, where the failed match raised a
`PatternMatchFail`. The message on standard error changes with it, and a
handler for `PatternMatchFail` no longer catches the failure ("Keeping the
exception", below).

```{.haskell example=incomplete-equation variant=after staging-options="-Werror=incomplete-patterns" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, Maybe (Just, Nothing), error, fromInteger, print)

fromJust' :: Maybe Int -> Int
fromJust' (Just n) = n
fromJust' Nothing = error "fromJust': Nothing"

main :: IO ()
main = print (fromJust' (Just 3))
```

Do not add the missing case after an equation whose pattern matches every
value, such as a bare variable or a wildcard: the new equation can never
be reached, and a redundant match is an error of its own, `GHC-53633`
("Redundant matches", below).

```{.haskell example=redundant-after-wildcard variant=wrong staging-options="-Werror=overlapping-patterns" ghc-staged=fail:GHC-53633 fork=fail:GHC-53633}
module Main (main) where

import Prelude (IO, Int, Maybe (Just, Nothing), error, fromInteger, print)

orZero :: Maybe Int -> Int
orZero (Just n) = n
orZero _ = 0
orZero Nothing = error "orZero: Nothing"

main :: IO ()
main = print (orZero (Just 3))
```

### Keeping the exception

A program that catches the failed match needs the old exception. In
ghc-condensed a match raises `PatternMatchFail` only where a `COMPLETE`
pragma that the checker cannot verify, chiefly one over opaque pattern
synonyms, claims more than its members cover ("Pattern synonyms", below),
but `Control.Exception` still exports the type, and the new equation can
throw it.

```{.haskell example=caught-match-failure variant=before ghc=ok staging-options="-Werror=incomplete-patterns" ghc-staged=fail:GHC-62161 fork=fail:GHC-62161 run=yes}
module Main (main) where

import Control.Exception (PatternMatchFail (PatternMatchFail), handle)
import Prelude
  ( IO, Int, Maybe (Just, Nothing), fromInteger, print, putStrLn, (>>)
  )

fromJust' :: Maybe Int -> Int
fromJust' (Just n) = n

main :: IO ()
main = do
  print (fromJust' (Just 3))
  handle
    (\(PatternMatchFail _) -> putStrLn "no value")
    (print (fromJust' Nothing))
```

With `error` in the new equation, the program compiles, but the handler
no longer catches the failure, and the program stops after its first line.

```{.haskell example=uncaught-error-call variant=changed staging-options="-Werror=incomplete-patterns" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Control.Exception (PatternMatchFail (PatternMatchFail), handle)
import Prelude
  ( IO, Int, Maybe (Just, Nothing), error, fromInteger, print, putStrLn
  , (>>)
  )

fromJust' :: Maybe Int -> Int
fromJust' (Just n) = n
fromJust' Nothing = error "fromJust': Nothing"

main :: IO ()
main = do
  print (fromJust' (Just 3))
  handle
    (\(PatternMatchFail _) -> putStrLn "no value")
    (print (fromJust' Nothing))
```

The rewrite throws `PatternMatchFail` instead, with `throw`, and the
handler catches it as before.

```{.haskell example=caught-match-failure variant=after staging-options="-Werror=incomplete-patterns" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Control.Exception
  (PatternMatchFail (PatternMatchFail), handle, throw)
import Prelude
  ( IO, Int, Maybe (Just, Nothing), fromInteger, print, putStrLn, (>>)
  )

fromJust' :: Maybe Int -> Int
fromJust' (Just n) = n
fromJust' Nothing = throw (PatternMatchFail "fromJust': Nothing")

main :: IO ()
main = do
  print (fromJust' (Just 3))
  handle
    (\(PatternMatchFail _) -> putStrLn "no value")
    (print (fromJust' Nothing))
```

Where nothing catches it, the exception's report on standard error is
still not the old one: its message is the one that the `throw` gives, and
its call stack names the place of the `throw`. A failed record selector
raised `RecSelError`, which `Control.Exception` exports too ([Records:
Selectors that may fail](records.md#selectors-that-may-fail)).

### Keeping the exact message

A program can also depend on the text of the failure: a handler shows it to
the user, or a test compares it with a recorded output. GHC builds the text
from the place of the match in the source, `FILE:SPAN: WHAT`, and a line
break at the end. The example fails twice and prints both messages.

```{.haskell example=match-failure-message variant=before ghc=ok staging-options="-Werror=incomplete-patterns" ghc-staged=fail:GHC-62161 fork=fail:GHC-62161 run=yes}
module Main (main) where

import Control.Exception (PatternMatchFail (PatternMatchFail), handle)
import Prelude (Char, IO, Int, fromInteger, print, putStr, (>>))

escape :: Char -> Char
escape 'n' = '\n'
escape 't' = '\t'

width :: Char -> Int
width c = case c of
  's' -> 1
  'l' -> 2

main :: IO ()
main = do
  handle (\(PatternMatchFail text) -> putStr text) (print (escape 'Q'))
  handle (\(PatternMatchFail text) -> putStr text) (print (width 'x'))
```

The rewrite gives `throw` the old text whole.

```{.haskell example=match-failure-message variant=after staging-options="-Werror=incomplete-patterns" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Control.Exception
  (PatternMatchFail (PatternMatchFail), handle, throw)
import Prelude
  (Char, IO, Int, String, fromInteger, print, putStr, (++), (>>))

escape :: Char -> Char
escape 'n' = '\n'
escape 't' = '\t'
escape _ = throw (noMatch "Main.hs:(7,1)-(8,17)" "function escape")

width :: Char -> Int
width c = case c of
  's' -> 1
  'l' -> 2
  _ -> throw (noMatch "Main.hs:(11,11)-(13,10)" "case")

-- The spans are those of the source before the port to ghc-condensed.
noMatch :: String -> String -> PatternMatchFail
noMatch place what =
  PatternMatchFail
    (place ++ ": Non-exhaustive patterns in " ++ what ++ "\n")

main :: IO ()
main = do
  handle (\(PatternMatchFail text) -> putStr text) (print (escape 'Q'))
  handle (\(PatternMatchFail text) -> putStr text) (print (width 'x'))
```

The surest way to the text is to run GHC's build of the original program on
an input that fails, and to copy what it prints. Without such a build, put
it together from the original source:

| The match that failed    | The span covers                                  | The text after the span                       |
| ------------------------ | ------------------------------------------------ | --------------------------------------------- |
| Equations of `f`         | All of them, the last one's `where` included     | `Non-exhaustive patterns in function f`       |
| `case`                   | From `case` to the end of the last alternative   | `Non-exhaustive patterns in case`             |
| `\case`                  | From the backslash to the last alternative's end | `Non-exhaustive patterns in \case`            |
| Lambda                   | From the backslash to the end of the body        | `Non-exhaustive patterns in lambda`           |
| Multi-way `if`           | From `if` to the end of the last branch          | `Non-exhaustive guards in multi-way if`       |
| `Just n = e`             | The whole binding                                | `Non-exhaustive patterns in Just n`           |
| Lazy pattern `~(Just n)` | The pattern after the `~`                        | `Non-exhaustive patterns in Just n`           |
| Record update            | The whole update                                 | `Non-exhaustive patterns in record update`    |

A span within one line is `LINE:FIRST-LAST`, as in `12:3-20`, and one over
several lines `(LINE,FIRST)-(LINE,LAST)`; both ends count columns from 1 and
are included. A signature is not part of the span. The file is named as the
command line names it, so a package's module is `src/Rows.hs`, not
`Rows.hs`.

The span ties the text to a layout that the port has already changed: it is
true of the old source only. Keep the text only where something reads it and
must not change. Otherwise a message that names the function and the missing
case serves the reader better.

Whether anything can read it depends first on whether the case can be
reached. Follow the value back to where it is made. A case is out of reach
when every caller rules it out, and then any message does. It can be reached
when the value comes from the program's input, or when the function is
exported and takes the value as an argument. Try the input on GHC's build of
the original where there is one, and take a case that you cannot settle as
one that can be reached.

### A failure helper, and a result that is unboxed

`noMatch` above returns the exception, and each match throws it. The shorter
helper that throws by itself, with a type such as `String -> String -> a`,
also works until a match has an unboxed result: an unboxed tuple, or a type
such as `Int#`. Unless it says otherwise, a signature's `a` stands only for
ordinary, lifted types, so ghc-condensed reports a kind that does not match,
`GHC-83865`. In the example, `uncons` returns an unboxed tuple.

```{.haskell example=match-failure-unboxed variant=before ghc=ok staging-options="-Werror=incomplete-patterns -XImpredicativeTypes" ghc-staged=fail:GHC-62161 fork=fail:GHC-62161 run=yes}
{-# LANGUAGE UnboxedTuples #-}
module Main (main) where

import Control.Exception (PatternMatchFail (PatternMatchFail), handle)
import Prelude (Bool (True), IO, drop, fromInteger, print, putStr)

uncons :: [a] -> (# a, [a] #)
uncons (x : xs) = (# x, xs #)

first :: [Bool] -> IO ()
first xs = case uncons xs of
  (# x, _ #) -> print x

main :: IO ()
main = handle (\(PatternMatchFail text) -> putStr text)
  (first (drop 1 [True]))
```

```{.haskell example=match-failure-unboxed variant=wrong staging-options="-Werror=incomplete-patterns -XImpredicativeTypes" ghc-staged=fail:GHC-83865 fork=fail:GHC-83865}
{-# LANGUAGE UnboxedTuples #-}
module Main (main) where

import Control.Exception
  (PatternMatchFail (PatternMatchFail), handle, throw)
import Prelude
  (Bool (True), IO, String, drop, fromInteger, print, putStr, (++))

uncons :: [a] -> (# a, [a] #)
uncons (x : xs) = (# x, xs #)
uncons [] = noMatch "Main.hs:8:1-29" "function uncons"

noMatch :: String -> String -> a
noMatch place what =
  throw (PatternMatchFail
    (place ++ ": Non-exhaustive patterns in " ++ what ++ "\n"))

first :: [Bool] -> IO ()
first xs = case uncons xs of
  (# x, _ #) -> print x

main :: IO ()
main = handle (\(PatternMatchFail text) -> putStr text)
  (first (drop 1 [True]))
```

`throw` and `error` themselves work at every type, unboxed ones included. A
helper that returns the exception, or the string for `error`, therefore
needs no special type.

```{.haskell example=match-failure-unboxed variant=after staging-options="-Werror=incomplete-patterns -XImpredicativeTypes" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE UnboxedTuples #-}
module Main (main) where

import Control.Exception
  (PatternMatchFail (PatternMatchFail), handle, throw)
import Prelude
  (Bool (True), IO, String, drop, fromInteger, print, putStr, (++))

uncons :: [a] -> (# a, [a] #)
uncons (x : xs) = (# x, xs #)
uncons [] = throw (noMatch "Main.hs:8:1-29" "function uncons")

noMatch :: String -> String -> PatternMatchFail
noMatch place what =
  PatternMatchFail
    (place ++ ": Non-exhaustive patterns in " ++ what ++ "\n")

first :: [Bool] -> IO ()
first xs = case uncons xs of
  (# x, _ #) -> print x

main :: IO ()
main = handle (\(PatternMatchFail text) -> putStr text)
  (first (drop 1 [True]))
```

Where a helper that throws by itself is already in use at many places, give
it the general type instead, and leave the places alone:
`noMatch :: forall r (a :: TYPE r). String -> String -> a`, with `TYPE` from
`GHC.Exts`.

```{.haskell .hidden example=match-failure-unboxed variant=general staging-options="-Werror=incomplete-patterns -XImpredicativeTypes" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE UnboxedTuples #-}
module Main (main) where

import Control.Exception
  (PatternMatchFail (PatternMatchFail), handle, throw)
import GHC.Exts (TYPE)
import Prelude
  (Bool (True), IO, String, drop, fromInteger, print, putStr, (++))

uncons :: [a] -> (# a, [a] #)
uncons (x : xs) = (# x, xs #)
uncons [] = noMatch "Main.hs:8:1-29" "function uncons"

noMatch :: forall r (a :: TYPE r). String -> String -> a
noMatch place what =
  throw (PatternMatchFail
    (place ++ ": Non-exhaustive patterns in " ++ what ++ "\n"))

first :: [Bool] -> IO ()
first xs = case uncons xs of
  (# x, _ #) -> print x

main :: IO ()
main = handle (\(PatternMatchFail text) -> putStr text)
  (first (drop 1 [True]))
```

A library needs one more decision: where the helper goes. A module without
an export list exports everything that it defines, so a helper added to it
becomes part of the library's interface. Put the helper into a module of its
own, list that module under `other-modules` in the Cabal file, and import it
where it is needed: a module without an export list does not export what it
imports. The same goes for any other function that a port adds.

### Staging with GHC

GHC's `-Werror=incomplete-patterns` makes its warning about equations that
can fail an error with the fork's code, `GHC-62161`. A redundant equation,
like that of the *wrong* variant of `redundant-after-wildcard`, takes
`-Werror=overlapping-patterns`, with the fork's code, `GHC-53633`. For a
helper at an unboxed result, GHC gives the fork's code only with
`-XImpredicativeTypes`, which is always on in ghc-condensed; without the
option it rejects the helper with another code.

## Case alternatives

The alternatives of a `case` are checked like equations, and so are those
of a `\case` and the branches of a multi-way `if`. Here the program has a
real answer for the missing constructor, so that answer is the rewrite.

```{.haskell example=incomplete-case variant=before ghc=ok staging-options="-Werror=incomplete-patterns" ghc-staged=fail:GHC-62161 fork=fail:GHC-62161 run=yes}
module Main (main) where

import Prelude (IO, Ordering (GT, LT), String, putStrLn)

describe :: Ordering -> String
describe o = case o of
  LT -> "less"
  GT -> "greater"

main :: IO ()
main = putStrLn (describe LT)
```

```{.haskell example=incomplete-case variant=after staging-options="-Werror=incomplete-patterns" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Ordering (EQ, GT, LT), String, putStrLn)

describe :: Ordering -> String
describe o = case o of
  LT -> "less"
  EQ -> "equal"
  GT -> "greater"

main :: IO ()
main = putStrLn (describe LT)
```

### Staging with GHC

`-Werror=incomplete-patterns` covers `case` alternatives too, with the
fork's code, `GHC-62161`.

## Guards

The checker does not evaluate a guard's condition, so a set of guards that
covers every value only by arithmetic, as `n > 0`, `n < 0` and `n == 0`
do, is a match that can fail. The rewrite makes the last guard
`otherwise`.

```{.haskell example=incomplete-guards variant=before ghc=ok staging-options="-Werror=incomplete-patterns" ghc-staged=fail:GHC-62161 fork=fail:GHC-62161 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (<), (==), (>))

sign :: Int -> Int
sign n
  | n > 0 = 1
  | n < 0 = -1
  | n == 0 = 0

main :: IO ()
main = print (sign 3)
```

```{.haskell example=incomplete-guards variant=after staging-options="-Werror=incomplete-patterns" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, otherwise, print, (<), (>))

sign :: Int -> Int
sign n
  | n > 0 = 1
  | n < 0 = -1
  | otherwise = 0

main :: IO ()
main = print (sign 3)
```

### Staging with GHC

`-Werror=incomplete-patterns` covers guards too, with the fork's code,
`GHC-62161`.

## Lambdas

A lambda has one alternative, so a lambda whose pattern can fail (the
former `-Wincomplete-uni-patterns`) needs a second one: it becomes a
`\case`, with a final alternative that calls `error`. A lambda with
several arguments becomes a `\cases` in the same way.

```{.haskell example=incomplete-lambda variant=before ghc=ok staging-options="-Werror=incomplete-uni-patterns" ghc-staged=fail:GHC-62161 fork=fail:GHC-62161 run=yes}
module Main (main) where

import Prelude (IO, Int, Maybe (Just), fromInteger, map, print)

main :: IO ()
main = print (map (\(Just n) -> n) [Just 1, Just (2 :: Int)])
```

```{.haskell example=incomplete-lambda variant=after staging-options="-Werror=incomplete-uni-patterns" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude
  ( IO, Int, Maybe (Just, Nothing), error, fromInteger, map, print
  )

main :: IO ()
main = print (map unwrap [Just 1, Just (2 :: Int)])
  where
    unwrap = \case
      Just n -> n
      Nothing -> error "unwrap: Nothing"
```

### Staging with GHC

A lambda's pattern is a single match, which GHC checks under
`-Wincomplete-uni-patterns`: `-Werror=incomplete-uni-patterns` makes its
warning an error with the fork's code, `GHC-62161`.

## Pattern bindings

A pattern binding such as `Just name = e` fails when `e` does not match,
and is a match that can fail too. The rewrite binds the variable to a
`case` over the expression. When the pattern binds several variables,
the `case` returns them in a tuple.

```{.haskell example=incomplete-pattern-binding variant=before ghc=ok staging-options="-Werror=incomplete-uni-patterns -Werror=name-shadowing" ghc-staged=fail:GHC-62161 fork=fail:GHC-62161 run=yes}
module Main (main) where

import Prelude
  ( IO, Int, Maybe (Just), String, fromInteger, lookup, putStrLn
  )

table :: [(Int, String)]
table = [(1, "one"), (2, "two")]

main :: IO ()
main = do
  let Just name = lookup 2 table
  putStrLn name
```

```{.haskell example=incomplete-pattern-binding variant=after staging-options="-Werror=incomplete-uni-patterns -Werror=name-shadowing" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude
  ( IO, Int, Maybe (Just, Nothing), String, error, fromInteger, lookup
  , putStrLn
  )

table :: [(Int, String)]
table = [(1, "one"), (2, "two")]

main :: IO ()
main = do
  let name = case lookup 2 table of
        Just found -> found
        Nothing -> error "no entry for 2"
  putStrLn name
```

The variable inside the `case` needs a name of its own. Reusing the bound
name shadows it, and shadowing is an error in ghc-condensed, `GHC-63397`.

```{.haskell example=incomplete-pattern-binding variant=wrong staging-options="-Werror=incomplete-uni-patterns -Werror=name-shadowing" ghc-staged=fail:GHC-63397 fork=fail:GHC-63397}
module Main (main) where

import Prelude
  ( IO, Int, Maybe (Just, Nothing), String, error, fromInteger, lookup
  , putStrLn
  )

table :: [(Int, String)]
table = [(1, "one"), (2, "two")]

main :: IO ()
main = do
  let name = case lookup 2 table of
        Just name -> name
        Nothing -> error "no entry for 2"
  putStrLn name
```

### Staging with GHC

### Several variables

A pattern binding that binds several variables is rewritten the same way:
the `case` returns them in a tuple, and a pattern binding of the tuple
takes them apart, which cannot fail. A pattern binding is lazy: its match
runs when one of its variables is first used, not where the binding
stands. Here the program prints its first line before it uses `first`,
and the failed match then stops it.

```{.haskell example=pattern-binding-tuple variant=before ghc=ok staging-options="-Werror=incomplete-uni-patterns -Werror=name-shadowing" ghc-staged=fail:GHC-62161 fork=fail:GHC-62161 run=yes}
module Main (main) where

import Prelude
  ( IO, Int, Maybe (Just), String, fromInteger, lookup, putStrLn, (>>)
  )

table :: [(Int, String)]
table = [(1, "one"), (2, "two")]

main :: IO ()
main = do
  let (Just first, Just third) = (lookup 1 table, lookup 3 table)
  putStrLn "looking up"
  putStrLn first
  putStrLn third
```

The tuple keeps the point at which the program fails, since the `case`
too runs only when one of the variables is first used.

```{.haskell example=pattern-binding-tuple variant=after staging-options="-Werror=incomplete-uni-patterns -Werror=name-shadowing" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude
  ( IO, Int, Maybe (Just), String, error, fromInteger, lookup, putStrLn
  , (>>)
  )

table :: [(Int, String)]
table = [(1, "one"), (2, "two")]

main :: IO ()
main = do
  let (first, third) = case (lookup 1 table, lookup 3 table) of
        (Just one, Just three) -> (one, three)
        _ -> error "no entry for 1 or 3"
  putStrLn "looking up"
  putStrLn first
  putStrLn third
```

A `case` around the rest of the block does not keep it: the match runs
at once, and the program stops before it prints anything.

```{.haskell example=eager-case variant=changed staging-options="-Werror=incomplete-uni-patterns -Werror=name-shadowing" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude
  ( IO, Int, Maybe (Just), String, error, fromInteger, lookup, putStrLn
  , (>>)
  )

table :: [(Int, String)]
table = [(1, "one"), (2, "two")]

main :: IO ()
main = case (lookup 1 table, lookup 3 table) of
  (Just first, Just third) -> do
    putStrLn "looking up"
    putStrLn first
    putStrLn third
  _ -> error "no entry for 1 or 3"
```

### Staging with GHC

`-Werror=incomplete-uni-patterns` covers pattern bindings, with the fork's
code, `GHC-62161`, and `-Werror=name-shadowing` the *wrong* variant's
shadowing, with the fork's code, `GHC-63397`.

## Lazy patterns

A lazy pattern `~p` matches without evaluating its argument, and fails
only when a variable that it binds is used. The rewrite keeps that
laziness: the argument becomes a variable, and the match moves into a
`where` binding, which is evaluated only when it is used. Here it never
is, so both programs print `0`.

```{.haskell example=incomplete-lazy-pattern variant=before ghc=ok staging-options="-Werror=incomplete-uni-patterns" ghc-staged=fail:GHC-62161 fork=fail:GHC-62161 run=yes}
module Main (main) where

import Prelude
  ( Bool (False), IO, Int, Maybe (Just, Nothing), fromInteger, print
  )

orZero :: Bool -> Maybe Int -> Int
orZero useIt ~(Just n) = if useIt then n else 0

main :: IO ()
main = print (orZero False Nothing)
```

```{.haskell example=incomplete-lazy-pattern variant=after staging-options="-Werror=incomplete-uni-patterns" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude
  ( Bool (False), IO, Int, Maybe (Just, Nothing), error, fromInteger, print
  )

orZero :: Bool -> Maybe Int -> Int
orZero useIt m = if useIt then n else 0
  where
    n = case m of
      Just found -> found
      Nothing -> error "orZero: Nothing"

main :: IO ()
main = print (orZero False Nothing)
```

### Staging with GHC

`-Werror=incomplete-uni-patterns` covers lazy patterns, with the fork's
code, `GHC-62161`.

## Pattern synonyms

The checker looks through a pattern synonym whose definition it can follow:
one made of constructors, integer and character literals, variables,
wildcards, bangs, tuples, lists, views through a top-level function, and
other views whose inner pattern cannot fail. It may bind existential type
variables. Such a synonym is *transparent*, and a match on it is checked as
a match on its definition. Synonyms that cover the type between them need no
other alternative and no `COMPLETE` pragma, and a `COMPLETE` pragma over
transparent synonyms alone is checked: one whose members cover the type
without it is an error, `GHC-37316`.

```{.haskell example=complete-pragma-unneeded variant=before ghc=ok staging-options="-Werror=incomplete-patterns" ghc-staged=ok fork=fail:GHC-37316 run=yes}
{-# LANGUAGE PatternSynonyms #-}

module Main (main) where

import Prelude (IO, Int, fromInteger, print, (*))

data Shape = Circle Int | Square Int

pattern Round :: Int -> Shape
pattern Round r = Circle r

pattern Boxy :: Int -> Shape
pattern Boxy s = Square s

{-# COMPLETE Round, Boxy #-}

area :: Shape -> Int
area (Round r) = 3 * r * r
area (Boxy s) = s * s

main :: IO ()
main = print (area (Round 2))
```

The rewrite deletes the pragma.

```{.haskell example=complete-pragma-unneeded variant=after staging-options="-Werror=incomplete-patterns" ghc-staged=fail:GHC-62161 fork=ok run=yes}
{-# LANGUAGE PatternSynonyms #-}

module Main (main) where

import Prelude (IO, Int, fromInteger, print, (*))

data Shape = Circle Int | Square Int

pattern Round :: Int -> Shape
pattern Round r = Circle r

pattern Boxy :: Int -> Shape
pattern Boxy s = Square s

area :: Shape -> Int
area (Round r) = 3 * r * r
area (Boxy s) = s * s

main :: IO ()
main = print (area (Round 2))
```

A pragma over transparent synonyms that do not cover the type is an error
too, `GHC-50841`, and its message names the values that no member matches.
GHC trusts such a pragma, and a match that relies on it fails at run time
with `PatternMatchFail` on a value that the pragma left out: here `area` on
any `Square`. The module exports `Shape (..)`, since the fork would
otherwise report `Square` as an unused constructor, an error that comes
before the pragma is checked.

```{.haskell example=complete-pragma-false variant=before ghc=ok staging-options="-Werror=incomplete-patterns" ghc-staged=ok fork=fail:GHC-50841 run=yes}
{-# LANGUAGE PatternSynonyms #-}

module Main (Shape (..), main) where

import Prelude (IO, Int, fromInteger, print, (*))

data Shape = Circle Int | Square Int

pattern Round :: Int -> Shape
pattern Round r = Circle r

{-# COMPLETE Round #-}

area :: Shape -> Int
area (Round r) = 3 * r * r

main :: IO ()
main = print (area (Round 2))
```

The rewrite deletes the pragma and adds the case that it left out, which
the checker then asks for.

```{.haskell example=complete-pragma-false variant=after staging-options="-Werror=incomplete-patterns" ghc-staged=fail:GHC-62161 fork=ok run=yes}
{-# LANGUAGE PatternSynonyms #-}

module Main (Shape (..), main) where

import Prelude (IO, Int, fromInteger, print, (*))

data Shape = Circle Int | Square Int

pattern Round :: Int -> Shape
pattern Round r = Circle r

area :: Shape -> Int
area (Round r) = 3 * r * r
area (Square s) = s * s

main :: IO ()
main = print (area (Round 2))
```

A synonym for an integer or a character literal is transparent too, and a
pragma over such synonyms is checked in the same way. A newtype over `Int`
whose values the synonyms name has every other `Int` as well, so a pragma
that lists only the named values is false.

```{.haskell example=complete-pragma-literal variant=before ghc=ok staging-options="-Werror=incomplete-patterns" ghc-staged=ok fork=fail:GHC-50841 run=yes}
{-# LANGUAGE PatternSynonyms #-}

module Main (main) where

import Prelude (Eq, IO, Int, Num, String, fromInteger, putStrLn, (==))

newtype Colour = Colour Int
  deriving (Eq, Num)

pattern Red :: Colour
pattern Red = 0

pattern Green :: Colour
pattern Green = 1

pattern Blue :: Colour
pattern Blue = 2

{-# COMPLETE Red, Green, Blue #-}

name :: Colour -> String
name Red = "red"
name Green = "green"
name Blue = "blue"

main :: IO ()
main = putStrLn (name Green)
```

Where nothing needs the number, the rewrite makes the type a data type with
one constructor per value, and the match needs no pragma.

```{.haskell example=complete-pragma-literal variant=after staging-options="-Werror=incomplete-patterns" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, String, putStrLn)

data Colour = Red | Green | Blue

name :: Colour -> String
name Red = "red"
name Green = "green"
name Blue = "blue"

main :: IO ()
main = putStrLn (name Green)
```

Where the number is needed, keep the newtype, delete the pragma, and give
the match a last equation for the other values.

### Synonyms that view through a function

A view through a top-level function is transparent although its inner
pattern can fail. The checker takes the function to be pure, so that the
same function gives the same result for the same value, and synonyms that
match every result of one function cover its argument's type. Here `Small`
and `Large` match both constructors of what `classify` returns, and the
pragma is unnecessary, `GHC-37316`.

```{.haskell example=complete-pragma-view variant=before ghc=ok staging-options="-Werror=incomplete-patterns" ghc-staged=ok fork=fail:GHC-37316 run=yes}
{-# LANGUAGE PatternSynonyms, ViewPatterns #-}

module Main (main) where

import Prelude
  (Either (Left, Right), IO, Int, fromInteger, otherwise, print, (*), (<))

classify :: Int -> Either Int Int
classify n
  | n < 10 = Left n
  | otherwise = Right n

pattern Small :: Int -> Int
pattern Small n <- (classify -> Left n)

pattern Large :: Int -> Int
pattern Large n <- (classify -> Right n)

{-# COMPLETE Small, Large #-}

cost :: Int -> Int
cost (Small n) = n
cost (Large n) = 2 * n

main :: IO ()
main = print (cost 4)
```

```{.haskell example=complete-pragma-view variant=after staging-options="-Werror=incomplete-patterns" ghc-staged=fail:GHC-62161 fork=ok run=yes}
{-# LANGUAGE PatternSynonyms, ViewPatterns #-}

module Main (main) where

import Prelude
  (Either (Left, Right), IO, Int, fromInteger, otherwise, print, (*), (<))

classify :: Int -> Either Int Int
classify n
  | n < 10 = Left n
  | otherwise = Right n

pattern Small :: Int -> Int
pattern Small n <- (classify -> Left n)

pattern Large :: Int -> Int
pattern Large n <- (classify -> Right n)

cost :: Int -> Int
cost (Small n) = n
cost (Large n) = 2 * n

main :: IO ()
main = print (cost 4)
```

A program that has no pragma often has a last alternative instead, which
GHC asks for. Once the synonyms cover the type, that alternative can never
match, and the fork rejects it as a [redundant match](#redundant-matches),
`GHC-53633`.

```{.haskell example=view-synonym-wildcard variant=before ghc=ok staging-options="-Werror=incomplete-patterns -Werror=overlapping-patterns" ghc-staged=ok fork=fail:GHC-53633 run=yes}
{-# LANGUAGE PatternSynonyms, ViewPatterns #-}

module Main (main) where

import Data.Char (isUpper)
import Prelude (Bool (False, True), Char, IO, String, putStrLn)

pattern Upper :: Char
pattern Upper <- (isUpper -> True)

pattern Other :: Char
pattern Other <- (isUpper -> False)

describe :: Char -> String
describe Upper = "upper case"
describe Other = "something else"
describe _ = "impossible"

main :: IO ()
main = putStrLn (describe 'A')
```

The rewrite deletes the alternative.

```{.haskell example=view-synonym-wildcard variant=after staging-options="-Werror=incomplete-patterns -Werror=overlapping-patterns" ghc-staged=fail:GHC-62161 fork=ok run=yes}
{-# LANGUAGE PatternSynonyms, ViewPatterns #-}

module Main (main) where

import Data.Char (isUpper)
import Prelude (Bool (False, True), Char, IO, String, putStrLn)

pattern Upper :: Char
pattern Upper <- (isUpper -> True)

pattern Other :: Char
pattern Other <- (isUpper -> False)

describe :: Char -> String
describe Upper = "upper case"
describe Other = "something else"

main :: IO ()
main = putStrLn (describe 'A')
```

Data.Sequence and Data.Text define their patterns for the two ends in this
way, `Empty`, `:<|` and `:|>` for a sequence and `Empty`, `:<` and `:>` for
strict text, all three over one function. The checker therefore knows that a
value with a first element has a last one, and a clause for one end after a
clause for the other is redundant, `GHC-53633`. GHC does not report it.

```{.haskell example=sequence-both-ends variant=before ghc=ok staging-options="-Werror=incomplete-patterns -Werror=overlapping-patterns" ghc-staged=ok fork=fail:GHC-53633 run=yes}
module Main (main) where

import Data.Sequence (Seq (Empty, (:<|), (:|>)), fromList)
import Prelude (IO, Int, fromInteger, print)

end :: Seq Int -> Int
end (x :<| _) = x
end (_ :|> y) = y
end Empty = 0

main :: IO ()
main = print (end (fromList [1, 2]))
```

The rewrite deletes the clause, which never ran.

```{.haskell example=sequence-both-ends variant=after staging-options="-Werror=incomplete-patterns -Werror=overlapping-patterns" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.Sequence (Seq (Empty, (:<|)), fromList)
import Prelude (IO, Int, fromInteger, print)

end :: Seq Int -> Int
end (x :<| _) = x
end Empty = 0

main :: IO ()
main = print (end (fromList [1, 2]))
```

A pragma can also leave out a result of the function. Where every member of
the pragma views the same value through the same function, the checker
compares the members with the function's result type, and rejects a pragma
that misses a result, `GHC-50841`.

```{.haskell example=complete-pragma-one-result variant=before ghc=ok staging-options="-Werror=incomplete-patterns" ghc-staged=ok fork=fail:GHC-50841 run=yes}
{-# LANGUAGE PatternSynonyms, ViewPatterns #-}

module Main (main) where

import Prelude
  (Either (Left, Right), IO, Int, fromInteger, otherwise, print, (<))

classify :: Int -> Either Int Int
classify n
  | n < 10 = Left n
  | otherwise = Right n

pattern Small :: Int -> Int
pattern Small n <- (classify -> Left n)

{-# COMPLETE Small #-}

cost :: Int -> Int
cost (Small n) = n

main :: IO ()
main = print (cost 4)
```

The rewrite deletes the pragma and gives the match the alternative that it
hid. If the program really never meets the other result, the alternative is
a call of `error`, as in [A match that can fail](#a-match-that-can-fail).

```{.haskell example=complete-pragma-one-result variant=after staging-options="-Werror=incomplete-patterns" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE PatternSynonyms, ViewPatterns #-}

module Main (main) where

import Prelude
  ( Either (Left, Right), IO, Int, error, fromInteger, otherwise, print, (<)
  )

classify :: Int -> Either Int Int
classify n
  | n < 10 = Left n
  | otherwise = Right n

pattern Small :: Int -> Int
pattern Small n <- (classify -> Left n)

cost :: Int -> Int
cost (Small n) = n
cost _ = error "cost: not small"

main :: IO ()
main = print (cost 4)
```

The checker cannot relate the results of two different functions. Synonyms
that view through different functions, as here, therefore do not cover the
type as far as it knows, and a match on them alone can fail.

```{.haskell example=complete-pragma variant=before ghc=ok staging-options="-Werror=incomplete-patterns" ghc-staged=fail:GHC-62161 fork=fail:GHC-62161 run=yes}
{-# LANGUAGE PatternSynonyms, ViewPatterns #-}

module Main (main) where

import Prelude
  ( Bool (False, True), IO, Int, Maybe (Just, Nothing), fromInteger, print
  , (+)
  )

newtype Queue = Queue [Int]

isEmpty :: Queue -> Bool
isEmpty (Queue []) = True
isEmpty (Queue (_ : _)) = False

next :: Queue -> Maybe (Int, Queue)
next (Queue []) = Nothing
next (Queue (x : xs)) = Just (x, Queue xs)

pattern Empty :: Queue
pattern Empty <- (isEmpty -> True)

pattern Next :: Int -> Queue -> Queue
pattern Next x q <- (next -> Just (x, q))

total :: Queue -> Int
total Empty = 0
total (Next x q) = x + total q

main :: IO ()
main = print (total (Queue [1, 2, 3]))
```

A `COMPLETE` pragma says that they cover it, and the fork believes such a
pragma, as GHC does.

```{.haskell example=complete-pragma variant=after staging-options="-Werror=incomplete-patterns" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE PatternSynonyms, ViewPatterns #-}

module Main (main) where

import Prelude
  ( Bool (False, True), IO, Int, Maybe (Just, Nothing), fromInteger, print
  , (+)
  )

newtype Queue = Queue [Int]

isEmpty :: Queue -> Bool
isEmpty (Queue []) = True
isEmpty (Queue (_ : _)) = False

next :: Queue -> Maybe (Int, Queue)
next (Queue []) = Nothing
next (Queue (x : xs)) = Just (x, Queue xs)

pattern Empty :: Queue
pattern Empty <- (isEmpty -> True)

pattern Next :: Int -> Queue -> Queue
pattern Next x q <- (next -> Just (x, q))

{-# COMPLETE Empty, Next #-}

total :: Queue -> Int
total Empty = 0
total (Next x q) = x + total q

main :: IO ()
main = print (total (Queue [1, 2, 3]))
```

### Opaque synonyms

A synonym that the checker cannot follow is opaque: one built on a string
or a fractional literal, an integer literal under a `fromInteger` that the
module defines itself, a lazy pattern or an or-pattern, or on a view that
can fail through anything but a top-level function applied to types only. A
lambda, a partial application (`(member 3 -> True)`) and a function with a
class constraint, such as `even`, are such views. A match on opaque synonyms
alone can fail as far as the checker knows, and a `COMPLETE` pragma says
that they cover the type, as in GHC: a pragma that such a program already
has stays.

The checker cannot verify a pragma over an opaque synonym, nor one whose
members view through different functions, and it believes both. A pragma
that lies brings back the failure at run time that the error exists to
prevent, so write it only for synonyms that really cover the type.

### Staging with GHC

`-Werror=incomplete-patterns` covers matches on opaque synonyms and on views
through different functions, with the fork's code, `GHC-62161`, and GHC
honours their `COMPLETE` pragma as the fork does. GHC follows no synonym's
definition, so over transparent synonyms that cover the type it needs the
pragma that the fork rejects as unnecessary, or the last alternative that
the fork rejects as redundant, and it accepts a pragma that is false: no GHC
option stages `GHC-37316`, `GHC-50841` or this `GHC-53633`. Keep such a
pragma or alternative while staging, and delete it, adding any case that a
pragma left out, when the module moves to the fork.

## Redundant matches

A clause that earlier clauses leave nothing to match can never run. GHC
warns about it by default (`-Woverlapping-patterns`); in ghc-condensed it is
an error, `GHC-53633`. In the example the clauses are in the wrong order:
`size 0` never reaches the second.

```{.haskell example=redundant-clause variant=before ghc=ok staging-options="-Werror=overlapping-patterns" ghc-staged=fail:GHC-53633 fork=fail:GHC-53633 run=yes}
module Main (main) where

import Prelude (IO, Int, String, fromInteger, putStrLn, (==))

size :: Int -> String
size _ = "many"
size 0 = "none"

main :: IO ()
main = putStrLn (size 0)
```

The rewrite that keeps the program's behaviour deletes the clause, and with
it whatever only the clause used, here the import of `(==)`, which a literal
pattern needs. If the author meant the clause to run, it belongs before the
wildcard. The program then prints something else: that is a repair of the
program, made in a commit of its own.

```{.haskell example=redundant-clause variant=after staging-options="-Werror=overlapping-patterns" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, String, fromInteger, putStrLn)

size :: Int -> String
size _ = "many"

main :: IO ()
main = putStrLn (size 0)
```

### A right-hand side that is never reached

Some clauses never run their right-hand side and still do something: they
force an argument. GHC and ghc-condensed give those a code of their own,
`GHC-94210`. Here the guard `False` switches the first clause off, but its
pattern `()` still evaluates the argument.

```{.haskell example=inaccessible-rhs variant=before ghc=ok staging-options="-Werror=overlapping-patterns" ghc-staged=fail:GHC-94210 fork=fail:GHC-94210 run=yes}
module Main (main) where

import Prelude (Bool (False), IO, Int, fromInteger, print)


value :: () -> Int
value () | False = 1
value _ = 3

main :: IO ()
main = print (value ())
```

Deleting the clause alone would make the function lazier. The rewrite keeps
the pattern that forces the argument.

```{.haskell example=inaccessible-rhs variant=after staging-options="-Werror=overlapping-patterns" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print)

value :: () -> Int
value () = 3

main :: IO ()
main = print (value ())
```

### Staging with GHC

GHC's `-Werror=overlapping-patterns` makes both warnings errors with the
fork's codes, `GHC-53633` and `GHC-94210`.

## Inaccessible code

A pattern can be impossible by its type. `number` takes a `Value Int`, and
the constructor `Truth` only ever makes a `Value Bool`. GHC's typechecker
warns about such a match by default (`-Winaccessible-code`), and
ghc-condensed makes it an error, `GHC-40564`.

```{.haskell example=impossible-constructor variant=before ghc=ok staging-options="-Werror=inaccessible-code" ghc-staged=fail:GHC-40564 fork=fail:GHC-40564 run=yes}
module Main (main) where

import Data.Kind (Type)
import Prelude (Bool (True), IO, Int, fromInteger, print, (>>))

data Value :: Type -> Type where
  Number :: Int -> Value Int
  Truth :: Bool -> Value Bool

number :: Value Int -> Int
number (Number n) = n
number (Truth _) = 0

truth :: Value Bool -> Bool
truth (Truth b) = b

main :: IO ()
main = print (number (Number 3)) >> print (truth (Truth True))
```

The clause is deleted. The checker knows from the type that the remaining
clauses cover every case, so nothing takes its place.

```{.haskell example=impossible-constructor variant=after staging-options="-Werror=inaccessible-code" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.Kind (Type)
import Prelude (Bool (True), IO, Int, fromInteger, print, (>>))

data Value :: Type -> Type where
  Number :: Int -> Value Int
  Truth :: Bool -> Value Bool

number :: Value Int -> Int
number (Number n) = n

truth :: Value Bool -> Bool
truth (Truth b) = b

main :: IO ()
main = print (number (Number 3)) >> print (truth (Truth True))
```

### An overlapped type family equation

The same flag covers an equation of a closed type family that earlier
equations overlap. In ghc-condensed it is an error, `GHC-28129`, after the
`TypeFamilies` pragma has gone (`GHC-46537`).

```{.haskell example=overlapped-equation variant=before ghc=ok staging-options="-XTypeFamilies -Werror=inaccessible-code" ghc-staged=fail:GHC-28129 fork=fail:GHC-46537 run=yes}
{-# LANGUAGE TypeFamilies #-}
module Main (main) where

import Data.Kind (Type)
import Prelude (Bool, Char, IO, Int, fromInteger, print)

type family Elem (a :: Type) :: Type where
  Elem a = a
  Elem Bool = Char

x :: Elem Int
x = 3

main :: IO ()
main = print x
```

```{.haskell example=overlapped-equation variant=halfway staging-options="-XTypeFamilies -Werror=inaccessible-code" ghc-staged=fail:GHC-28129 fork=fail:GHC-28129}
module Main (main) where

import Data.Kind (Type)
import Prelude (Bool, Char, IO, Int, fromInteger, print)

type family Elem (a :: Type) :: Type where
  Elem a = a
  Elem Bool = Char

x :: Elem Int
x = 3

main :: IO ()
main = print x
```

The equation is deleted. As with clauses, one that was meant to apply
belongs before the general one, which changes the program's types.

```{.haskell example=overlapped-equation variant=after staging-options="-XTypeFamilies -Werror=inaccessible-code" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.Kind (Type)
import Prelude (IO, Int, fromInteger, print)

type family Elem (a :: Type) :: Type where
  Elem a = a

x :: Elem Int
x = 3

main :: IO ()
main = print x
```

### Staging with GHC

GHC's `-Werror=inaccessible-code` makes both warnings errors with the fork's
codes, `GHC-40564` and `GHC-28129`. A type family also needs
`-XTypeFamilies` once its pragma is gone.

## Matches too large to check

To check a match, the compiler keeps a set of models: the ways in which a
value can still have matched nothing. `-fmax-pmcheck-models` limits their
number. At its limit, 30 by default, GHC goes on with an approximation, and
says so only when that finds something to report. ghc-condensed never
approximates. Its default limit is 10,000, and a match that needs more is an
error, `GHC-61505`.

Clauses with several guards are the usual cause. Each clause of `rate` can
fail at its first guard or at its second, which doubles the models: fourteen
clauses need 16,384.

```{.haskell example=model-limit variant=before ghc=ok staging-options="-fmax-pmcheck-models=10000" ghc-staged=ok fork=fail:GHC-61505 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, otherwise, print, (>))

rate :: Int -> Int -> Int
rate a b
  | a > 1, b > 2 = 1
  | a > 2, b > 4 = 2
  | a > 3, b > 6 = 3
  | a > 4, b > 8 = 4
  | a > 5, b > 10 = 5
  | a > 6, b > 12 = 6
  | a > 7, b > 14 = 7
  | a > 8, b > 16 = 8
  | a > 9, b > 18 = 9
  | a > 10, b > 20 = 10
  | a > 11, b > 22 = 11
  | a > 12, b > 24 = 12
  | a > 13, b > 26 = 13
  | a > 14, b > 28 = 14
  | otherwise = 0

main :: IO ()
main = print (rate 5 9)
```

Joining the guards of each clause with `(&&)` leaves one way to fail per
clause, and one model where there were 16,384. The program does the same.

```{.haskell example=model-limit variant=after staging-options="-fmax-pmcheck-models=10000" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, otherwise, print, (&&), (>))

rate :: Int -> Int -> Int
rate a b
  | a > 1 && b > 2 = 1
  | a > 2 && b > 4 = 2
  | a > 3 && b > 6 = 3
  | a > 4 && b > 8 = 4
  | a > 5 && b > 10 = 5
  | a > 6 && b > 12 = 6
  | a > 7 && b > 14 = 7
  | a > 8 && b > 16 = 8
  | a > 9 && b > 18 = 9
  | a > 10 && b > 20 = 10
  | a > 11 && b > 22 = 11
  | a > 12 && b > 24 = 12
  | a > 13 && b > 26 = 13
  | a > 14 && b > 28 = 14
  | otherwise = 0

main :: IO ()
main = print (rate 5 9)
```

Where the match cannot be simplified, the module raises the limit. The check
then takes the time and memory that the models need.

```{.haskell example=model-limit variant=raised staging-options="-fmax-pmcheck-models=10000" ghc-staged=ok fork=ok run=yes}
{-# OPTIONS_GHC -fmax-pmcheck-models=20000 #-}
module Main (main) where

import Prelude (IO, Int, fromInteger, otherwise, print, (>))

rate :: Int -> Int -> Int
rate a b
  | a > 1, b > 2 = 1
  | a > 2, b > 4 = 2
  | a > 3, b > 6 = 3
  | a > 4, b > 8 = 4
  | a > 5, b > 10 = 5
  | a > 6, b > 12 = 6
  | a > 7, b > 14 = 7
  | a > 8, b > 16 = 8
  | a > 9, b > 18 = 9
  | a > 10, b > 20 = 10
  | a > 11, b > 22 = 11
  | a > 12, b > 24 = 12
  | a > 13, b > 26 = 13
  | a > 14, b > 28 = 14
  | otherwise = 0

main :: IO ()
main = print (rate 5 9)
```

Other causes, and their rewrites:

- A long function whose clauses call for different tests: split it into
  functions of a few clauses each, every one falling through to the next.
- A string literal in a pattern, which is checked character by character:
  compare the string in a guard.
- A function in the `where` of a large match, which inherits the models of
  the clauses above it: move it to the top level.

### Staging with GHC

GHC has no option that makes the limit an error.
`-fmax-pmcheck-models=10000` gives it the fork's limit, so that GHC checks
as precisely every match that the fork accepts; a match over the limit
shows only in ghc-condensed.

## n+k patterns

An `n+k` pattern, `(n + 1)`, matches a number that is at least 1 and binds
`n` to the number less 1. Haskell 2010 dropped the form; GHC keeps it under
NPlusKPatterns, which the Haskell98 edition turns on. ghc-condensed deletes
the extension.

```{.haskell example=n-plus-k variant=before ghc=ok staging-options="-XNoNPlusKPatterns" ghc-staged=ok fork=fail:GHC-46537 run=yes}
{-# LANGUAGE NPlusKPatterns #-}
module Main (main) where

import Prelude
  (IO, Int, error, fromInteger, print, (*), (+), (-), (==), (>=))

factorial :: Int -> Int
factorial 0 = 1
factorial (n + 1) = (n + 1) * factorial n
factorial _ = error "factorial: negative"

main :: IO ()
main = print (factorial 5)
```

Without the pragma the pattern is a parse error, `GHC-07626`, in both
compilers.

```{.haskell example=n-plus-k variant=halfway staging-options="-XNoNPlusKPatterns" ghc-staged=fail:GHC-07626 fork=fail:GHC-07626}
module Main (main) where

import Prelude
  (IO, Int, error, fromInteger, print, (*), (+), (-), (==), (>=))

factorial :: Int -> Int
factorial 0 = 1
factorial (n + 1) = (n + 1) * factorial n
factorial _ = error "factorial: negative"

main :: IO ()
main = print (factorial 5)
```

The rewrite binds the whole number, tests it with a guard, and subtracts.
The guard is part of the pattern's meaning: without it, a number below 1
would no longer reach the later clauses.

```{.haskell example=n-plus-k variant=after staging-options="-XNoNPlusKPatterns" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude
  (IO, Int, error, fromInteger, otherwise, print, (*), (-), (==), (>=))

factorial :: Int -> Int
factorial 0 = 1
factorial m
  | m >= 1 = m * factorial (m - 1)
  | otherwise = error "factorial: negative"

main :: IO ()
main = print (factorial 5)
```

In the example `n + 1` was the number itself, so the rewrite names it `m`,
and `n` becomes `m - 1`. The later clauses join the same equation as further
guards.

### Staging with GHC

GHC's `-XNoNPlusKPatterns` turns the patterns off for a module whose edition
is Haskell98. A pragma overrides the option, so delete the extension's name
first.

## Putting it together

[A fourth worked port](../fourth-worked-port.md) takes one program through
the errors of this chapter together with those of the chapters around it, in
the rounds in which the fork reports them.
