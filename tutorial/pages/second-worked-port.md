---
title: A second worked port
summary: >-
  A program ported in four rounds that combine the chapters: unused and
  shadowing bindings, the names that literals need, unused imports and
  definitions, a deletion that leaves an import unused, and guards that
  can fail.
codes:
  - GHC-40910
  - GHC-76037
  - GHC-63397
  - GHC-38856
  - GHC-62161
---

This port follows [the porting loop](porting.md) through a program that
reads a small stock list and prints the items in stock. It combines
the rewrites of [Names and bindings](transformations/bindings.md) with
those of the earlier chapters, and shows a rewrite that causes the next
error. Every round shows the whole module, the fork's messages and the
output, which stays the same throughout.

## The renamer: four kinds of error at once

The renamer reports four kinds of error in one compilation: the unused
pattern variable `name` in `inStock`, three integer literals without
`fromInteger` in scope, the unused `where` binding `doubled` in `label`,
and the argument `lines` of `report`, which shadows the imported function.

```{.haskell example=second-worked-port variant=before ghc=ok staging-options="-XRebindableSyntax -Werror=unused-matches -Werror=unused-local-binds -Werror=name-shadowing -Werror=unused-imports -Werror=unused-top-binds -Werror=incomplete-patterns" ghc-staged=fail:GHC-76037 fork=fail:GHC-40910,GHC-76037,GHC-63397 run=yes}
module Main (main) where

import Data.Char (isDigit, toUpper)
import Prelude
  ( Bool (False, True), IO, Int, Maybe (Just, Nothing), String, length
  , lines, map, mapM_, putStrLn, read, show, words, (*), (++), (==), (>)
  )

data Item = Item String Int

parseItem :: String -> Maybe Item
parseItem line = case words line of
  [name, count] -> Just (Item name (read count))
  _ -> Nothing

inStock :: Item -> Bool
inStock (Item name count)
  | count > 0 = True
  | count == 0 = False

label :: Item -> String
label (Item name count) = map toUpper name ++ ": " ++ show count
  where
    doubled = count * 2

report :: [String] -> [String]
report lines = [label item | Just item <- map parseItem lines, inStock item]

itemCount :: [Item] -> Int
itemCount items = length items

stock :: String
stock = "apples 3\npears 0\nplums 5"

main :: IO ()
main = mapM_ putStrLn (report (lines stock))
```

Four rewrites answer them:

- `name` becomes a wildcard
  ([Unused pattern variables](transformations/bindings.md)).
- `fromInteger` joins the Prelude import
  ([Syntax uses the names in scope](transformations/imports.md)).
- `doubled` is deleted with its `where`
  ([Unused local bindings](transformations/bindings.md)).
- `report`'s argument is renamed `rows`, with its use
  ([Shadowing](transformations/bindings.md)).

## After renaming: unused imports and definitions

With every name resolved and the types checked, the fork reports what is
unused at the top level: the import of `isDigit`, which nothing ever
used; the import of `(*)`, which only `doubled` used; and `itemCount`,
which nothing calls.

```{.haskell example=second-worked-port variant=second staging-options="-XRebindableSyntax -Werror=unused-matches -Werror=unused-local-binds -Werror=name-shadowing -Werror=unused-imports -Werror=unused-top-binds -Werror=incomplete-patterns" ghc-staged=fail:GHC-38856,GHC-40910,GHC-62161 fork=fail:GHC-38856,GHC-40910 run=yes}
module Main (main) where

import Data.Char (isDigit, toUpper)
import Prelude
  ( Bool (False, True), IO, Int, Maybe (Just, Nothing), String, fromInteger
  , length, lines, map, mapM_, putStrLn, read, show, words, (*), (++), (==)
  , (>)
  )

data Item = Item String Int

parseItem :: String -> Maybe Item
parseItem line = case words line of
  [name, count] -> Just (Item name (read count))
  _ -> Nothing

inStock :: Item -> Bool
inStock (Item _ count)
  | count > 0 = True
  | count == 0 = False

label :: Item -> String
label (Item name count) = map toUpper name ++ ": " ++ show count

report :: [String] -> [String]
report rows = [label item | Just item <- map parseItem rows, inStock item]

itemCount :: [Item] -> Int
itemCount items = length items

stock :: String
stock = "apples 3\npears 0\nplums 5"

main :: IO ()
main = mapM_ putStrLn (report (lines stock))
```

The rewrites delete the two import items and the definition
([Unused imports](transformations/imports.md),
[Unused top-level definitions](transformations/bindings.md)).

## A rewrite that causes the next error

