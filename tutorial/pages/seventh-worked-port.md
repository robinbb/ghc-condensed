---
title: A seventh worked port
summary: >-
  A package with an Alex lexer and a Happy grammar, ported in eight rounds:
  the tools first, then the description, then the generated modules'
  headers, and last the faults in the lexer's and the grammar's own code.
codes:
  - Cabal-7107
  - Cabal-7125
  - GHC-42258
  - GHC-76037
  - GHC-40910
  - GHC-53633
---

This port follows [the porting loop](porting.md) through a small package
built with cabal-install: a calculator whose lexer alex generates and whose
parser happy generates. It combines the three chapters on the build tools,
[Package descriptions](transformations/packages.md), [Alex
lexers](transformations/alex.md) and [Happy
grammars](transformations/happy.md), with [Names and
bindings](transformations/bindings.md) and
[Patterns](transformations/patterns.md). Every variant after the first is
built with the fork's tools.

## The package as GHC builds it

With the stock tools, the fork's first word comes from cabal-install's
solver: the description turns on LambdaCase, an extension that the fork has
deleted.

```{.cabal example=seventh-worked-port variant=before build=cabal file=calc.cabal ghc=ok staging-options="-XLambdaCase -Werror=unused-packages -Werror=unused-matches" ghc-staged=fail:GHC-42258 fork=fail:Cabal-7107 run=yes}
cabal-version: 3.0
name:          calc
version:       0.1
build-type:    Simple

executable calc
  main-is:            Main.hs
  hs-source-dirs:     src
  other-modules:      Lexer, Parser, Paths_calc
  autogen-modules:    Paths_calc
  build-depends:      base, array, containers
  default-language:   Haskell2010
  default-extensions: LambdaCase
  ghc-options:        -Wall -fno-warn-name-shadowing
```

```{.haskell example=seventh-worked-port variant=before file=src/Lexer.x}
{
module Lexer (Token (..), lexer) where
}

%wrapper "basic"

$digit = 0-9

tokens :-
  $white+  ;
  $digit+  { \s -> TNum (read s) }
  \+       { \s -> TPlus }
  \*       { \_ -> TTimes }

{
data Token = TNum Int | TPlus | TTimes
  deriving (Show)

lexer :: String -> [Token]
lexer = alexScanTokens
}
```

```{.haskell example=seventh-worked-port variant=before file=src/Parser.y}
{
module Parser (parse) where

import Lexer (Token (..))
}

%name parse
%tokentype { Token }
%error { parseError }

%token
  num { TNum $$ }
  '+' { TPlus }
  '*' { TTimes }

%left '+'
%left '*'
%%

Exp : Exp '+' Exp { $1 + $3 }
    | Exp '*' Exp { $1 * $3 }
    | num         { $1 }

{
parseError :: [Token] -> a
parseError tokens = error "parse error"
}
```

```{.haskell example=seventh-worked-port variant=before file=src/Main.hs}
module Main (main) where

import Data.Version (showVersion)
import Lexer (lexer)
import Parser (parse)
import Paths_calc (version)
import Prelude (IO, String, mapM_, putStrLn, show, (++), (.), (>>))

evaluate :: String -> String
evaluate = \case
  "" -> "nothing to evaluate"
  s -> show (parse (lexer s))

main :: IO ()
main = do
  putStrLn ("calc " ++ showVersion version)
  mapM_ (putStrLn . evaluate) ["1 + 2 * 3", ""]
```

## The tools and the description

The port begins with the tools, which no message has named yet: the stock
cabal-install would write `Paths_calc` with a deleted extension's name, and
the stock alex and happy would write pragmas that the fork rejects. With
the fork's tools, the solver still refuses LambdaCase. The fork has it
always on, so the rewrite deletes the field, and `\case` keeps its
meaning. The next round stops at the options: name shadowing is no longer
a warning that a flag turns off, and the old spelling of the flag is not
recognised.

```{.cabal example=seventh-worked-port variant=second file=calc.cabal ghc-staged=fail:GHC-42258 fork=fail:Cabal-7125}
cabal-version: 3.0
name:          calc
version:       0.1
build-type:    Simple

executable calc
  main-is:          Main.hs
  hs-source-dirs:   src
  other-modules:    Lexer, Parser, Paths_calc
  autogen-modules:  Paths_calc
  build-depends:    base, array, containers
  default-language: Haskell2010
  ghc-options:      -Wall -fno-warn-name-shadowing
```

