---
title: Patterns
summary: >-
  Every match must cover every case; a match that can fail is an error,
  rewritten with the alternative that the program lacked.
flags:
  - -Wincomplete-patterns
codes:
  - GHC-62161
---

## A match that can fail

GHC accepts a function whose equations do not cover every value of their
arguments' types; the program fails at run time if it meets a value that
no equation matches. In ghc-condensed such a match is an error,
`GHC-62161`, whatever the flags: the `-Wincomplete-patterns` flag is
deleted.

```{.haskell example=incomplete-equation variant=before ghc=ok fork=fail:GHC-62161 run=yes}
module Main (main) where

import Prelude (IO, Int, Maybe (Just), fromInteger, print)

fromJust' :: Maybe Int -> Int
fromJust' (Just n) = n

main :: IO ()
main = print (fromJust' (Just 3))
```

The rewrite adds the missing case. When the program has a real answer for
it, that answer is the rewrite. When it has none, the new equation calls
`error`, which does what the failed match did: the program stops with a
message.

```{.haskell example=incomplete-equation variant=after ghc=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, Maybe (Just, Nothing), error, fromInteger, print)

fromJust' :: Maybe Int -> Int
fromJust' (Just n) = n
fromJust' Nothing = error "fromJust': Nothing"

main :: IO ()
main = print (fromJust' (Just 3))
```

Do not add the missing case after an equation whose pattern is a bare
variable: that equation already matches every value, so the new one is
redundant, which is an error of its own in ghc-condensed.
