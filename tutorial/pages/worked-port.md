---
title: A worked port
summary: >-
  One small program ported from its first error to a clean build: tabs,
  import items, a partial list function, an unused import and an
  incomplete match, in the order in which ghc-condensed reports them.
codes:
  - GHC-94817
  - GHC-99623
  - GHC-61689
  - GHC-38856
  - GHC-62161
---

This page follows [the porting loop](porting.md) through one module, a
program that prints a description of each line of a small configuration
text. GHC accepts it as it stands. ghc-condensed needs five rewrites, and
reports them in four rounds, one compiler phase after another. Each round
shows the whole module, the fork's messages and the output, which stays
the same throughout.

## The lexer: tabs

The two lines of `main`'s `do` block are indented with tabs. The lexer
reports the first and counts the second, and nothing else in the module
is examined yet.

```{.haskell example=worked-port variant=before ghc=ok staging-options="-XRebindableSyntax -Werror=tabs -Werror=dodgy-imports -Werror=unused-imports -Werror=incomplete-patterns -Werror=x-partial" ghc-staged=fail:GHC-94817,GHC-99623,GHC-38856,GHC-62161,GHC-63394 fork=fail:GHC-94817 run=yes}
module Main (main) where

import Data.Char (isSpace, toUpper)
import Prelude
  ( IO, String (..), head, lines, map, mapM_, putStrLn, words, (.), (>>)
  )

data Kind = Comment | Setting

kind :: String -> Kind
kind line = case line of
  '#' : _ -> Comment
  _ : _ -> Setting

describe :: String -> String
describe line = case kind line of
  Comment -> "a comment"
  Setting -> map toUpper (head (words line))

config :: String
config = "name = demo\n# a comment\nlevel = 3"

main :: IO ()
main = do
	putStrLn "Settings:"
	mapM_ (putStrLn . describe) (lines config)
```

Both lines of the block begin with a single tab and nothing else, so two
spaces each keep the block's layout
([Source text](transformations/source-text.md)).

## The renamer: import items

With the tabs gone, the fork resolves the module's imports, and reports
two errors at once. `String (..)` names a type synonym, which has no
constructors to import, and `head` is no longer in the Prelude.

```{.haskell example=worked-port variant=second staging-options="-XRebindableSyntax -Werror=tabs -Werror=dodgy-imports -Werror=unused-imports -Werror=incomplete-patterns -Werror=x-partial" ghc-staged=fail:GHC-99623,GHC-38856,GHC-62161,GHC-63394 fork=fail:GHC-99623,GHC-61689 run=yes}
module Main (main) where

import Data.Char (isSpace, toUpper)
import Prelude
  ( IO, String (..), head, lines, map, mapM_, putStrLn, words, (.), (>>)
  )

data Kind = Comment | Setting

kind :: String -> Kind
kind line = case line of
  '#' : _ -> Comment
  _ : _ -> Setting

describe :: String -> String
describe line = case kind line of
  Comment -> "a comment"
  Setting -> map toUpper (head (words line))

config :: String
config = "name = demo\n# a comment\nlevel = 3"

main :: IO ()
main = do
  putStrLn "Settings:"
  mapM_ (putStrLn . describe) (lines config)
```

`String (..)` becomes `String`
([Dodgy imports](transformations/imports.md)). `head (words line)`
failed on a line of spaces alone, which `words` turns into an empty list;
the rewrite matches the words instead, and says what to print in that
case ([Library changes](transformations/library.md)). The shorter import
list now fits on one line.

## After renaming: an unused import

With every name resolved, the fork reports the import of `isSpace`, which
nothing uses.

```{.haskell example=worked-port variant=third staging-options="-XRebindableSyntax -Werror=tabs -Werror=dodgy-imports -Werror=unused-imports -Werror=incomplete-patterns -Werror=x-partial" ghc-staged=fail:GHC-38856,GHC-62161 fork=fail:GHC-38856 run=yes}
module Main (main) where

import Data.Char (isSpace, toUpper)
import Prelude (IO, String, lines, map, mapM_, putStrLn, words, (.), (>>))

data Kind = Comment | Setting

kind :: String -> Kind
kind line = case line of
  '#' : _ -> Comment
  _ : _ -> Setting

describe :: String -> String
describe line = case kind line of
  Comment -> "a comment"
  Setting -> case words line of
    name : _ -> map toUpper name
    [] -> "an empty setting"

config :: String
config = "name = demo\n# a comment\nlevel = 3"

main :: IO ()
main = do
  putStrLn "Settings:"
  mapM_ (putStrLn . describe) (lines config)
```

The rewrite deletes the item ([Unused imports](transformations/imports.md)).

## The pattern-match checker

The module now typechecks, and the fork checks its patterns: `kind` has no
alternative for an empty line. The program has an answer for it, since a
blank line, like a comment, holds no setting.

```{.haskell example=worked-port variant=fourth staging-options="-XRebindableSyntax -Werror=tabs -Werror=dodgy-imports -Werror=unused-imports -Werror=incomplete-patterns -Werror=x-partial" ghc-staged=fail:GHC-62161 fork=fail:GHC-62161 run=yes}
module Main (main) where

import Data.Char (toUpper)
import Prelude (IO, String, lines, map, mapM_, putStrLn, words, (.), (>>))

data Kind = Comment | Setting

kind :: String -> Kind
kind line = case line of
  '#' : _ -> Comment
  _ : _ -> Setting

describe :: String -> String
describe line = case kind line of
  Comment -> "a comment"
  Setting -> case words line of
    name : _ -> map toUpper name
    [] -> "an empty setting"

config :: String
config = "name = demo\n# a comment\nlevel = 3"

main :: IO ()
main = do
  putStrLn "Settings:"
  mapM_ (putStrLn . describe) (lines config)
```

The rewrite adds that alternative ([Patterns](transformations/patterns.md)),
and ghc-condensed accepts the module.

```{.haskell example=worked-port variant=after staging-options="-XRebindableSyntax -Werror=tabs -Werror=dodgy-imports -Werror=unused-imports -Werror=incomplete-patterns -Werror=x-partial" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.Char (toUpper)
import Prelude (IO, String, lines, map, mapM_, putStrLn, words, (.), (>>))

data Kind = Comment | Setting

kind :: String -> Kind
kind line = case line of
  '#' : _ -> Comment
  _ : _ -> Setting
  [] -> Comment

describe :: String -> String
describe line = case kind line of
  Comment -> "a comment"
  Setting -> case words line of
    name : _ -> map toUpper name
    [] -> "an empty setting"

config :: String
config = "name = demo\n# a comment\nlevel = 3"

main :: IO ()
main = do
  putStrLn "Settings:"
  mapM_ (putStrLn . describe) (lines config)
```

## Staging the same port with GHC

Under the staging options of the chapters concerned, as the captions name
them, GHC finds the same faults, but not in the same rounds. A warning that
the options make an error does not stop its phase, so GHC's first
compilation reports them all at once: the tab, the dodgy import, the unused
import, the match that can fail, and the use of `head`, which GHC reports
where it is used (`GHC-63394`) and the fork where it is imported. Each
round's rewrite then removes its own errors from GHC's list, and GHC accepts
the module where the fork does. With GHC, the whole port can be done in one
round, in the original code base.