```{.haskell .hidden example=seventh-worked-port variant=second file=src/Lexer.x}
{
module Lexer (Token (..), lexer) where
}

%wrapper "basic"

$digit = 0-9

tokens :-
  $white+  ;
  $digit+  { \s -> TNum (read s) }
  \+       { \s -> TPlus }
  \*       { \_ -> TTimes }

{
data Token = TNum Int | TPlus | TTimes
  deriving (Show)

lexer :: String -> [Token]
lexer = alexScanTokens
}
```

```{.haskell .hidden example=seventh-worked-port variant=second file=src/Parser.y}
{
module Parser (parse) where

import Lexer (Token (..))
}

%name parse
%tokentype { Token }
%error { parseError }

%token
  num { TNum $$ }
  '+' { TPlus }
  '*' { TTimes }

%left '+'
%left '*'
%%

Exp : Exp '+' Exp { $1 + $3 }
    | Exp '*' Exp { $1 * $3 }
    | num         { $1 }

{
parseError :: [Token] -> a
parseError tokens = error "parse error"
}
```

```{.haskell .hidden example=seventh-worked-port variant=second file=src/Main.hs}
module Main (main) where

import Data.Version (showVersion)
import Lexer (lexer)
import Parser (parse)
import Paths_calc (version)
import Prelude (IO, String, mapM_, putStrLn, show, (++), (.), (>>))

evaluate :: String -> String
evaluate = \case
  "" -> "nothing to evaluate"
  s -> show (parse (lexer s))

main :: IO ()
main = do
  putStrLn ("calc " ++ showVersion version)
  mapM_ (putStrLn . evaluate) ["1 + 2 * 3", ""]
```

The flag goes, since a shadowing binding is now always an error and this
package has none. The fork then compiles nothing: the description depends
on `containers`, which no module imports.

```{.cabal example=seventh-worked-port variant=third file=calc.cabal ghc-staged=fail:GHC-42258 fork=fail:GHC-42258}
cabal-version: 3.0
name:          calc
version:       0.1
build-type:    Simple

executable calc
  main-is:          Main.hs
  hs-source-dirs:   src
  other-modules:    Lexer, Parser, Paths_calc
  autogen-modules:  Paths_calc
  build-depends:    base, array, containers
  default-language: Haskell2010
  ghc-options:      -Wall
```

```{.haskell .hidden example=seventh-worked-port variant=third file=src/Lexer.x}
{
module Lexer (Token (..), lexer) where
}

%wrapper "basic"

$digit = 0-9

tokens :-
  $white+  ;
  $digit+  { \s -> TNum (read s) }
  \+       { \s -> TPlus }
  \*       { \_ -> TTimes }

{
data Token = TNum Int | TPlus | TTimes
  deriving (Show)

lexer :: String -> [Token]
lexer = alexScanTokens
}
```

```{.haskell .hidden example=seventh-worked-port variant=third file=src/Parser.y}
{
module Parser (parse) where

import Lexer (Token (..))
}

%name parse
%tokentype { Token }
%error { parseError }

%token
  num { TNum $$ }
  '+' { TPlus }
  '*' { TTimes }

%left '+'
%left '*'
%%

Exp : Exp '+' Exp { $1 + $3 }
    | Exp '*' Exp { $1 * $3 }
    | num         { $1 }

{
parseError :: [Token] -> a
parseError tokens = error "parse error"
}
```

```{.haskell .hidden example=seventh-worked-port variant=third file=src/Main.hs}
module Main (main) where

import Data.Version (showVersion)
import Lexer (lexer)
import Parser (parse)
import Paths_calc (version)
import Prelude (IO, String, mapM_, putStrLn, show, (++), (.), (>>))

evaluate :: String -> String
evaluate = \case
  "" -> "nothing to evaluate"
  s -> show (parse (lexer s))

main :: IO ()
main = do
  putStrLn ("calc " ++ showVersion version)
  mapM_ (putStrLn . evaluate) ["1 + 2 * 3", ""]
```

