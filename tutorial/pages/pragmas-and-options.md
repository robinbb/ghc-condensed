---
title: Pragmas and options
summary: >-
  The appendix on names: deleted extensions in LANGUAGE pragmas, deleted
  warning flags and old spellings in options, pragmas that are misspelt or
  misplaced, documentation comments that document nothing, and warning
  flags whose default changed.
flags:
  - RecordPuns
  - LambdaCase
  - -Wunrecognised-warning-flags
  - -Wunrecognised-pragmas
  - -Wmisplaced-pragmas
  - -Winvalid-haddock
  - -Wunused-packages
  - -Wtrustworthy-safe
codes:
  - GHC-46537
  - GHC-88464
  - GHC-93741
  - GHC-04924
  - GHC-42044
  - GHC-28007
  - GHC-94458
  - GHC-05641
  - GHC-42258
---

This appendix treats what is only a name or an option: the rewrite is a
deletion or another spelling, and the program below it stays the same. A
port meets these errors first, since ghc-condensed reads a module's pragmas
before anything else. Read a pragma before you delete it, though. It says
which of the [transformations](transformations/index.md) the module will
need, and the [page of the flag](flags/index.md) links to them.

## Deleted extension names

ghc-condensed deletes 62 extensions. A `LANGUAGE` pragma that names one, or
its `No` form, is an error, `GHC-46537`, whether the fork has its behaviour
always on or always off. In the example, four of the five names are deleted.
The fork has the behaviour of all four, so the code needs no change.

```{.haskell example=deleted-extension-names variant=before ghc=ok staging-options="-XGADTs -XLambdaCase -XScopedTypeVariables -XTypeFamilies" ghc-staged=ok fork=fail:GHC-46537 run=yes}
{-# LANGUAGE GADTs, LambdaCase, NamedFieldPuns #-}
{-# LANGUAGE ScopedTypeVariables, TypeFamilies #-}
module Main (main) where

import Prelude (IO, String, putStrLn, (++))

data Shape = Named { label :: String } | Plain

describe :: Shape -> String
describe = \case
  Named { label } -> "a " ++ label
  Plain -> "a shape"

main :: IO ()
main = putStrLn
  (describe (Named { label = "square" }) ++ ", " ++ describe Plain)
```

Only the first name is reported in each compilation. To save rounds, look up
every name of the module's pragmas in the [flags' pages](flags/index.md) at
once, and delete all those that are there.

```{.haskell example=deleted-extension-names variant=after staging-options="-XGADTs -XLambdaCase -XScopedTypeVariables -XTypeFamilies" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE NamedFieldPuns #-}
module Main (main) where

import Prelude (IO, String, putStrLn, (++))

data Shape = Named { label :: String } | Plain

describe :: Shape -> String
describe = \case
  Named { label } -> "a " ++ label
  Plain -> "a shape"

main :: IO ()
main = putStrLn
  (describe (Named { label = "square" }) ++ ", " ++ describe Plain)
```

What the deletion means depends on the name:

- **The behaviour is always on**, as for most of the names. Delete the name,
  and the code stays. A few of these extensions change the meaning of a
  program that compiled without them; their pages say so and link to the
  rewrite.
- **The behaviour is always off**, as for Arrows or ApplicativeDo. Delete
  the name, and rewrite the code that used the extension.
- **The name was an old one**, as for RecordPuns; see the next section.

In an `-X` option, on the command line or in a build tool's configuration, a
deleted name is an unrecognised flag, which stops the compiler before it
reads any module.

### A name that turns syntax on

A program that compiled without an extension can use its syntax for
something else. LambdaCase has the one case that a program is likely to
meet: under it, `\cases` starts an expression with alternatives. Haskell2010
programs may have a lambda whose variable is called `cases`.

```{.haskell example=variable-named-cases variant=before ghc=ok staging-options="-XLambdaCase" ghc-staged=fail:GHC-88464 fork=fail:GHC-88464 run=yes}
{-# LANGUAGE Haskell2010 #-}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (+))

next :: Int -> Int
next = \cases -> cases + 1

main :: IO ()
main = print (next 1)
```

The rewrite gives the variable another name. After a backslash is the only
place where `cases` is a keyword.

```{.haskell example=variable-named-cases variant=after staging-options="-XLambdaCase" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE Haskell2010 #-}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (+))

next :: Int -> Int
next = \n -> n + 1

main :: IO ()
main = print (next 1)
```

