---
title: Package descriptions
summary: >-
  A package is built with the fork's cabal-install, whose generated modules
  the fork accepts. Its description names no deleted extension, spells its
  warning flags with -W and names none that is deleted, and lists only the
  dependencies that a module uses, the setup script's included.
flags:
  - ScopedTypeVariables
  - RebindableSyntax
  - -Wunused-packages
codes:
  - GHC-46537
  - GHC-42258
  - Cabal-7107
  - GHC-93741
  - Cabal-7125
---

Most programs reach a compiler through cabal-install, which reads the
package's description (its `.cabal` file), writes some modules of its own
and runs `ghc` with options taken from the description. A port therefore
changes the description as well as the modules, and changes the tool:
the fork's cabal-install, built from the fork's sources beside its `ghc`,
writes modules that the fork accepts. Some of the errors in this chapter
come from cabal-install itself, before any module is compiled; their codes
are cabal-install's (`Cabal-nnnn`). Every example here is a package that
`cabal build` builds, offline, with one set of tools or the other, as its
caption says: the stock tools (cabal-install 3.16) or the fork's.

## Build with the fork's cabal-install

cabal-install writes a module `Paths_` followed by the package's name for a
package that lists it, and a module `PackageInfo_` for one that lists that.
The stock cabal-install writes `{-# LANGUAGE NoRebindableSyntax #-}` at the
top of both. RebindableSyntax is a deleted extension, hard-coded on, so the
fork rejects the name in the generated module, with `GHC-46537`, and the
message names a file under the build directory, not one of the package's.

```{.cabal example=paths-module variant=before build=cabal file=greet.cabal ghc=ok fork=fail:GHC-46537 run=yes}
cabal-version: 3.0
name:          greet
version:       0.1
build-type:    Simple

executable greet
  main-is:          Main.hs
  hs-source-dirs:   src
  other-modules:    Paths_greet
  autogen-modules:  Paths_greet
  build-depends:    base
  default-language: Haskell2010
```

```{.haskell example=paths-module variant=before file=src/Main.hs}
module Main (main) where

import Data.Version (showVersion)
import Paths_greet (version)
import Prelude (IO, putStrLn, (++))

main :: IO ()
main = putStrLn ("greet " ++ showVersion version)
```

The rewrite changes no file: the fork's cabal-install writes the module
without the extension's name, and the package builds.

```{.cabal example=paths-module variant=after file=greet.cabal fork=ok run=yes}
cabal-version: 3.0
name:          greet
version:       0.1
build-type:    Simple

executable greet
  main-is:          Main.hs
  hs-source-dirs:   src
  other-modules:    Paths_greet
  autogen-modules:  Paths_greet
  build-depends:    base
  default-language: Haskell2010
```

```{.haskell .hidden example=paths-module variant=after file=src/Main.hs}
module Main (main) where

import Data.Version (showVersion)
import Paths_greet (version)
import Prelude (IO, putStrLn, (++))

main :: IO ()
main = putStrLn ("greet " ++ showVersion version)
```

A `PackageInfo_` module, which `cabal-version: 3.12` and later can list,
fails and is cured in the same way.

```{.cabal example=package-info-module variant=before build=cabal file=hello.cabal ghc=ok fork=fail:GHC-46537 run=yes}
cabal-version: 3.12
name:          hello
version:       0.1
synopsis:      Says hello.
build-type:    Simple

executable hello
  main-is:          Main.hs
  hs-source-dirs:   src
  other-modules:    PackageInfo_hello
  autogen-modules:  PackageInfo_hello
  build-depends:    base
  default-language: Haskell2010
```

```{.haskell example=package-info-module variant=before file=src/Main.hs}
module Main (main) where

import PackageInfo_hello (synopsis)
import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn synopsis
```

```{.cabal example=package-info-module variant=after file=hello.cabal fork=ok run=yes}
cabal-version: 3.12
name:          hello
version:       0.1
synopsis:      Says hello.
build-type:    Simple

executable hello
  main-is:          Main.hs
  hs-source-dirs:   src
  other-modules:    PackageInfo_hello
  autogen-modules:  PackageInfo_hello
  build-depends:    base
  default-language: Haskell2010
```

```{.haskell .hidden example=package-info-module variant=after file=src/Main.hs}
module Main (main) where

import PackageInfo_hello (synopsis)
import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn synopsis
```

The rest of this chapter uses the fork's cabal-install for every variant
but the ones that show what the stock one does.

### Staging with GHC