## The generated modules' headers

With `containers` gone, the fork compiles the lexer, the first module, and
finds that its header imports nothing from the Prelude, which the
template's code needs; in the same report it names an unused variable in
one of the lexer's actions, to which the next round returns. The parser's
header has the same fault as the lexer's, which the fork would report
later, so both get an import of the whole Prelude.

```{.cabal example=seventh-worked-port variant=fourth file=calc.cabal ghc-staged=fail:GHC-40910 fork=fail:GHC-76037}
cabal-version: 3.0
name:          calc
version:       0.1
build-type:    Simple

executable calc
  main-is:          Main.hs
  hs-source-dirs:   src
  other-modules:    Lexer, Parser, Paths_calc
  autogen-modules:  Paths_calc
  build-depends:    base, array
  default-language: Haskell2010
  ghc-options:      -Wall
```

```{.haskell .hidden example=seventh-worked-port variant=fourth file=src/Lexer.x}
{
module Lexer (Token (..), lexer) where
}

%wrapper "basic"

$digit = 0-9

tokens :-
  $white+  ;
  $digit+  { \s -> TNum (read s) }
  \+       { \s -> TPlus }
  \*       { \_ -> TTimes }

{
data Token = TNum Int | TPlus | TTimes
  deriving (Show)

lexer :: String -> [Token]
lexer = alexScanTokens
}
```

```{.haskell .hidden example=seventh-worked-port variant=fourth file=src/Parser.y}
{
module Parser (parse) where

import Lexer (Token (..))
}

%name parse
%tokentype { Token }
%error { parseError }

%token
  num { TNum $$ }
  '+' { TPlus }
  '*' { TTimes }

%left '+'
%left '*'
%%

Exp : Exp '+' Exp { $1 + $3 }
    | Exp '*' Exp { $1 * $3 }
    | num         { $1 }

{
parseError :: [Token] -> a
parseError tokens = error "parse error"
}
```

```{.haskell .hidden example=seventh-worked-port variant=fourth file=src/Main.hs}
module Main (main) where

import Data.Version (showVersion)
import Lexer (lexer)
import Parser (parse)
import Paths_calc (version)
import Prelude (IO, String, mapM_, putStrLn, show, (++), (.), (>>))

evaluate :: String -> String
evaluate = \case
  "" -> "nothing to evaluate"
  s -> show (parse (lexer s))

main :: IO ()
main = do
  putStrLn ("calc " ++ showVersion version)
  mapM_ (putStrLn . evaluate) ["1 + 2 * 3", ""]
```

## The code in the lexer and the grammar

With both headers complete, the fork reads the lexer's own code, and
finds an action that binds the token's text and does not use it.

```{.haskell example=seventh-worked-port variant=fifth file=src/Lexer.x ghc-staged=fail:GHC-40910 fork=fail:GHC-40910}
{
module Lexer (Token (..), lexer) where

import Prelude
}

%wrapper "basic"

$digit = 0-9

tokens :-
  $white+  ;
  $digit+  { \s -> TNum (read s) }
  \+       { \s -> TPlus }
  \*       { \_ -> TTimes }

{
data Token = TNum Int | TPlus | TTimes
  deriving (Show)

lexer :: String -> [Token]
lexer = alexScanTokens
}
```

```{.haskell example=seventh-worked-port variant=fifth file=src/Parser.y}
{
module Parser (parse) where

import Lexer (Token (..))
import Prelude
}

%name parse
%tokentype { Token }
%error { parseError }

%token
  num { TNum $$ }
  '+' { TPlus }
  '*' { TTimes }

%left '+'
%left '*'
%%

Exp : Exp '+' Exp { $1 + $3 }
    | Exp '*' Exp { $1 * $3 }
    | num         { $1 }

{
parseError :: [Token] -> a
parseError tokens = error "parse error"
}
```

```{.cabal .hidden example=seventh-worked-port variant=fifth file=calc.cabal}
cabal-version: 3.0
name:          calc
version:       0.1
build-type:    Simple

executable calc
  main-is:          Main.hs
  hs-source-dirs:   src
  other-modules:    Lexer, Parser, Paths_calc
  autogen-modules:  Paths_calc
  build-depends:    base, array
  default-language: Haskell2010
  ghc-options:      -Wall
```