### Staging with GHC

GHC has no option that rejects the name of an extension that it knows. The
staging options turn on what the fork always has on, `-XLambdaCase` and the
others, so the pragmas can be deleted while the code still builds with GHC,
as the captions show. That also finds the programs that an extension
changes. For an extension that the fork has off, delete the name and GHC
reports the code that used it, since a pragma overrides an option such as
`-XNoArrows`.

## Old names

GHC keeps old names of some extensions and warning flags, and warns that
they are deprecated. ghc-condensed has no old names of the ones below. Most
old names of extensions are names of what the fork always has on, so they
are deleted like any other. `RecordPuns` is the exception: its extension,
NamedFieldPuns, is still an extension, and is off unless the module names
it.

```{.haskell example=old-extension-name variant=before ghc=ok staging-options="-Werror=deprecated-flags" ghc-staged=fail:GHC-53692 fork=fail:GHC-46537 run=yes}
{-# LANGUAGE RecordPuns #-}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (+))

data Point = Point { x :: Int, y :: Int }

norm :: Point -> Int
norm (Point { x, y }) = x + y

main :: IO ()
main = print (norm (Point { x = 1, y = 2 }))
```

```{.haskell example=old-extension-name variant=after staging-options="-Werror=deprecated-flags" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE NamedFieldPuns #-}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (+))

data Point = Point { x :: Int, y :: Int }

norm :: Point -> Int
norm (Point { x, y }) = x + y

main :: IO ()
main = print (norm (Point { x = 1, y = 2 }))
```

A warning flag's old name gives way to the current one. A flag that no
longer controlled anything goes.

```{.haskell example=old-warning-name variant=before ghc=ok staging-options="-Werror=deprecated-flags" ghc-staged=fail:GHC-53692 fork=fail:GHC-93741 run=yes}
{-# OPTIONS_GHC -Wmissing-local-sigs -Wsemigroup #-}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "done"
```

```{.haskell example=old-warning-name variant=after staging-options="-Werror=deprecated-flags" ghc-staged=ok fork=ok run=yes}
{-# OPTIONS_GHC -Wmissing-local-signatures #-}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "done"
```

| Old name                                                              | Write instead                     |
| --------------------------------------------------------------------- | --------------------------------- |
| `RecordPuns`                                                          | `NamedFieldPuns`                  |
| `Rank2Types`, `PolymorphicComponents`, `PatternSignatures`            | nothing: always on                |
| `TypeInType`, `NullaryTypeClasses`, `ParallelArrays`                  | nothing: always on                |
| `AutoDeriveTypeable`                                                  | nothing: it did nothing           |
| `AlternativeLayoutRule`, `AlternativeLayoutRuleTransitional`          | nothing: there is one layout rule |
| `DoRec`                                                               | nothing; rewrite the `rec` blocks |
| `-Wmissing-local-sigs`                                                | `-Wmissing-local-signatures`      |
| `-Wmissing-exported-sigs`                                             | `-Wmissing-exported-signatures`   |
| `-Wbadly-staged-types`                                                | `-Wbadly-levelled-types`          |
| `-Wduplicate-constraints`                                             | `-Wredundant-constraints`         |
| `-Wwarnings-deprecations`                                             | `-Wdeprecations`                  |
| `-Wnot`                                                               | `-w`                              |
| `-Whi-shadowing`, `-Wsemigroup`, `-Wforall-identifier`                | nothing: they did nothing         |
| `-Wimplicit-kind-vars`, `-Wloopy-superclass-solve`                    | nothing: they did nothing         |
| `-Wmissing-monadfail-instances`, `-Wnoncanonical-monadfail-instances` | nothing: they did nothing         |
| `-Wcompat-unqualified-imports`                                        | nothing: it did nothing           |

### Staging with GHC

GHC's `-Werror=deprecated-flags` makes its warning about a deprecated name
an error, `GHC-53692`, and names the current one. It covers every name of
the table but `-Wwarnings-deprecations` and `-Wnot`, which GHC accepts
silently. It also reports deprecated names that ghc-condensed still has;
replacing those does no harm.

## Deleted warning flags

