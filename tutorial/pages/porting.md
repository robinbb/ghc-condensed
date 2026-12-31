---
title: The porting loop
summary: >-
  How to port a program in two stages: first with GHC under options that
  make it behave like the fork, while the code still builds with GHC, then
  with ghc-condensed; each stage a loop of compiling, looking up the first
  error's diagnostic code, and applying its rewrite. The configurations of a
  package that its build does not compile. A list of the changes that no
  compiler reports, with a search for each.
codes:
  - GHC-76037
  - GHC-62161
  - GHC-93741
  - GHC-40910
  - GHC-88464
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

The loop finds what the compilers report. A few changes are reported by
neither; [the last section](#changes-that-no-compiler-reports) lists them,
with a search for each. Run those searches before the first stage, while the
original code is still there to compare.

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

## Code that the build does not compile

A compiler judges only the code that it is given. CPP drops the branches of
a conditional that are not taken, a Cabal flag can leave out whole modules,
and `cabal build` leaves out test suites and benchmarks unless they are
enabled. A build that succeeds says nothing about any of these, and the
rewrites themselves can break them. Here only the checks use the parameter
`limit`, and the checks are off:

```{.haskell example=unbuilt-branch variant=before ghc=ok staging-options="-Werror=unused-matches" ghc-staged=fail:GHC-40910 fork=fail:GHC-40910 run=yes}
{-# LANGUAGE CPP #-}
module Main (main) where

import Prelude (IO, Int, fromInteger, otherwise, print)
#if defined(CHECKS)
import Prelude (error, (>))
#endif

element :: Int -> Int -> Int
element limit i
#if defined(CHECKS)
  | i > limit = error "element: too large"
#endif
  | otherwise = i

main :: IO ()
main = print (element 9 4)
```

With a wildcard for `limit`, the usual rewrite, the module compiles, but
with `-DCHECKS` it no longer does:

```{.haskell example=unbuilt-branch variant=wildcard ghc-options="-DCHECKS" fork=fail:GHC-88464}
{-# LANGUAGE CPP #-}
module Main (main) where

import Prelude (IO, Int, fromInteger, otherwise, print)
#if defined(CHECKS)
import Prelude (error, (>))
#endif

element :: Int -> Int -> Int
element _ i
#if defined(CHECKS)
  | i > limit = error "element: too large"
#endif
  | otherwise = i

main :: IO ()
main = print (element 9 4)
```

```{.haskell .hidden example=unbuilt-branch variant=wildcard-unchecked fork=ok run=yes}
{-# LANGUAGE CPP #-}
module Main (main) where

import Prelude (IO, Int, fromInteger, otherwise, print)
#if defined(CHECKS)
import Prelude (error, (>))
#endif

element :: Int -> Int -> Int
element _ i
#if defined(CHECKS)
  | i > limit = error "element: too large"
#endif
  | otherwise = i

main :: IO ()
main = print (element 9 4)
```

A name that begins with an underscore serves both configurations, since it
is never reported as unused and can still be used:

```{.haskell example=unbuilt-branch variant=after staging-options="-Werror=unused-matches" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE CPP #-}
module Main (main) where

import Prelude (IO, Int, fromInteger, otherwise, print)
#if defined(CHECKS)
import Prelude (error, (>))
#endif

element :: Int -> Int -> Int
element _limit i
#if defined(CHECKS)
  | i > _limit = error "element: too large"
#endif
  | otherwise = i

main :: IO ()
main = print (element 9 4)
```

```{.haskell .hidden example=unbuilt-branch variant=after-checked ghc-options="-DCHECKS" fork=ok run=yes}
{-# LANGUAGE CPP #-}
module Main (main) where

import Prelude (IO, Int, fromInteger, otherwise, print)
#if defined(CHECKS)
import Prelude (error, (>))
#endif

element :: Int -> Int -> Int
element _limit i
#if defined(CHECKS)
  | i > _limit = error "element: too large"
#endif
  | otherwise = i

main :: IO ()
main = print (element 9 4)
```

ghc-condensed's own copies of text and bytestring had this fault: three of
their Cabal flags, which no build of the fork turned on, had stopped
compiling. So build a package in each of its configurations before the port
is called done:

- **Test suites and benchmarks:** build with
  `cabal build all --enable-tests --enable-benchmarks`.
- **Cabal flags:** read the `flag` stanzas of the Cabal file, and build once
  with each flag at the value that is not its default, as in
  `cabal build all -f developer`.
- **Macros:** search the sources for `#if`. A macro that neither GHC nor
  Cabal defines is turned on with `--ghc-options=-DCHECKS`.
- **Old compilers:** a branch for an earlier version of GHC or of a library
  can go, since the port is for ghc-condensed alone.
- **Other systems:** a branch for another operating system or processor
  cannot be compiled here. Port it by reading, and record that it is
  untested.

## Changes that no compiler reports

The fork makes an error of nearly every place where it differs from GHC. The
changes below are the exceptions that this tutorial knows: the code
compiles, and the program does something else. Search for each before the
port, and compare the program's output with that of the GHC build after it.
A test suite that covers these places finds them too.

### Unchanged code with another meaning

The fork reports nothing at these places, so the loop never leads to them.

- **A negated product or quotient**, `-x * y` or `-x / y`, of the types of
  Data.Fixed and the time package, of `Complex`, or of a package's own
  numeric type. The fork negates `x`, and GHC the result. *Search:* each
  minus sign before a `*` or `/`, in code at one of these types or at any
  numeric type ([A negated product or
  quotient](transformations/syntax.md#a-negated-product-or-quotient)).
- **A negative literal** of the same types. The fork passes the negative
  number to `fromInteger` or `fromRational`. *Search:* each minus sign
  before a digit, in the same code ([Negative
  literals](transformations/syntax.md#negative-literals)).
- **A constant without a signature.** It may be computed again at each use,
  or take another default type. *Search:* compile with
  `-Wmissing-local-signatures` and look for a type with a class constraint
  and no argument; `-Wtype-defaults` reports the defaults ([Top-level
  bindings that were kept
  monomorphic](transformations/types.md#top-level-bindings-that-were-kept-monomorphic)).
- **A module's own `(>>=)`, `negate`, `ifThenElse` or the like.** The fork's
  syntax calls it, where GHC's calls the Prelude's. *Search:* the names that
  the section lists, in modules that hide the Prelude's, import it qualified
  or import a list from it ([A function of the module's
  own](transformations/imports.md#a-function-of-the-modules-own)).
- **The text of a type** that `typeOf` or `typeRep` gives. It has `Type`
  where GHC writes `*`. *Search:* `typeOf`, `typeRep`, `TypeRep` ([A type
  that the program
  prints](transformations/types.md#a-type-that-the-program-prints)).
- **An open file passed to a child process** by its descriptor's number. The
  child no longer inherits it. *Search:* `handleToFd`, `/dev/fd` and
  `/proc/self/fd`, in a program that starts others ([A file is closed in a
  child
  process](transformations/library.md#a-file-is-closed-in-a-child-process)).
- **A script that `runghc` runs.** Its output to a file or a pipe is written
  in blocks, so it can come after that of the programs that the script
  starts. *Search:* `runghc`, `runhaskell` and `ghc -e`, in scripts,
  Makefiles and the files of a continuous integration service ([`runghc`
  buffers a script's
  output](transformations/library.md#runghc-buffers-a-scripts-output)).
- **A character that an encoding lacks.** With an encoding that
  `mkTextEncoding` takes from the C library, the fork's program writes `*`
  where GHC's raises an exception. *Search:* `mkTextEncoding` ([A character
  that the encoding
  lacks](transformations/library.md#a-character-that-the-encoding-lacks)).
- **A program that runs without a locale** uses UTF-8 where GHC's uses
  ASCII. *Search:* programs that run in a container or as a service, and set
  no encoding ([The encoding without a
  locale](transformations/library.md#the-encoding-without-a-locale)).

### Code whose extension is gone

The fork rejects the pragma that names a deleted extension. Once it is
deleted, the code below can compile with another meaning.

- **A `do` block under ApplicativeDo** runs its statements one after the
  other, if its type has a `Monad` instance. *Search:* `ApplicativeDo`, in
  pragmas and Cabal files ([Applicative `do`
  blocks](transformations/do-notation.md#applicative-do-blocks)).
- **A literal such as `1e6` under NumDecimals** can become a `Double`.
  *Search:* `NumDecimals`, in the same places ([Integers with a decimal
  point or an
  exponent](transformations/syntax.md#integers-with-a-decimal-point-or-an-exponent)).

### Rewrites that change the program

Here the port itself makes the change: the fork reports the old code, and
accepts a rewrite that is not quite the same. There is nothing to search for
in the original. Check the rewrite when you make it.

| The error                  | The rewrite to check                                                    | What it can change                                       | Section                                                                                                                                                                |
| -------------------------- | ----------------------------------------------------------------------- | -------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| A match that can fail      | `error` in the new alternative                                          | The exception's type and text                            | [Keeping the exception](transformations/patterns.md#keeping-the-exception)                                                                                             |
| A pattern binding          | A `case` around the rest of the block                                   | The program fails earlier                                | [Several variables](transformations/patterns.md#several-variables)                                                                                                     |
| An unreachable clause      | The clause deleted                                                      | An argument is no longer evaluated                       | [A right-hand side that is never reached](transformations/patterns.md#a-right-hand-side-that-is-never-reached)                                                         |
| `head`, `tail` and `init`  | One alternative for the empty list and for the other lists              | A failure becomes a result                               | [Several of the functions on one list](transformations/library.md#several-of-the-functions-on-one-list)                                                                |
| `tail`                     | `drop 1`                                                                | A failure becomes an empty list                          | [`drop 1` for `tail`](transformations/library.md#drop-1-for-tail)                                                                                                      |
| `head` in a pipeline       | `mapMaybe listToMaybe` for `map head`                                   | A failure becomes a shorter list                         | [In a pipeline](transformations/library.md#in-a-pipeline)                                                                                                              |
| A discarded result         | `_ <- e`                                                                | The monad's own `(>>)` is not called                     | [A monad with its own `(>>)`](transformations/do-notation.md#a-monad-with-its-own)                                                                                     |
| A discarded result         | `mapM_` for `mapM`                                                      | `(>>)` joins the actions, not `(<*>)`                    | [`mapM_` for `mapM`](transformations/do-notation.md#mapm_-for-mapm)                                                                                                    |
| Applicative `do` blocks    | A new `Monad` instance                                                  | The statements run one after the other                   | [Applicative `do` blocks](transformations/do-notation.md#applicative-do-blocks)                                                                                        |
| A non-canonical instance   | `(>>)` moved to `(*>)`, without `(>>) = (*>)`                           | `(>>)` calls `(>>=)`                                     | [Non-canonical `Monad` instances](transformations/classes.md#non-canonical-monad-instances)                                                                            |
| A non-canonical instance   | A derived `Applicative` for a hand-written one                          | `(<*>)` becomes the wrapped type's                       | [A derived `Monad` instance](transformations/classes.md#a-derived-monad-instance)                                                                                      |
| A missing strategy         | `deriving newtype`                                                      | The instance is the wrapped type's, not the defaults     | [Deriving without a strategy](transformations/classes.md#deriving-without-a-strategy)                                                                                  |
| Shadowing                  | A new name, with one use left at the old name                           | That use means the outer binding                         | [Shadowing](transformations/bindings.md#shadowing)                                                                                                                     |
| An unused strict binding   | The binding deleted                                                     | Its expression is no longer evaluated                    | [Unused local bindings](transformations/bindings.md#unused-local-bindings)                                                                                             |
| An overflowed literal      | The number that was meant                                               | The value, which GHC had wrapped around                  | [Literals that do not fit their type](transformations/syntax.md#literals-that-do-not-fit-their-type)                                                                   |