GHC accepts `NoRebindableSyntax`, so no GHC option stages this change. It
is a change of tool, not of source: build with the fork's cabal-install
before anything else in the port.

## Build tools in the description

A component with an Alex or Happy source may name the tools in its
`build-tool-depends` field (`alex:alex`, `happy:happy`). The field names a
package, not a program: cabal-install's solver must find a package that
provides the executable, and add it to the build plan. Where no such
package is available, as in this tutorial's builds, which run offline with
only the compiler's own packages, the solver stops with `Cabal-7107` and
names the tool as an unknown package, before anything is compiled.

```{.cabal example=tool-field variant=wrong build=cabal file=tokens.cabal fork=fail:Cabal-7107}
cabal-version: 3.0
name:          tokens
version:       0.1
build-type:    Simple

executable tokens
  main-is:            Main.hs
  hs-source-dirs:     src
  other-modules:      Lexer
  build-depends:      base, array
  build-tool-depends: alex:alex
  default-language:   Haskell2010
```

```{.haskell example=tool-field variant=wrong file=src/Lexer.x}
{
module Lexer (Token (..), lexer) where

import Prelude
}

%wrapper "basic"

$digit = 0-9
$alpha = [a-z]

tokens :-
  $white+  ;
  $digit+  { \s -> TNum (read s) }
  $alpha+  { \s -> TWord s }
  \+       { \_ -> TPlus }

{
data Token = TNum Int | TWord String | TPlus
  deriving (Show)

lexer :: String -> [Token]
lexer = alexScanTokens
}
```

```{.haskell example=tool-field variant=wrong file=src/Main.hs}
module Main (main) where

import Lexer (lexer)
import Prelude (IO, mapM_, print)

main :: IO ()
main = mapM_ print (lexer "sum + 42")
```

The older field `build-tools`, which `cabal-version: 3.0` removed, is read
the same way.
```{.cabal example=tool-field variant=legacy file=tokens.cabal fork=fail:Cabal-7107}
cabal-version: 2.4
name:          tokens
version:       0.1
build-type:    Simple

executable tokens
  main-is:          Main.hs
  hs-source-dirs:   src
  other-modules:    Lexer
  build-depends:    base, array
  build-tools:      alex
  default-language: Haskell2010
```

```{.haskell .hidden example=tool-field variant=legacy file=src/Lexer.x}
{
module Lexer (Token (..), lexer) where

import Prelude
}

%wrapper "basic"

$digit = 0-9
$alpha = [a-z]

tokens :-
  $white+  ;
  $digit+  { \s -> TNum (read s) }
  $alpha+  { \s -> TWord s }
  \+       { \_ -> TPlus }

{
data Token = TNum Int | TWord String | TPlus
  deriving (Show)

lexer :: String -> [Token]
lexer = alexScanTokens
}
```

```{.haskell .hidden example=tool-field variant=legacy file=src/Main.hs}
module Main (main) where

import Lexer (lexer)
import Prelude (IO, mapM_, print)

main :: IO ()
main = mapM_ print (lexer "sum + 42")
```

The rewrite deletes the field. cabal-install still runs alex for every
`.x` file and happy for every `.y` file that a component lists, taking the
programs from its `--with-alex` and `--with-happy` options, which name the
fork's tools.
```{.cabal example=tool-field variant=after file=tokens.cabal fork=ok run=yes}
cabal-version: 3.0
name:          tokens
version:       0.1
build-type:    Simple

executable tokens
  main-is:          Main.hs
  hs-source-dirs:   src
  other-modules:    Lexer
  build-depends:    base, array
  default-language: Haskell2010
```

```{.haskell .hidden example=tool-field variant=after file=src/Lexer.x}
{
module Lexer (Token (..), lexer) where

import Prelude
}

%wrapper "basic"

$digit = 0-9
$alpha = [a-z]

tokens :-
  $white+  ;
  $digit+  { \s -> TNum (read s) }
  $alpha+  { \s -> TWord s }
  \+       { \_ -> TPlus }

{
data Token = TNum Int | TWord String | TPlus
  deriving (Show)

lexer :: String -> [Token]
lexer = alexScanTokens
}
```

```{.haskell .hidden example=tool-field variant=after file=src/Main.hs}
module Main (main) where

import Lexer (lexer)
import Prelude (IO, mapM_, print)

main :: IO ()
main = mapM_ print (lexer "sum + 42")
```