Most deleted warning flags belong to a warning that is now an error.
ghc-condensed does not know the flag in any form, `-W`, `-Wno-`, `-Werror=`,
`-Wwarn=` or `-Wno-error=`, and an unknown warning flag is itself an error,
`GHC-93741`; GHC only warns about one.

```{.haskell example=deleted-warning-flag variant=before ghc=ok fork=fail:GHC-93741 run=yes}
{-# OPTIONS_GHC -Wall -Wno-unused-matches -Wno-orphans #-}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "done"
```

```{.haskell example=deleted-warning-flag variant=after fork=ok run=yes}
{-# OPTIONS_GHC -Wall -Wno-orphans #-}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "done"
```

The pragma may have hidden a fault, which the next compilation reports. That
is why the staging stage starts by deleting such pragmas ([A module's own
options come last](porting.md)). The groups `-Wall`, `-Wextra`, `-Wcompat`
and `-Weverything` stay, and so does `-w`, which silences warnings but no
error of the fork. The group `-Wunused-binds` is gone with its members.

### The -fwarn- spellings

GHC still accepts `-fwarn-orphans` and `-fno-warn-orphans`, which were the
spellings before GHC 8. ghc-condensed does not, for any warning,
`GHC-04924`. The message says that the flag is unknown even where the
warning exists.

```{.haskell example=old-warning-spelling variant=before ghc=ok fork=fail:GHC-04924 run=yes}
{-# OPTIONS_GHC -fno-warn-orphans -fwarn-unused-imports #-}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "done"
```

Write `-W` for `-fwarn-` and `-Wno-` for `-fno-warn-`, and delete the flag
if its warning is among the deleted ones, as `-Wunused-imports` is.

```{.haskell example=old-warning-spelling variant=after fork=ok run=yes}
{-# OPTIONS_GHC -Wno-orphans #-}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "done"
```

### Staging with GHC

