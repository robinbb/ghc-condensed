---
title: The porting loop
summary: >-
  How to port a module: compile it with ghc-condensed, look up the first
  error's diagnostic code, apply that code's rewrite, and compile again,
  keeping every step acceptable to GHC.
codes:
  - GHC-76037
  - GHC-62161
---

A port is a loop, run once for each error:

1.  Compile the module with ghc-condensed.
2.  Take the first error, and read its diagnostic code, the `GHC-nnnnn`
    on the message's first line.
3.  Look the code up in the [index of codes](codes.md), which links to the
    sections and examples that treat it; an agent can read the same
    mapping from `rules.json`.
4.  Rewrite the code as the section's example does.
5.  Compile again, with ghc-condensed and with GHC.

Warning flags do not shorten the loop. The errors that the fork adds are
errors whatever the flags: `-w` does not silence them, and most of the
flags that controlled them are deleted, so that naming one is an error of
its own.

## Why a fixed module reports new errors

GHC checks a module in phases: it parses the module, resolves its names
(the renamer), checks its types (the typechecker), and then checks its
pattern matches. A phase that finds an error stops the module, so the
errors of later phases appear only once the earlier ones are fixed. A
module that fails for a name not in scope reports nothing yet about its
patterns, however many of them can fail.

The example below needs two rewrites. The fork reports only the first
error, a missing `fromInteger`.

```{.haskell example=two-phases variant=before ghc=ok fork=fail:GHC-76037 run=yes}
module Main (main) where

import Prelude (IO, Int, Maybe (Nothing), print)

size :: Maybe Int -> Int
size Nothing = 0

main :: IO ()
main = print (size Nothing)
```

With `fromInteger` imported, the module gets as far as the pattern-match
checker, which reports that `size` has no equation for `Just`.

```{.haskell example=two-phases variant=halfway fork=fail:GHC-62161 run=yes}
module Main (main) where

import Prelude (IO, Int, Maybe (Nothing), fromInteger, print)

size :: Maybe Int -> Int
size Nothing = 0

main :: IO ()
main = print (size Nothing)
```

The second rewrite adds the missing equation, and ghc-condensed accepts
the module.

```{.haskell example=two-phases variant=after fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, Maybe (Just, Nothing), fromInteger, print)

size :: Maybe Int -> Int
size Nothing = 0
size (Just _) = 1

main :: IO ()
main = print (size Nothing)
```

Within one phase, the compiler may report several errors at once, as the
[imports chapter](transformations/imports.md)'s first literal example
does. Across modules, `ghc --make` stops at the first module that fails,
unless it is given `-fkeep-going`, and a Cabal build stops at the first
failing module of each component.

## The port leaves GHC behind

A port produces a program for ghc-condensed. The check judges each
*before* variant with both compilers, since it is the program as GHC
accepts it, and every rewritten variant with ghc-condensed alone. A ported
program is not meant to compile with GHC, and the tutorial does not check
whether it does: some rewrites delete what GHC needs, such as the
`LANGUAGE` pragma of an extension that the fork has hard-coded on. A port
therefore belongs on a branch of its own, not in a code base that must go
on building with GHC.

What the port keeps is the program's behaviour. A rewrite that adds an
alternative for a case that the program never meets changes nothing that
it does; where the tutorial claims so, it runs the original with GHC and
the rewrite with ghc-condensed and compares their output.