Where a package repository is configured, the solver may satisfy the field
from it instead, with a tool built from the stock sources, which writes
modules that the fork rejects ([Alex lexers](alex.md), [Happy
grammars](happy.md)). Check which alex and happy the build plan names
(`cabal build --dry-run` lists the packages that it builds) before you
keep the field.

### Staging with GHC

No GHC option stages this change: the failure is cabal-install's, and it
depends on where the tools come from, not on the compiler.

## Extension names in the description

A description names extensions in two fields: `default-extensions`, which
cabal-install turns on for every module of the component, and
`other-extensions`, which only declares that some module turns them on.
cabal-install asks the compiler which extensions it supports, and treats
both fields as requirements: a component that names a deleted extension in
either cannot be built with the fork, and the solver says so, with
`Cabal-7107`, before any module is compiled. This one uses a scoped type
variable, which the description's ScopedTypeVariables allows.

```{.cabal example=extension-field variant=before build=cabal tools=fork file=labels.cabal ghc=ok fork=fail:Cabal-7107 run=yes}
cabal-version: 3.0
name:          labels
version:       0.1
build-type:    Simple

executable labels
  main-is:            Main.hs
  hs-source-dirs:     src
  build-depends:      base
  default-language:   Haskell2010
  default-extensions: ScopedTypeVariables
```

```{.haskell example=extension-field variant=before file=src/Main.hs}
module Main (main) where

import Prelude (IO, Show, String, map, mapM_, putStrLn, show, (++))

describe :: forall a. Show a => [a] -> [String]
describe xs = map label xs
  where
    label :: a -> String
    label x = "item " ++ show x

main :: IO ()
main = mapM_ putStrLn (describe "ab")
```

Moving the name to `other-extensions` does not help: the solver rejects the
component for that field too.

```{.cabal example=extension-field variant=wrong file=labels.cabal fork=fail:Cabal-7107}
cabal-version: 3.0
name:          labels
version:       0.1
build-type:    Simple

executable labels
  main-is:          Main.hs
  hs-source-dirs:   src
  build-depends:    base
  default-language: Haskell2010
  other-extensions: ScopedTypeVariables
```

```{.haskell .hidden example=extension-field variant=wrong file=src/Main.hs}
module Main (main) where

import Prelude (IO, Show, String, map, mapM_, putStrLn, show, (++))

describe :: forall a. Show a => [a] -> [String]
describe xs = map label xs
  where
    label :: a -> String
    label x = "item " ++ show x

main :: IO ()
main = mapM_ putStrLn (describe "ab")
```

The rewrite deletes the name from both fields, and the field when nothing
is left in it. ScopedTypeVariables is hard-coded on in the fork, so the
module still means what it meant. For an extension hard-coded off, the
modules must first stop using what it allowed: its page in [the flags'
index](../flags/index.md) says which it is, and which chapter rewrites its
uses.

```{.cabal example=extension-field variant=after file=labels.cabal fork=ok run=yes}
cabal-version: 3.0
name:          labels
version:       0.1
build-type:    Simple

executable labels
  main-is:          Main.hs
  hs-source-dirs:   src
  build-depends:    base
  default-language: Haskell2010
```

```{.haskell .hidden example=extension-field variant=after file=src/Main.hs}
module Main (main) where

import Prelude (IO, Show, String, map, mapM_, putStrLn, show, (++))

describe :: forall a. Show a => [a] -> [String]
describe xs = map label xs
  where
    label :: a -> String
    label x = "item " ++ show x

main :: IO ()
main = mapM_ putStrLn (describe "ab")
```

### Staging with GHC

No GHC option makes GHC reject an extension's name in a description. Each
extension's own staging, on its page, stages what the fork does with the
code.

## Warning flags in the options

cabal-install passes a component's `ghc-options` to `ghc`. The fork has
deleted many warning flags, and the old spellings (`-fwarn-` and
`-fno-warn-`) of the ones that it keeps, and its `ghc` stops at either
before it compiles anything; cabal-install then reports the failed build,
with `Cabal-7125`. Here the fork reports the deleted flag first, with
`GHC-93741`.

```{.cabal example=warning-flag-field variant=before build=cabal tools=fork file=table.cabal ghc=ok fork=fail:GHC-93741 run=yes}
cabal-version: 3.0
name:          table
version:       0.1
build-type:    Simple

executable table
  main-is:          Main.hs
  hs-source-dirs:   src
  build-depends:    base
  default-language: Haskell2010
  ghc-options:      -Wall -fno-warn-missing-signatures -Wno-unused-packages
```