```{.haskell .hidden example=seventh-worked-port variant=fifth file=src/Main.hs}
module Main (main) where

import Data.Version (showVersion)
import Lexer (lexer)
import Parser (parse)
import Paths_calc (version)
import Prelude (IO, String, mapM_, putStrLn, show, (++), (.), (>>))

evaluate :: String -> String
evaluate = \case
  "" -> "nothing to evaluate"
  s -> show (parse (lexer s))

main :: IO ()
main = do
  putStrLn ("calc " ++ showVersion version)
  mapM_ (putStrLn . evaluate) ["1 + 2 * 3", ""]
```

The action takes a wildcard. The lexer compiles, and the fork reaches the
parser, whose error handler binds the remaining tokens and does not use
them: the same fault, in the grammar's code.

```{.haskell example=seventh-worked-port variant=sixth file=src/Lexer.x ghc-staged=ok fork=fail:GHC-40910}
{
module Lexer (Token (..), lexer) where

import Prelude
}

%wrapper "basic"

$digit = 0-9

tokens :-
  $white+  ;
  $digit+  { \s -> TNum (read s) }
  \+       { \_ -> TPlus }
  \*       { \_ -> TTimes }

{
data Token = TNum Int | TPlus | TTimes
  deriving (Show)

lexer :: String -> [Token]
lexer = alexScanTokens
}
```

```{.haskell .hidden example=seventh-worked-port variant=sixth file=src/Parser.y}
{
module Parser (parse) where

import Lexer (Token (..))
import Prelude
}

%name parse
%tokentype { Token }
%error { parseError }

%token
  num { TNum $$ }
  '+' { TPlus }
  '*' { TTimes }

%left '+'
%left '*'
%%

Exp : Exp '+' Exp { $1 + $3 }
    | Exp '*' Exp { $1 * $3 }
    | num         { $1 }

{
parseError :: [Token] -> a
parseError tokens = error "parse error"
}
```

```{.cabal .hidden example=seventh-worked-port variant=sixth file=calc.cabal}
cabal-version: 3.0
name:          calc
version:       0.1
build-type:    Simple

executable calc
  main-is:          Main.hs
  hs-source-dirs:   src
  other-modules:    Lexer, Parser, Paths_calc
  autogen-modules:  Paths_calc
  build-depends:    base, array
  default-language: Haskell2010
  ghc-options:      -Wall
```

```{.haskell .hidden example=seventh-worked-port variant=sixth file=src/Main.hs}
module Main (main) where

import Data.Version (showVersion)
import Lexer (lexer)
import Parser (parse)
import Paths_calc (version)
import Prelude (IO, String, mapM_, putStrLn, show, (++), (.), (>>))

evaluate :: String -> String
evaluate = \case
  "" -> "nothing to evaluate"
  s -> show (parse (lexer s))

main :: IO ()
main = do
  putStrLn ("calc " ++ showVersion version)
  mapM_ (putStrLn . evaluate) ["1 + 2 * 3", ""]
```

The handler takes a wildcard as well. The parser's names are now all used,
and the fork gets as far as its pattern-match checker, which finds the
wildcard alternative that happy writes after the tokens: the grammar's
three tokens cover the token type, so it can never match.

```{.haskell example=seventh-worked-port variant=seventh file=src/Parser.y ghc-staged=ok fork=fail:GHC-53633}
{
module Parser (parse) where

import Lexer (Token (..))
import Prelude
}

%name parse
%tokentype { Token }
%error { parseError }

%token
  num { TNum $$ }
  '+' { TPlus }
  '*' { TTimes }

%left '+'
%left '*'
%%

Exp : Exp '+' Exp { $1 + $3 }
    | Exp '*' Exp { $1 * $3 }
    | num         { $1 }

{
parseError :: [Token] -> a
parseError _ = error "parse error"
}
```

```{.haskell .hidden example=seventh-worked-port variant=seventh file=src/Lexer.x}
{
module Lexer (Token (..), lexer) where

import Prelude
}

%wrapper "basic"

$digit = 0-9

tokens :-
  $white+  ;
  $digit+  { \s -> TNum (read s) }
  \+       { \_ -> TPlus }
  \*       { \_ -> TTimes }

{
data Token = TNum Int | TPlus | TTimes
  deriving (Show)

lexer :: String -> [Token]
lexer = alexScanTokens
}
```

