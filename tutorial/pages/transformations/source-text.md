---
title: Source text
summary: >-
  What the compiler rejects before it reads any name: a tab character in
  code, a nested block at the column of the block around it, and a
  bidirectional formatting character.
flags:
  - -Wtabs
  - NondecreasingIndentation
  - -Wunicode-bidirectional-format-characters
codes:
  - GHC-94817
  - GHC-83865
  - GHC-07626
  - GHC-03272
---

The lexer and the parser read a module's text before anything else
happens to it, so their errors are the first that a port meets, and they
stop the module before any name is resolved
([The porting loop](../porting.md)).

## Tabs

GHC accepts a tab character in code and warns about it under `-Wtabs`, on
by default. ghc-condensed rejects it, `GHC-94817`, under `-w` too. It
reports the first tab of a module and counts the others, so one error
stands for every tab in the module. A tab inside a comment, a string or a
character literal is not code, and is accepted.

In the example below, the line after `main = do` begins with a tab and
the line after it with eight spaces, as an editor that mixes the two
writes them.

```{.haskell example=tab-in-layout variant=before ghc=ok staging-options="-Werror=tabs" ghc-staged=fail:GHC-94817 fork=fail:GHC-94817 run=yes}
module Main (main) where

import Prelude (IO, putStrLn, (>>))

main :: IO ()
main = do
	putStrLn "one"
        putStrLn "two"
```

GHC reads a tab as advancing to the next column that is a multiple of
eight, plus one: here, column 9. The rewrite replaces each tab in code
with the spaces that reach that same column, so that the layout and every
column that a message reports stay the same.

```{.haskell example=tab-in-layout variant=after ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn, (>>))

main :: IO ()
main = do
        putStrLn "one"
        putStrLn "two"
```

Do not replace a tab with an editor's usual indentation of two or four
spaces when other lines of the same block are indented with spaces: the
lines no longer line up, and the layout changes. Here the second line now
continues the first, and ghc-condensed rejects the result.

```{.haskell example=tab-in-layout variant=wrong fork=fail:GHC-83865}
module Main (main) where

import Prelude (IO, putStrLn, (>>))

main :: IO ()
main = do
  putStrLn "one"
        putStrLn "two"
```

When a block's lines are indented with tabs alone, replacing every tab
with the same number of spaces usually keeps the layout; the rewrite above
is the one that always does. Do not run a tool such as `expand` over the
whole file either: it also rewrites the tabs inside string and character
literals, which changes the program's values.

### Staging with GHC

GHC's `-Werror=tabs` makes its warning about a tab in code an error with the
fork's code, `GHC-94817`, as the captions of the *before* and *after*
variants show. GHC reports the tab and goes on checking the module, where
the fork stops at the first tab, so GHC may report later errors in the same
compilation.

## Nested blocks at the same column

Under NondecreasingIndentation, a leniency of Haskell 98, a nested `do`
block may start at the column of the block around it. GHC turns the
extension on for a module whose edition is Haskell98, or that names it;
ghc-condensed deletes it, so a nested block is always indented further than
the block that encloses it. In the example, the lambda's `do` block starts
at the column of the block of `main`.

```{.haskell example=nested-block-column variant=before ghc=ok staging-options="-XNoNondecreasingIndentation" ghc-staged=ok fork=fail:GHC-46537 run=yes}
{-# LANGUAGE NondecreasingIndentation #-}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, putStrLn, (*), (>>))

twice :: (Int -> IO ()) -> IO ()
twice f = f 1 >> f 2

main :: IO ()
main = do
  putStrLn "start"
  twice (\n -> do
  print n
  print (n * 10))
```

ghc-condensed reports the pragma first. Without the pragma, the layout rule
ends the lambda's block before its first line, which then belongs to the
outer block, and both compilers report a parse error, `GHC-07626`, at a
place that need not be the block's first line.

```{.haskell example=nested-block-column variant=halfway staging-options="-XNoNondecreasingIndentation" ghc-staged=fail:GHC-07626 fork=fail:GHC-07626}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, putStrLn, (*), (>>))

twice :: (Int -> IO ()) -> IO ()
twice f = f 1 >> f 2

main :: IO ()
main = do
  putStrLn "start"
  twice (\n -> do
  print n
  print (n * 10))
```

The rewrite indents every line of the nested block further.

```{.haskell example=nested-block-column variant=after staging-options="-XNoNondecreasingIndentation" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, putStrLn, (*), (>>))

twice :: (Int -> IO ()) -> IO ()
twice f = f 1 >> f 2

main :: IO ()
main = do
  putStrLn "start"
  twice (\n -> do
    print n
    print (n * 10))
```

### Staging with GHC

GHC's `-XNoNondecreasingIndentation` turns the leniency off for a module
whose edition turns it on. A module's own pragma overrides the option, as
the *before* variant's caption shows, so delete the extension's name from
the pragmas first; GHC then rejects the module with the fork's code.

## Bidirectional formatting characters

The Unicode characters U+202A to U+202E and U+2066 to U+2069 change the
direction in which an editor shows the text around them. They can make a
program look unlike what the compiler reads. GHC warns about one in a source
file by default (`-Wunicode-bidirectional-format-characters`); in
ghc-condensed it is an error, `GHC-03272`, in code, comments and literals
alike, and it stops the module before the parse. The comment of this example
has two that most editors do not show: U+2067 before the Hebrew word and
U+2069 after it.

```{.haskell example=bidirectional-comment variant=before ghc=ok staging-options="-Werror=unicode-bidirectional-format-characters" ghc-staged=fail:GHC-03272 fork=fail:GHC-03272 run=yes}
module Main (main) where

import Prelude (IO, putStrLn)

-- Labels in Hebrew: ⁧שלום⁩.
main :: IO ()
main = putStrLn "labels"
```

The rewrite deletes the characters. Right-to-left text itself is accepted.

```{.haskell example=bidirectional-comment variant=after staging-options="-Werror=unicode-bidirectional-format-characters" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn)

-- Labels in Hebrew: שלום.
main :: IO ()
main = putStrLn "labels"
```

In a string literal, a program that needs the character writes it as an
escape, `"\x2067"`. GHC already requires that: a bidirectional formatting
character written raw in a string literal is a lexical error there,
`GHC-21231`.

### Staging with GHC

GHC's `-Werror=unicode-bidirectional-format-characters` makes its warning an
error with the fork's code, `GHC-03272`.