`itemCount` was the only user of `length`, so deleting it leaves that
import unused, and the next compilation reports it. A deletion can always
do this; compiling again is how the port finds out.

```{.haskell example=second-worked-port variant=third staging-options="-XRebindableSyntax -Werror=unused-matches -Werror=unused-local-binds -Werror=name-shadowing -Werror=unused-imports -Werror=unused-top-binds -Werror=incomplete-patterns" ghc-staged=fail:GHC-38856,GHC-62161 fork=fail:GHC-38856 run=yes}
module Main (main) where

import Data.Char (toUpper)
import Prelude
  ( Bool (False, True), IO, Int, Maybe (Just, Nothing), String, fromInteger
  , length, lines, map, mapM_, putStrLn, read, show, words, (++), (==), (>)
  )

data Item = Item String Int

parseItem :: String -> Maybe Item
parseItem line = case words line of
  [name, count] -> Just (Item name (read count))
  _ -> Nothing

inStock :: Item -> Bool
inStock (Item _ count)
  | count > 0 = True
  | count == 0 = False

label :: Item -> String
label (Item name count) = map toUpper name ++ ": " ++ show count

report :: [String] -> [String]
report rows = [label item | Just item <- map parseItem rows, inStock item]

stock :: String
stock = "apples 3\npears 0\nplums 5"

main :: IO ()
main = mapM_ putStrLn (report (lines stock))
```

The rewrite deletes `length` from the import list.

## The pattern-match checker: guards

The module now passes every earlier phase, and the checker finds that the
guards of `inStock` can all fail: `count > 0` and `count == 0` leave out
the negative counts, which `read` can produce.

```{.haskell example=second-worked-port variant=fourth staging-options="-XRebindableSyntax -Werror=unused-matches -Werror=unused-local-binds -Werror=name-shadowing -Werror=unused-imports -Werror=unused-top-binds -Werror=incomplete-patterns" ghc-staged=fail:GHC-62161 fork=fail:GHC-62161 run=yes}
module Main (main) where

import Data.Char (toUpper)
import Prelude
  ( Bool (False, True), IO, Int, Maybe (Just, Nothing), String, fromInteger
  , lines, map, mapM_, putStrLn, read, show, words, (++), (==), (>)
  )

data Item = Item String Int

parseItem :: String -> Maybe Item
parseItem line = case words line of
  [name, count] -> Just (Item name (read count))
  _ -> Nothing

inStock :: Item -> Bool
inStock (Item _ count)
  | count > 0 = True
  | count == 0 = False

label :: Item -> String
label (Item name count) = map toUpper name ++ ": " ++ show count

report :: [String] -> [String]
report rows = [label item | Just item <- map parseItem rows, inStock item]

stock :: String
stock = "apples 3\npears 0\nplums 5"

main :: IO ()
main = mapM_ putStrLn (report (lines stock))
```

The last guard becomes `otherwise` ([Guards](transformations/patterns.md)),
which leaves `(==)` unused, so the same rewrite deletes it from the
import list. ghc-condensed now accepts the module.

```{.haskell example=second-worked-port variant=after staging-options="-XRebindableSyntax -Werror=unused-matches -Werror=unused-local-binds -Werror=name-shadowing -Werror=unused-imports -Werror=unused-top-binds -Werror=incomplete-patterns" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.Char (toUpper)
import Prelude
  ( Bool (False, True), IO, Int, Maybe (Just, Nothing), String, fromInteger
  , lines, map, mapM_, otherwise, putStrLn, read, show, words, (++), (>)
  )

data Item = Item String Int

parseItem :: String -> Maybe Item
parseItem line = case words line of
  [name, count] -> Just (Item name (read count))
  _ -> Nothing

inStock :: Item -> Bool
inStock (Item _ count)
  | count > 0 = True
  | otherwise = False

label :: Item -> String
label (Item name count) = map toUpper name ++ ": " ++ show count

report :: [String] -> [String]
report rows = [label item | Just item <- map parseItem rows, inStock item]

stock :: String
stock = "apples 3\npears 0\nplums 5"

main :: IO ()
main = mapM_ putStrLn (report (lines stock))
```

## Staging the same port with GHC

Under the staging options of the chapters concerned, as the captions name
them, GHC's first compilation reports only the missing `fromInteger`: a name
not in scope is an error to GHC as well, and it stops the renamer before the
warnings beside it are reported. The fork reports all four kinds of error
there, since all four are errors to it. From the second round on, GHC
reports what the fork reports, and the guards that can fail as well, since a
warning does not stop its phase. GHC accepts the module where the fork does.