```{.cabal .hidden example=seventh-worked-port variant=seventh file=calc.cabal}
cabal-version: 3.0
name:          calc
version:       0.1
build-type:    Simple

executable calc
  main-is:          Main.hs
  hs-source-dirs:   src
  other-modules:    Lexer, Parser, Paths_calc
  autogen-modules:  Paths_calc
  build-depends:    base, array
  default-language: Haskell2010
  ghc-options:      -Wall
```

```{.haskell .hidden example=seventh-worked-port variant=seventh file=src/Main.hs}
module Main (main) where

import Data.Version (showVersion)
import Lexer (lexer)
import Parser (parse)
import Paths_calc (version)
import Prelude (IO, String, mapM_, putStrLn, show, (++), (.), (>>))

evaluate :: String -> String
evaluate = \case
  "" -> "nothing to evaluate"
  s -> show (parse (lexer s))

main :: IO ()
main = do
  putStrLn ("calc " ++ showVersion version)
  mapM_ (putStrLn . evaluate) ["1 + 2 * 3", ""]
```

## The ported package

`%token.complete` says that the tokens cover the type, and happy leaves the
wildcard out. The fork builds the package, and the program prints what
GHC's build of the original printed.

```{.haskell example=seventh-worked-port variant=after file=src/Parser.y ghc-staged=ok fork=ok run=yes}
{
module Parser (parse) where

import Lexer (Token (..))
import Prelude
}

%name parse
%tokentype { Token }
%error { parseError }

%token.complete
%token
  num { TNum $$ }
  '+' { TPlus }
  '*' { TTimes }

%left '+'
%left '*'
%%

Exp : Exp '+' Exp { $1 + $3 }
    | Exp '*' Exp { $1 * $3 }
    | num         { $1 }

{
parseError :: [Token] -> a
parseError _ = error "parse error"
}
```

```{.haskell .hidden example=seventh-worked-port variant=after file=src/Lexer.x}
{
module Lexer (Token (..), lexer) where

import Prelude
}

%wrapper "basic"

$digit = 0-9

tokens :-
  $white+  ;
  $digit+  { \s -> TNum (read s) }
  \+       { \_ -> TPlus }
  \*       { \_ -> TTimes }

{
data Token = TNum Int | TPlus | TTimes
  deriving (Show)

lexer :: String -> [Token]
lexer = alexScanTokens
}
```

```{.cabal .hidden example=seventh-worked-port variant=after file=calc.cabal}
cabal-version: 3.0
name:          calc
version:       0.1
build-type:    Simple

executable calc
  main-is:          Main.hs
  hs-source-dirs:   src
  other-modules:    Lexer, Parser, Paths_calc
  autogen-modules:  Paths_calc
  build-depends:    base, array
  default-language: Haskell2010
  ghc-options:      -Wall
```

```{.haskell .hidden example=seventh-worked-port variant=after file=src/Main.hs}
module Main (main) where

import Data.Version (showVersion)
import Lexer (lexer)
import Parser (parse)
import Paths_calc (version)
import Prelude (IO, String, mapM_, putStrLn, show, (++), (.), (>>))

evaluate :: String -> String
evaluate = \case
  "" -> "nothing to evaluate"
  s -> show (parse (lexer s))

main :: IO ()
main = do
  putStrLn ("calc " ++ showVersion version)
  mapM_ (putStrLn . evaluate) ["1 + 2 * 3", ""]
```

## Staging with GHC

GHC's `-Werror=unused-packages` stages the unused dependency and
`-Werror=unused-matches` the lexer's unused variable, each with the fork's
code, and `-XLambdaCase` keeps `\case` working for GHC once the
description no longer names the extension. Under the three, GHC rejects
the first three variants for the dependency and the next two for the
variable, and accepts the rest. No GHC option stages the other rounds:
the tools, the old spelling of the flag, the Prelude that the generated
modules need, and the parser's two faults, which the `-w` pragma that
happy writes hides from GHC ([Happy grammars](transformations/happy.md)).