```{.haskell example=warning-flag-field variant=before file=src/Main.hs}
module Main (main) where

import Prelude (IO, putStrLn)

greeting = "hello"

main :: IO ()
main = putStrLn greeting
```

Once that flag is gone, the fork reports the old spelling, with a usage
error that has no code of its own and that suggests the `-W` spellings.

```{.cabal example=warning-flag-field variant=halfway file=table.cabal fork=fail:Cabal-7125}
cabal-version: 3.0
name:          table
version:       0.1
build-type:    Simple

executable table
  main-is:          Main.hs
  hs-source-dirs:   src
  build-depends:    base
  default-language: Haskell2010
  ghc-options:      -Wall -fno-warn-missing-signatures
```

```{.haskell .hidden example=warning-flag-field variant=halfway file=src/Main.hs}
module Main (main) where

import Prelude (IO, putStrLn)

greeting = "hello"

main :: IO ()
main = putStrLn greeting
```

The rewrite spells a flag that the fork keeps with `-W` and `-Wno-`, and
deletes a flag that the fork has deleted, whatever its spelling: the check
that it controlled is now always an error, or gone. The appendix [Pragmas
and options](../pragmas-and-options.md#deleted-warning-flags) lists both
kinds.

```{.cabal example=warning-flag-field variant=after file=table.cabal fork=ok run=yes}
cabal-version: 3.0
name:          table
version:       0.1
build-type:    Simple

executable table
  main-is:          Main.hs
  hs-source-dirs:   src
  build-depends:    base
  default-language: Haskell2010
  ghc-options:      -Wall -Wno-missing-signatures
```

```{.haskell .hidden example=warning-flag-field variant=after file=src/Main.hs}
module Main (main) where

import Prelude (IO, putStrLn)

greeting = "hello"

main :: IO ()
main = putStrLn greeting
```

### Staging with GHC

GHC accepts every old spelling and every flag that the fork deleted, and no
GHC option makes it reject them ([Pragmas and
options](../pragmas-and-options.md#deleted-warning-flags)).

## Dependencies that no module uses

cabal-install passes each entry of a component's `build-depends` to `ghc`
as a package, and the fork rejects a package that no module of the
component imports, with `GHC-42258`: the message names the package and the
component.

```{.cabal example=unused-dependency variant=before build=cabal tools=fork file=count.cabal ghc=ok staging-options="-Werror=unused-packages" ghc-staged=fail:GHC-42258 fork=fail:GHC-42258 run=yes}
cabal-version: 3.0
name:          count
version:       0.1
build-type:    Simple

executable count
  main-is:          Main.hs
  hs-source-dirs:   src
  build-depends:    base, containers
  default-language: Haskell2010
```

```{.haskell example=unused-dependency variant=before file=src/Main.hs}
module Main (main) where

import Prelude (IO, length, print, words)

main :: IO ()
main = print (length (words "one two three"))
```

The rewrite deletes the entry.

```{.cabal example=unused-dependency variant=after file=count.cabal staging-options="-Werror=unused-packages" ghc-staged=ok fork=ok run=yes}
cabal-version: 3.0
name:          count
version:       0.1
build-type:    Simple

executable count
  main-is:          Main.hs
  hs-source-dirs:   src
  build-depends:    base
  default-language: Haskell2010
```

```{.haskell .hidden example=unused-dependency variant=after file=src/Main.hs}
module Main (main) where

import Prelude (IO, length, print, words)

main :: IO ()
main = print (length (words "one two three"))
```

A `common` stanza hides the same fault: each component that imports the
stanza gets all of its dependencies, so a dependency that one component
uses is unused in another.

```{.cabal example=common-stanza-dependency variant=before build=cabal tools=fork file=tally.cabal ghc=ok staging-options="-Werror=unused-packages" ghc-staged=fail:GHC-42258 fork=fail:GHC-42258 run=yes}
cabal-version: 3.0
name:          tally
version:       0.1
build-type:    Simple

common shared
  build-depends:    base, containers
  default-language: Haskell2010

library
  import:          shared
  exposed-modules: Tally
  hs-source-dirs:  src

executable tally
  import:         shared
  main-is:        Main.hs
  hs-source-dirs: app
  build-depends:  tally
```

```{.haskell example=common-stanza-dependency variant=before file=src/Tally.hs}
module Tally (tally) where

import Data.Map (Map, fromListWith)
import Prelude (Int, String, fromInteger, words, zip, repeat, (+))

tally :: String -> Map String Int
tally s = fromListWith (+) (zip (words s) (repeat 1))
```

```{.haskell example=common-stanza-dependency variant=before file=app/Main.hs}
module Main (main) where

import Prelude (IO, print)
import Tally (tally)

main :: IO ()
main = print (tally "a b a")
```

The rewrite moves the dependency out of the stanza into the components
that use it.

```{.cabal example=common-stanza-dependency variant=after file=tally.cabal staging-options="-Werror=unused-packages" ghc-staged=ok fork=ok run=yes}
cabal-version: 3.0
name:          tally
version:       0.1
build-type:    Simple

common shared
  build-depends:    base
  default-language: Haskell2010

library
  import:          shared
  exposed-modules: Tally
  hs-source-dirs:  src
  build-depends:   containers

executable tally
  import:         shared
  main-is:        Main.hs
  hs-source-dirs: app
  build-depends:  tally
```

```{.haskell .hidden example=common-stanza-dependency variant=after file=src/Tally.hs}
module Tally (tally) where

import Data.Map (Map, fromListWith)
import Prelude (Int, String, fromInteger, words, zip, repeat, (+))

tally :: String -> Map String Int
tally s = fromListWith (+) (zip (words s) (repeat 1))
```

```{.haskell .hidden example=common-stanza-dependency variant=after file=app/Main.hs}
module Main (main) where

import Prelude (IO, print)
import Tally (tally)

main :: IO ()
main = print (tally "a b a")
```

The appendix's [Packages that no module
uses](../pragmas-and-options.md#packages-that-no-module-uses) says when the
fork checks a component, and when it does not.

### Staging with GHC

GHC's `-Werror=unused-packages`, in `ghc-options` or on cabal-install's
command line with `--ghc-options`, makes its warning an error with the
fork's code, `GHC-42258`.

## Custom setup scripts

A package with `build-type: Custom` has a script, `Setup.hs`, which
cabal-install compiles with the packages of the `custom-setup` stanza's
`setup-depends`. The stock cabal-install cannot build such a package with
the fork at all: its solver refuses the fork's Cabal library, which is newer
than the ones that it knows, with `Cabal-7107`.

```{.cabal example=custom-setup variant=before build=cabal file=setup.cabal ghc=ok staging-options="-Werror=unused-packages" ghc-staged=ok fork=fail:Cabal-7107 run=yes}
cabal-version: 3.0
name:          setup
version:       0.1
build-type:    Custom

custom-setup
  setup-depends: base, Cabal, containers

executable setup
  main-is:          Main.hs
  hs-source-dirs:   src
  build-depends:    base
  default-language: Haskell2010
```

```{.haskell example=custom-setup variant=before file=Setup.hs}
import Distribution.Simple (defaultMain)
import Prelude (IO)

main :: IO ()
main = defaultMain
```

```{.haskell example=custom-setup variant=before file=src/Main.hs}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "built"
```

The fork's cabal-install compiles the script, and the fork applies the same
rule to it as to a component: every package of `setup-depends` must be
imported, and here `containers` is not.

```{.cabal example=custom-setup variant=halfway file=setup.cabal fork=fail:GHC-42258}
cabal-version: 3.0
name:          setup
version:       0.1
build-type:    Custom

custom-setup
  setup-depends: base, Cabal, containers

executable setup
  main-is:          Main.hs
  hs-source-dirs:   src
  build-depends:    base
  default-language: Haskell2010
```

```{.haskell .hidden example=custom-setup variant=halfway file=Setup.hs}
import Distribution.Simple (defaultMain)
import Prelude (IO)

main :: IO ()
main = defaultMain
```

```{.haskell .hidden example=custom-setup variant=halfway file=src/Main.hs}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "built"
```

The rewrite deletes the entry.

```{.cabal example=custom-setup variant=after file=setup.cabal fork=ok run=yes}
cabal-version: 3.0
name:          setup
version:       0.1
build-type:    Custom

custom-setup
  setup-depends: base, Cabal

executable setup
  main-is:          Main.hs
  hs-source-dirs:   src
  build-depends:    base
  default-language: Haskell2010
```

```{.haskell .hidden example=custom-setup variant=after file=Setup.hs}
import Distribution.Simple (defaultMain)
import Prelude (IO)

main :: IO ()
main = defaultMain
```

```{.haskell .hidden example=custom-setup variant=after file=src/Main.hs}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "built"
```

### Staging with GHC

GHC's `-Werror=unused-packages`, passed with `--ghc-options`, does not
reach the script: GHC accepts the *before* variant under it. GHC cannot
stage this change.
