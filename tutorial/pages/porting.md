---
title: The porting loop
summary: >-
  How to port a program in two stages: first with GHC under options that
  make it behave like the fork, while the code still builds with GHC, then
  with ghc-condensed; each stage a loop of compiling, looking up the first
  error's diagnostic code, and applying its rewrite.
codes:
  - GHC-76037
  - GHC-62161
  - GHC-93741
---

A port has two stages, and each runs the same loop.

1.  **Staging, with GHC.** Compile the original code with GHC and the
    [staging options](staging.md), which make GHC reject, as nearly as it
    can, what ghc-condensed rejects. Each error that GHC then reports is
    one that the fork reports too, usually with the same diagnostic code,
    and its rewrite is one that the fork needs. The code goes on building
    with GHC throughout, so this stage can be done in the original code
    base, one change at a time.
2.  **The move, to ghc-condensed.** Compile the staged code with
    ghc-condensed. What it still reports is what GHC cannot approximate
    ([Staging a port with GHC](staging.md) lists it). From here on, the
    code is written for the fork: the tutorial does not check whether GHC
    still accepts it.

The staging stage is optional. It saves rounds with the fork, and lets the
changes land while the code still builds with GHC, but the fork itself
reports everything that the port must change. Without a stock GHC to stage
with, start with the move.

The loop, in either stage:

1.  Compile the module with the stage's compiler.
2.  Take the first error, and read its diagnostic code, the `GHC-nnnnn`
    on the message's first line.
3.  Look the code up in the [index of codes](codes.md), which links to the
    sections and examples that treat it; an agent can read the same
    mapping from `rules.json`.
4.  Rewrite the code as the section's example does.
5.  Compile again.

Every section of the [transformations](transformations/index.md) says how
to stage its change with GHC, and its examples check that claim: their
captions give GHC's verdict under those options beside the fork's.

A package built with cabal-install moves to the fork's tools before any of
its modules change: the fork's cabal-install, alex and happy write modules
that the fork accepts, and the stock ones do not ([Package
descriptions](transformations/packages.md)). cabal-install reports some
errors itself, before the compiler sees a module, with a code of its own,
`Cabal-nnnn`, which the index of codes lists beside GHC's.

## Why a fixed module reports new errors

GHC checks a module in phases: it parses the module, resolves its names
(the renamer), checks its types (the typechecker), and then checks its
pattern matches. A phase that finds an error stops the module, so the
errors of later phases appear only once the earlier ones are fixed. A
module that fails for a name not in scope reports nothing yet about its
patterns, however many of them can fail.

The example below needs two rewrites. The fork reports only the first
error, a missing `fromInteger`, and so does GHC under the staging options
of the two chapters concerned.

```{.haskell example=two-phases variant=before ghc=ok staging-options="-XRebindableSyntax -Werror=incomplete-patterns" ghc-staged=fail:GHC-76037 fork=fail:GHC-76037 run=yes}
module Main (main) where

import Prelude (IO, Int, Maybe (Nothing), print)

size :: Maybe Int -> Int
size Nothing = 0

main :: IO ()
main = print (size Nothing)
```

With `fromInteger` imported, the module gets as far as the pattern-match
checker, which reports that `size` has no equation for `Just`.

```{.haskell example=two-phases variant=halfway ghc-staged=fail:GHC-62161 fork=fail:GHC-62161 run=yes}
module Main (main) where

import Prelude (IO, Int, Maybe (Nothing), fromInteger, print)

size :: Maybe Int -> Int
size Nothing = 0

main :: IO ()
main = print (size Nothing)
```

The second rewrite adds the missing equation, and both judges accept the
module.

```{.haskell example=two-phases variant=after ghc-staged=ok fork=ok run=yes}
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
failing module of each component. For a package whose modules do not
import the Prelude, which is where most of a port's first errors come
from, [A package without Prelude
imports](transformations/imports.md#a-package-without-prelude-imports)
writes every module's list at once.

## A module's own options come last

GHC reads a module's `OPTIONS_GHC` pragma after its command line, so a
pragma that turns a warning off, by name or with `-w`, overrides the
staging option that makes the warning an error. Such a module passes the
staging stage with its fault intact. So does every module of a command
line that puts `-w` after the staging options. ghc-condensed, for its
part, rejects the pragma, since it names a deleted warning flag
(`GHC-93741`).

```{.haskell example=pragma-overrides-staging variant=before ghc=ok staging-options="-Werror=incomplete-patterns" ghc-staged=ok fork=fail:GHC-93741 run=yes}
{-# OPTIONS_GHC -Wno-incomplete-patterns #-}

module Main (main) where

import Prelude (IO, Int, Maybe (Nothing), fromInteger, print)

size :: Maybe Int -> Int
size Nothing = 0

main :: IO ()
main = print (size Nothing)
```

Delete such pragmas, and every option that turns a warning off, at the
start of the staging stage. GHC then reports what the pragma hid. The
appendix [Pragmas and options](pragmas-and-options.md) treats the names
and the spellings to look for.

```{.haskell example=pragma-overrides-staging variant=halfway ghc-staged=fail:GHC-62161 fork=fail:GHC-62161 run=yes}
module Main (main) where

import Prelude (IO, Int, Maybe (Nothing), fromInteger, print)

size :: Maybe Int -> Int
size Nothing = 0

main :: IO ()
main = print (size Nothing)
```

## The program's behaviour stays

A port changes how a program is written, not what it does. A rewrite that
adds an alternative for a case that the program never meets changes
nothing that it does; where the tutorial claims so, it runs the original
with GHC and each rewrite with the compilers that judge it, and requires
the same output.

Warning flags do not shorten the loop of the second stage. The errors
that the fork adds are errors whatever the flags: `-w` does not silence
them, and most of the flags that controlled them are deleted, so that
naming one is an error of its own.
