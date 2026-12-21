---
title: Source text
summary: >-
  What the lexer rejects before anything else is read: a tab character in
  code is an error.
flags:
  - -Wtabs
codes:
  - GHC-94817
  - GHC-83865
---

The lexer reads a module's characters before anything else happens to
it, so its errors are the first that a port meets, and they stop the
module before any name is resolved ([The porting loop](../porting.md)).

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