GHC knows all these flags and has no option that rejects them. Its
`-Werror=unrecognised-warning-flags` only finds a flag that GHC does not
know either. Search the source and the build files for the names of the
[flags' pages](flags/index.md) and for `-fwarn-` and `-fno-warn-`.

## Unrecognised pragmas

GHC warns about a pragma whose name it does not know, by default
(`-Wunrecognised-pragmas`), and ignores it. In ghc-condensed it is an error,
`GHC-42044`. The name is misspelt, as `INLNE` is here, or belongs to another
compiler.

```{.haskell example=unrecognised-pragma variant=before ghc=ok staging-options="-Werror=unrecognised-pragmas" ghc-staged=fail:GHC-42044 fork=fail:GHC-42044 run=yes}
{-# OPTIONS_HUGS -98 #-}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (+))

next :: Int -> Int
next n = n + 1
{-# INLNE next #-}

main :: IO ()
main = print (next 1)
```

ghc-condensed reports a pragma above the module's first declaration first
and alone, and the misspelt one in the next compilation. Deleting both
leaves the program as it was. Correcting the spelling is right too, and
turns on what the author wanted, which is worth a look: an `INLINE` that
never worked may not be needed.

```{.haskell example=unrecognised-pragma variant=after staging-options="-Werror=unrecognised-pragmas" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (+))

next :: Int -> Int
next n = n + 1

main :: IO ()
main = print (next 1)
```

The pragma of the tool HLint is the one that ghc-condensed accepts without
knowing it. For another tool's pragma, use an ordinary comment if the tool
reads one.

### Staging with GHC

GHC's `-Werror=unrecognised-pragmas` makes its warning an error with the
fork's code, `GHC-42044`. It goes further than the fork in one point: it
rejects HLint's pragma.

```{.haskell example=unrecognised-pragma variant=hlint staging-options="-Werror=unrecognised-pragmas" ghc-staged=fail:GHC-42044 fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (+))

next :: Int -> Int
next n = n + 1

{-# HLINT ignore main "Use print" #-}
main :: IO ()
main = print (next 1)
```

Keep such pragmas, and expect that error from GHC alone, or stage the module
without the option.

## Misplaced pragmas

A `LANGUAGE`, `OPTIONS_GHC` or `OPTIONS_HADDOCK` pragma counts only above
the `module` line. GHC ignores one below it, with a warning that is on by
default (`-Wmisplaced-pragmas`). In ghc-condensed it is an error,
`GHC-28007`, reported before the module is parsed.

```{.haskell example=misplaced-pragma variant=before ghc=ok staging-options="-Werror=misplaced-pragmas" ghc-staged=fail:GHC-28007 fork=fail:GHC-28007 run=yes}
module Main (main) where

{-# LANGUAGE OverloadedStrings #-}

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "done"
```

The fork's message suggests moving the pragma into the header. That turns on
an extension or an option that the program has never been compiled with. The
rewrite that keeps the program as it was deletes the pragma.

```{.haskell example=misplaced-pragma variant=after staging-options="-Werror=misplaced-pragmas" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "done"
```

### Staging with GHC

GHC's `-Werror=misplaced-pragmas` makes its warning an error with the fork's
code, `GHC-28007`.

## Documentation comments that document nothing

Under the option `-haddock`, the compiler reads documentation comments,
`-- |` and `-- ^`, and attaches each to a declaration, an argument or a
field. GHC discards one that it cannot attach, and says so only under
`-Winvalid-haddock`, which is off by default. In ghc-condensed it is an
error, `GHC-94458`. A second comment for the same thing is `GHC-05641`.
Without `-haddock` neither compiler looks, so a module can compile and fail
only when its documentation is built. Every variant of this example is
compiled with `-haddock`.

```{.haskell example=stray-doc-comment variant=before ghc=ok staging-options="-Werror=invalid-haddock" ghc-staged=fail:GHC-94458 ghc-options="-haddock" fork=fail:GHC-94458 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (+))

-- | Adds one.
next :: Int -> Int
next n = n + step
  where
    -- | The step.
    step = 1

main :: IO ()
main = print (next 1)
```

A local definition has no documentation. The rewrite makes the comment an
ordinary one.

```{.haskell example=stray-doc-comment variant=after staging-options="-Werror=invalid-haddock" ghc-staged=ok ghc-options="-haddock" fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (+))

-- | Adds one.
next :: Int -> Int
next n = n + step
  where
    -- The step.
    step = 1

main :: IO ()
main = print (next 1)
```

Other places where such a comment often stands are an expression, an
instance's body and the space above the imports. For a second comment, join
the two, or make one of them ordinary.

### Staging with GHC

GHC's `-Werror=invalid-haddock`, together with `-haddock`, makes its warning
an error with the fork's codes.

## Packages that no module uses

GHC can warn about a package that is named by `-package` or `-package-id`
and used by no module (`-Wunused-packages`), and does not by default. In
ghc-condensed such a package is an error, `GHC-42258`, under `-w` too, and
the flag is deleted. This example's *before* variant is compiled with
`-package containers`.

```{.haskell example=unused-package variant=before ghc=ok staging-options="-Werror=unused-packages" ghc-staged=fail:GHC-42258 ghc-options="-package containers" fork=fail:GHC-42258 run=yes}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "done"
```

The rewrite is in the options. The *after* variant is compiled without the
package.

```{.haskell example=unused-package variant=after staging-options="-Werror=unused-packages" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "done"
```

Cabal passes such an option for each entry of `build-depends`, so there the
rewrite deletes the entry. Delete the flag as well, in any spelling,
wherever it is named, as for the other [deleted warning
flags](#deleted-warning-flags).

The fork judges a home unit only when it knows all of the unit's modules:
when `ghc --make` or `ghc -M` took the unit's targets from the command line,
which is the case for every component that Cabal builds. GHCi, `ghc -e`,
`runghc` and programs that use the GHC API are never checked.

### Staging with GHC

GHC's `-Werror=unused-packages` makes its warning an error with the fork's
code, `GHC-42258`.

## Options whose default changed

### Modules marked Trustworthy

`-Wtrustworthy-safe` warns about a module that is marked `Trustworthy`
although the compiler can infer that it is `Safe`, `GHC-19244`. GHC has the
warning in `-Wall`; ghc-condensed has it on by default. It remains a
warning, and stops nothing. Mark the module `Safe`, or turn the warning off
with `-Wno-trustworthy-safe`.

### The pattern-match checker's limit

`-fmax-pmcheck-models` is 10,000 by default where GHC has 30, and a match
over the limit is an error ([Matches too large to
check](transformations/patterns.md)). A pragma that raised the limit for GHC
may now lower it.

### Staging with GHC

GHC's `-Wtrustworthy-safe` and `-fmax-pmcheck-models=10000` give GHC the
fork's defaults.
