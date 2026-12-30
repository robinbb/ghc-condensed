---
title: Names and bindings
summary: >-
  Every name that a program binds is used, and none hides another: a
  shadowing binding, an unused pattern variable, an unused top-level or
  local definition, an unused forall binder or type pattern, a record
  wildcard that binds nothing used and a pattern binding that binds no
  variable are errors.
flags:
  - -Wname-shadowing
  - NamedFieldPuns
  - -Wterm-variable-capture
  - -Wunused-matches
  - -Wunused-top-binds
  - -Wunused-local-binds
  - -Wunused-foralls
  - -Wunused-type-patterns
  - -Wunused-record-wildcards
  - -Wredundant-record-wildcards
  - -Wunused-pattern-binds
codes:
  - GHC-63397
  - GHC-54201
  - GHC-40910
  - GHC-54180
  - GHC-83475
  - GHC-15932
  - GHC-61367
  - GHC-58481
  - GHC-46537
---

GHC warns, when asked, about a name that a program binds and never uses,
and about a name that hides another of the same name. In ghc-condensed
each of these is an error with no flag, under `-w` too. A name that
begins with an underscore is never reported as unused, nor as shadowing
another, but unlike GHC the fork does not count what such a name mentions
as used unless the name itself is used. The renamer reports most of these
errors, so a module with one shows no type error yet; an unused top-level
definition is found once the module typechecks ([The porting
loop](../porting.md)).

## Shadowing

A binding shadows another when it gives a name that is already in scope
a new meaning: a local variable, a pattern variable or a type variable
of an explicit `forall` named like an enclosing local binding, a
top-level definition or a name imported unqualified. GHC warns about it
under `-Wname-shadowing` (in `-Wall`); ghc-condensed rejects it,
`GHC-63397`. A recursive helper whose argument repeats the outer
function's is the commonest case.

```{.haskell example=shadowing-local variant=before ghc=ok staging-options="-Werror=name-shadowing -Werror=unused-matches" ghc-staged=fail:GHC-63397 fork=fail:GHC-63397 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (+))

sumAll :: [Int] -> Int
sumAll xs = go 0 xs
  where
    go acc [] = acc
    go acc (x : xs) = go (acc + x) xs

main :: IO ()
main = print (sumAll [1, 2, 3])
```

The rewrite renames the inner binding, never the outer one, and every use
of it within its scope.

```{.haskell example=shadowing-local variant=after staging-options="-Werror=name-shadowing -Werror=unused-matches" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (+))

sumAll :: [Int] -> Int
sumAll xs = go 0 xs
  where
    go acc [] = acc
    go acc (x : rest) = go (acc + x) rest

main :: IO ()
main = print (sumAll [1, 2, 3])
```

A use left with the old name refers to the outer binding. Here the fork
notices, because the new name is now unused (see "Unused pattern
variables" below), but where the new name is used elsewhere too, nothing
reports the stale use, and when the two bindings have the same type the
program silently changes its meaning.

```{.haskell example=shadowing-local variant=wrong staging-options="-Werror=name-shadowing -Werror=unused-matches" ghc-staged=fail:GHC-40910 fork=fail:GHC-40910}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (+))

sumAll :: [Int] -> Int
sumAll xs = go 0 xs
  where
    go acc [] = acc
    go acc (x : rest) = go (acc + x) xs

main :: IO ()
main = print (sumAll [1, 2, 3])
```

A local name that repeats an imported one is shadowing too, when the
import brings that name into scope unqualified.

```{.haskell example=shadowing-import variant=before ghc=ok staging-options="-Werror=name-shadowing" ghc-staged=fail:GHC-63397 fork=fail:GHC-63397 run=yes}
module Main (main) where

import Prelude (IO, Int, String, length, lines, print, (+))

countLines :: String -> Int
countLines text = length (lines text)

countAll :: [String] -> Int
countAll lines = length lines

main :: IO ()
main = print (countLines "a\nb" + countAll ["x"])
```

```{.haskell example=shadowing-import variant=after staging-options="-Werror=name-shadowing" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, String, length, lines, print, (+))

countLines :: String -> Int
countLines text = length (lines text)

countAll :: [String] -> Int
countAll items = length items

main :: IO ()
main = print (countLines "a\nb" + countAll ["x"])
```

Where the import is a whole `import Prelude` that the port adds only until
the compiler has written its list, hide the name instead of renaming the
binding: the list will not name it, unless the module uses the Prelude's
function too ([Reports that the whole import
causes](imports.md#reports-that-the-whole-import-causes)).

When the inner binding repeats the definition that it shadows, as this
local `exitSuccess` repeats the one that `System.Exit` exports, delete it
rather than rename it: the outer name then serves every use with the same
meaning, and the module keeps one definition, not two.

```{.haskell example=shadowing-duplicate variant=before ghc=ok staging-options="-Werror=name-shadowing" ghc-staged=fail:GHC-63397 fork=fail:GHC-63397 run=yes}
module Main (main) where

import Prelude (IO, putStrLn, (>>))
import System.Exit

main :: IO ()
main = putStrLn "done" >> exitSuccess
  where
    exitSuccess = exitWith ExitSuccess
```

```{.haskell example=shadowing-duplicate variant=after staging-options="-Werror=name-shadowing" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn, (>>))
import System.Exit

main :: IO ()
main = putStrLn "done" >> exitSuccess
```

A variable named like a record field is exempt: in `shift x p` below, the
argument `x` does not shadow the field `x`. GHC exempts it only when
NamedFieldPuns or RecordWildCards is on, which GHC2021 and GHC2024
include, so in a Haskell2010 module it warns. ghc-condensed has puns
always on and exempts such a variable always, so the module needs no
change.

```{.haskell example=field-named-binding variant=before ghc=ok staging-options="-Werror=name-shadowing" ghc-staged=fail:GHC-63397 fork=ok run=yes}
{-# LANGUAGE Haskell2010 #-}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (+))

data Point = Point { x :: Int, y :: Int }

shift :: Int -> Point -> Point
shift x p = p { y = y p + x }

main :: IO ()
main = print (y (shift 1 (Point { x = 0, y = 2 })))
```

### Staging with GHC

GHC's `-Werror=name-shadowing` makes its warning about shadowing an error
with the fork's code, `GHC-63397`. The *wrong* variant's unused binding
takes `-Werror=unused-matches` (see the next section). In a Haskell2010
module, add `-XNamedFieldPuns` as well: GHC then exempts a variable named
like a record field, as the fork does, and accepts the last example.

## Type variables named like terms

A type signature binds its own type variables: in
`mapAll :: Functor f => f Int -> f Int`, the signature quantifies `f`
implicitly. When a term variable of the same name is in scope, GHC can
warn, `GHC-54201`, since under RequiredTypeArguments a name in a type can
mean the term. GHC puts this warning, `-Wterm-variable-capture`, in no
group; ghc-condensed puts it in `-Wall`. It stays a warning, so it stops
only a build that makes warnings errors, as `-Wall -Werror` does. Every
variant of this example is compiled with `-Wall -Werror`.

```{.haskell example=term-capture variant=before ghc=ok ghc-options="-Wall -Werror" staging-options="-Wterm-variable-capture" ghc-staged=fail:GHC-54201 fork=fail:GHC-54201 run=yes}
module Main (main) where

import Prelude
  ( Functor, IO, Int, Maybe (Just), fmap, length, negate, print )

f :: Int -> Int
f = negate

mapAll :: Functor f => f Int -> f Int
mapAll = fmap f

main :: IO ()
main = print (mapAll (Just (length "abc")))
```

The rewrite renames the type variable, in that signature alone: a
variable that a signature quantifies implicitly scopes over that
signature only, so no other signature changes.

```{.haskell example=term-capture variant=after ghc-options="-Wall -Werror" staging-options="-Wterm-variable-capture" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude
  ( Functor, IO, Int, Maybe (Just), fmap, length, negate, print )

f :: Int -> Int
f = negate

mapAll :: Functor g => g Int -> g Int
mapAll = fmap f

main :: IO ()
main = print (mapAll (Just (length "abc")))
```

An explicit `forall` also does: `forall f.` binds the name in the type
itself, so nothing is captured, and the fork accepts it without a word.

```{.haskell example=term-capture variant=explicit ghc-options="-Wall -Werror" staging-options="-Wterm-variable-capture" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude
  ( Functor, IO, Int, Maybe (Just), fmap, length, negate, print )

f :: Int -> Int
f = negate

mapAll :: forall f. Functor f => f Int -> f Int
mapAll = fmap f

main :: IO ()
main = print (mapAll (Just (length "abc")))
```

If the term is a Prelude function that only a temporary whole
`import Prelude` brings into scope, rename nothing: the warning goes with
the whole import ([Reports that the whole import
causes](imports.md#reports-that-the-whole-import-causes)).

### Staging with GHC

GHC's `-Wterm-variable-capture` turns the warning on, as the fork's
`-Wall` does, and the examples' `-Werror` makes it an error with the
fork's code, `GHC-54201`.

## Unused pattern variables

A variable that a pattern binds (in a function's equation, a lambda, a
`case` alternative, a bind statement) and that the right-hand side does
not use is reported by GHC under `-Wunused-matches` (in `-W`), and is an
error in ghc-condensed, `GHC-40910`. The rewrite is a wildcard, `_`, or a
name with a leading underscore where the name says something worth
keeping.

```{.haskell example=unused-argument variant=before ghc=ok staging-options="-Werror=unused-matches" ghc-staged=fail:GHC-40910 fork=fail:GHC-40910 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (*))

area :: Int -> Int -> Int
area width height = let a = width * 2
                        b = 3
                    in a * b

main :: IO ()
main = print (area 4 5)
```

A wildcard is shorter than the name that it replaces, and here the line
also opens a `let` block, whose first binding moves left with it. The
block's other lines must move by as much, or the layout breaks.

```{.haskell example=unused-argument variant=after staging-options="-Werror=unused-matches" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (*))

area :: Int -> Int -> Int
area width _ = let a = width * 2
                   b = 3
               in a * b

main :: IO ()
main = print (area 4 5)
```

Left as they were, the lines no longer line up, and ghc-condensed rejects
the module with a parse error. The same trap waits wherever a rewrite
changes the length of a line that opens a `do`, `let`, `where` or `of`
block whose first item follows the keyword on that line.

```{.haskell example=unused-argument variant=wrong staging-options="-Werror=unused-matches" ghc-staged=fail:GHC-58481 fork=fail:GHC-58481}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (*))

area :: Int -> Int -> Int
area width _ = let a = width * 2
                        b = 3
                    in a * b

main :: IO ()
main = print (area 4 5)
```

An as-pattern whose name is unused loses the name and keeps its pattern,
`x@p` becoming `p`. In the example below the first equation also ignores
its first argument.

```{.haskell example=unused-as-pattern variant=before ghc=ok staging-options="-Werror=unused-matches" ghc-staged=fail:GHC-40910 fork=fail:GHC-40910 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print)

firstOr :: Int -> [Int] -> Int
firstOr d all@(x : _) = x
firstOr d [] = d

main :: IO ()
main = print (firstOr 0 [5])
```

```{.haskell example=unused-as-pattern variant=after staging-options="-Werror=unused-matches" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print)

firstOr :: Int -> [Int] -> Int
firstOr _ (x : _) = x
firstOr d [] = d

main :: IO ()
main = print (firstOr 0 [5])
```

An alternative that begins with `otherwise ->` is the same fault in
disguise. `otherwise` is an ordinary name, equal to `True`, which a guard
tests; in a pattern, a name is never tested but bound. The alternative does
match everything, as its author wanted, but it binds a new variable that
nothing uses. If the module also has the real `otherwise` in scope, as
`size` needs it here, the new variable shadows it as well, `GHC-63397`.

```{.haskell example=otherwise-alternative variant=before ghc=ok staging-options="-Werror=unused-matches -Werror=name-shadowing" ghc-staged=fail:GHC-40910,GHC-63397 fork=fail:GHC-40910,GHC-63397 run=yes}
module Main (main) where

import Prelude
  (Char, IO, Int, fromInteger, otherwise, print, (+), (>))

weight :: Char -> Int
weight c = case c of
  'a' -> 1
  otherwise -> 0

size :: Int -> Int
size n
  | n > 9 = 2
  | otherwise = 1

main :: IO ()
main = print (weight 'q' + size 3)
```

One rewrite, `_ ->`, removes both errors. Neither a new name for the
variable nor hiding the Prelude's `otherwise` is a repair: the variable
stays unused, and without the Prelude's name the guards of the module no
longer compile.

```{.haskell example=otherwise-alternative variant=after staging-options="-Werror=unused-matches -Werror=name-shadowing" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude
  (Char, IO, Int, fromInteger, otherwise, print, (+), (>))

weight :: Char -> Int
weight c = case c of
  'a' -> 1
  _ -> 0

size :: Int -> Int
size n
  | n > 9 = 2
  | otherwise = 1

main :: IO ()
main = print (weight 'q' + size 3)
```

```{.haskell .hidden example=otherwise-alternative variant=hiding staging-options="-Werror=unused-matches -Werror=name-shadowing" ghc-staged=fail:GHC-40910 fork=fail:GHC-40910}
module Main (main) where

import Prelude hiding (otherwise)

weight :: Char -> Int
weight c = case c of
  'a' -> 1
  otherwise -> 0

main :: IO ()
main = print (weight 'q')
```

```{.haskell .hidden example=otherwise-alternative variant=hiding-guard staging-options="-Werror=unused-matches -Werror=name-shadowing" ghc-staged=fail:GHC-88464 fork=fail:GHC-88464}
module Main (main) where

import Prelude hiding (otherwise)

weight :: Char -> Int
weight c = case c of
  'a' -> 1
  _ -> 0

size :: Int -> Int
size n
  | n > 9 = 2
  | otherwise = 1

main :: IO ()
main = print (weight 'q' + size 3)
```

A vertical bar before the name makes the difference: `| otherwise ->`, in a
multi-way `if` or in an alternative with guards, is a guard and stays.

```{.haskell .hidden example=otherwise-guard variant=after staging-options="-Werror=unused-matches -Werror=name-shadowing" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE MultiWayIf #-}
module Main (main) where

import Prelude
  (Char, IO, Int, fromInteger, otherwise, print, (+), (>))

weight :: Char -> Int
weight c = case c of
  'a' -> 1
  _ | c > 'm' -> 5
    | otherwise -> 0

size :: Int -> Int
size n = if | n > 9 -> 2
            | otherwise -> 1

main :: IO ()
main = print (weight 'b' + size 3)
```

### Staging with GHC

GHC's `-Werror=unused-matches` makes its warning about an unused pattern
variable an error with the fork's code, `GHC-40910`. The layout trap of the
*wrong* variant is a parse error under any options.

## Unused top-level definitions

A top-level definition that the module neither exports nor uses is
reported by GHC under `-Wunused-top-binds` (in `-W`), and is an error in
ghc-condensed, `GHC-40910`: a function or a variable, a type or a class, a
data constructor, a record field, a class method. Use is counted from the
exports, so a definition that only another unused definition uses is
unused too, and the fork reports both. A module without an export list
exports everything, and never reports this error; a module without a
header is `Main` exporting `main`.

```{.haskell example=unused-top-level variant=before ghc=ok staging-options="-Werror=unused-top-binds" ghc-staged=fail:GHC-40910 fork=fail:GHC-40910 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (*), (+))

double :: Int -> Int
double n = n * 2

triple :: Int -> Int
triple n = n * 3

six :: Int -> Int
six n = triple (double n)

main :: IO ()
main = print (double 4 + 1)
```

The rewrite deletes the dead definitions, `triple` and `six`. Delete by
default, in a library as in `Main`: nothing in the module uses such a
definition and no other module can, so the program and the module's
interface stay as they were.

```{.haskell example=unused-top-level variant=after staging-options="-Werror=unused-top-binds" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (*), (+))

double :: Int -> Int
double n = n * 2

main :: IO ()
main = print (double 4 + 1)
```

### Delete or export

An export would silence the error too, but it adds a name to the module's
interface. Every module that imports this one whole then has the name in
scope, where it can clash with a name of its own, and the library has a
function more to support. A port that must keep the package's interface
cannot do it at all.

A definition missing from an export list that offers others of its kind is
no reason to export it, since the author may have left it out on purpose.
Look for the signs: an export item that is commented out, a name such as
`oldRowWidth`, a comment that calls the definition superseded, unfinished
or internal. Here the export list holds two of them.

```{.haskell example=unused-top-level-excluded variant=before ghc=ok staging-options="-Werror=unused-top-binds" ghc-staged=fail:GHC-40910 fork=fail:GHC-40910}
module Rows (rowWidth {- , oldRowWidth -}) where

import Prelude (Int, String, fromInteger, length, (*), (+))

rowWidth :: Int -> String -> Int
rowWidth margin row = 2 * margin + length row

oldRowWidth :: String -> Int
oldRowWidth row = length row
```

The rewrite deletes the definition, and the commented-out item with it.

```{.haskell example=unused-top-level-excluded variant=after staging-options="-Werror=unused-top-binds" ghc-staged=ok fork=ok}
module Rows (rowWidth) where

import Prelude (Int, String, fromInteger, length, (*), (+))

rowWidth :: Int -> String -> Int
rowWidth margin row = 2 * margin + length row
```

Export a definition only when it was clearly meant to be public and the
export list forgot it: the package's own documentation offers it, say. The
export is then a repair of the library, a change of its interface to be
recorded as one. Here the module's description promises both functions.

```{.haskell example=unused-top-level-export variant=before ghc=ok staging-options="-Werror=unused-top-binds" ghc-staged=fail:GHC-40910 fork=fail:GHC-40910}
-- | Rectangles: 'area' and 'perimeter' take a width and a height.
module Geometry (area) where

import Prelude (Int, fromInteger, (*), (+))

area :: Int -> Int -> Int
area width height = width * height

perimeter :: Int -> Int -> Int
perimeter width height = 2 * (width + height)
```

```{.haskell example=unused-top-level-export variant=after staging-options="-Werror=unused-top-binds" ghc-staged=ok fork=ok}
-- | Rectangles: 'area' and 'perimeter' take a width and a height.
module Geometry (area, perimeter) where

import Prelude (Int, fromInteger, (*), (+))

area :: Int -> Int -> Int
area width height = width * height

perimeter :: Int -> Int -> Int
perimeter width height = 2 * (width + height)
```

When the signs do not settle it, delete the definition and say so in the
commit: a later export can bring it back, while a name once published is
hard to withdraw.

### Look for dead definitions first

The fork reports an unused top-level definition only once the module
typechecks, so the faults inside a dead definition come first. Here the
fork's message names only the variable `margin`. Fixing that is wasted work,
since the next round reports the whole of `oldRowWidth`.

```{.haskell example=fault-in-dead-definition variant=before ghc=ok staging-options="-Werror=unused-top-binds" ghc-staged=fail:GHC-40910 fork=fail:GHC-40910}
module Rows (rowWidth) where

import Prelude (Int, String, fromInteger, length, (*), (+))

rowWidth :: Int -> String -> Int
rowWidth margin row = 2 * margin + length row

oldRowWidth :: Int -> String -> Int
oldRowWidth margin row = length row
```

GHC with `-Werror=unused-top-binds` alone names the dead definition itself,
as its message shows. Before the other staging options, build the package
once with the plain warning, `-Wunused-top-binds`, which stops no module and
so lists every module's dead definitions, and delete them. Without a stock
GHC, when an error falls inside a definition that the module does not
export, check that something uses the definition before fixing the error.

```{.haskell example=fault-in-dead-definition variant=after staging-options="-Werror=unused-top-binds" ghc-staged=ok fork=ok}
module Rows (rowWidth) where

import Prelude (Int, String, fromInteger, length, (*), (+))

rowWidth :: Int -> String -> Int
rowWidth margin row = 2 * margin + length row
```

### Underscore names and constructors

A name that begins with an underscore is never reported, but it keeps
nothing alive: a use counts only from a definition that is itself used.
GHC counted whatever an underscore definition mentions as used, so it
accepts this module even under `-Werror=unused-top-binds`. The fork
reports `triple`, which only the unused `_six` mentions, and its message
names `_six`.

```{.haskell example=underscore-top-level variant=before ghc=ok staging-options="-Werror=unused-top-binds" ghc-staged=ok fork=fail:GHC-40910 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (*), (+))

double :: Int -> Int
double n = n * 2

triple :: Int -> Int
triple n = n * 3

_six :: Int -> Int
_six n = triple (double n)

main :: IO ()
main = print (double 4 + 1)
```

The rewrite deletes `_six` and `triple`, as in the section's first `after`
variant.

A data constructor counts as used when an expression or a pattern
mentions it. One that nothing mentions is unused, even when a wildcard
would match it.

```{.haskell example=unused-constructor variant=before ghc=ok staging-options="-Werror=unused-top-binds" ghc-staged=fail:GHC-40910 fork=fail:GHC-40910 run=yes}
module Main (main) where

import Prelude (IO, String, putStrLn, (>>))

data Command = Start | Stop | Pause

run :: Command -> String
run Start = "starting"
run _ = "stopping"

main :: IO ()
main = putStrLn (run Start) >> putStrLn (run Stop)
```

```{.haskell example=unused-constructor variant=after staging-options="-Werror=unused-top-binds" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, String, putStrLn, (>>))

data Command = Start | Stop

run :: Command -> String
run Start = "starting"
run _ = "stopping"

main :: IO ()
main = putStrLn (run Start) >> putStrLn (run Stop)
```

A deriving clause keeps alive exactly the constructors that its generated
code names. A derived `Show` names every constructor, to print it, so
with `deriving (Show)` the unused `Pause` is not reported, and deleting
it would change what the instance can print.

```{.haskell example=derived-show-keeps-constructor staging-options="-Werror=unused-top-binds" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Show, String, putStrLn, (>>))

data Command = Start | Stop | Pause
  deriving (Show)

run :: Command -> String
run Start = "starting"
run _ = "stopping"

main :: IO ()
main = putStrLn (run Start) >> putStrLn (run Stop)
```

A derived `Eq` compares constructors without fields by their position in
the declaration, and names none of them, so it keeps nothing alive.

```{.haskell example=derived-eq-keeps-nothing staging-options="-Werror=unused-top-binds" ghc-staged=fail:GHC-40910 fork=fail:GHC-40910 run=yes}
module Main (main) where

import Prelude (Eq, IO, String, putStrLn, (>>))

data Command = Start | Stop | Pause
  deriving (Eq)

run :: Command -> String
run Start = "starting"
run _ = "stopping"

main :: IO ()
main = putStrLn (run Start) >> putStrLn (run Stop)
```

### Staging with GHC

GHC's `-Werror=unused-top-binds` makes its warning about an unused top-level
definition an error with the fork's code, `GHC-40910`. GHC counts uses as
the fork does, a derived `Show` instance keeping its constructors alive
included, except that an underscore definition keeps alive what it
mentions: no GHC option reports `triple` in the underscore example.

## Unused local bindings

A `let` or `where` binding that nothing uses is reported by GHC under
`-Wunused-local-binds` (in `-W`), and is an error in ghc-condensed,
`GHC-40910`. As with top-level definitions, a binding that only an unused
binding uses is unused too: here `factor` serves only `scaled`.

```{.haskell example=unused-local variant=before ghc=ok staging-options="-Werror=unused-local-binds" ghc-staged=fail:GHC-40910 fork=fail:GHC-40910 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (*))

scale :: Int -> Int
scale x = result
  where
    result = x * 2
    scaled = x * factor
    factor = 3

main :: IO ()
main = print (scale 4)
```

```{.haskell example=unused-local variant=after staging-options="-Werror=unused-local-binds" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (*))

scale :: Int -> Int
scale x = result
  where
    result = x * 2

main :: IO ()
main = print (scale 4)
```

Renaming the dead binding `_scaled` stops the report of that name alone.
An underscore name keeps nothing alive, so `factor`, which only `_scaled`
uses, is still reported, where GHC counted it as used.

```{.haskell example=underscore-local variant=before ghc=ok staging-options="-Werror=unused-local-binds" ghc-staged=ok fork=fail:GHC-40910 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (*))

scale :: Int -> Int
scale x = result
  where
    result = x * 2
    _scaled = x * factor
    factor = 3

main :: IO ()
main = print (scale 4)
```

The rewrite deletes both bindings, as in the `after` variant above.

A strict binding with an underscore name, `!_checked = e`, is evaluated
before the body, for its effect: here, to fail on a zero divisor before a
result is printed. It keeps nothing alive either, so `divisor` is
reported.

```{.haskell example=strict-underscore variant=before ghc=ok staging-options="-Werror=unused-local-binds" ghc-staged=ok fork=fail:GHC-40910 run=yes}
module Main (main) where

import Prelude (IO, Int, div, fromInteger, print, (*), (>>))

ratio :: Int -> Int -> Int
ratio x y = x * 2
  where
    !_checked = divisor
    divisor = x `div` y

main :: IO ()
main = print (ratio 6 3) >> print (ratio 6 0)
```

The rewrite evaluates the binding in the body, with `seq`, and keeps the
effect: both variants print the first result and then fail on the second.

```{.haskell example=strict-underscore variant=after staging-options="-Werror=unused-local-binds" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, div, fromInteger, print, seq, (*), (>>))

ratio :: Int -> Int -> Int
ratio x y = divisor `seq` x * 2
  where
    divisor = x `div` y

main :: IO ()
main = print (ratio 6 3) >> print (ratio 6 0)
```

Deleting both bindings instead also satisfies the fork, but loses the
effect: the second call prints a result where it failed.

```{.haskell example=strict-underscore-deleted variant=changed staging-options="-Werror=unused-local-binds" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (*), (>>))

ratio :: Int -> Int -> Int
ratio x _ = x * 2

main :: IO ()
main = print (ratio 6 3) >> print (ratio 6 0)
```

### Staging with GHC

GHC's `-Werror=unused-local-binds` makes its warning about an unused local
binding an error with the fork's code, `GHC-40910`. It does not report a
binding that only an underscore binding uses, since GHC counts what an
underscore binding mentions as used: neither underscore example is
staged.

## Unused `forall` binders

A type variable that an explicit `forall` binds and that the rest of the
type never mentions is reported by GHC under `-Wunused-foralls` (in
`-W`), and is an error in ghc-condensed, `GHC-54180`. The rewrite deletes
the binder.

```{.haskell example=unused-forall variant=before ghc=ok staging-options="-Werror=unused-foralls" ghc-staged=fail:GHC-54180 fork=fail:GHC-54180 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print)

same :: forall a b. a -> a
same x = x

main :: IO ()
main = print (same (3 :: Int))
```

```{.haskell example=unused-forall variant=after staging-options="-Werror=unused-foralls" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print)

same :: forall a. a -> a
same x = x

main :: IO ()
main = print (same (3 :: Int))
```

A type variable cannot take an underscore in a `forall`, so a binder that
the program needs for other reasons, such as a visible type application
at its call sites, is used in the type instead, or declared elsewhere.

### Staging with GHC

GHC's `-Werror=unused-foralls` makes its warning about an unused binder an
error with the fork's code, `GHC-54180`.

## Unused type patterns

A type variable that the left-hand side of a type family equation, or of
a type or data instance, binds and the right-hand side does not use is
reported by GHC under `-Wunused-type-patterns` (outside `-Wall`), and is
an error in ghc-condensed, `GHC-40910`. A variable that occurs twice in
the patterns counts as used, and so does the class variable of an
associated instance. The rewrite is a wildcard, `_`.

A module that declares a type family needs the TypeFamilies extension
under GHC. The fork has that extension always on and has deleted its
name, so the pragma is the first thing that it rejects, `GHC-46537`, and
it stops there.

```{.haskell example=unused-type-pattern variant=before ghc=ok staging-options="-XTypeFamilies -Werror=unused-type-patterns" ghc-staged=fail:GHC-40910 fork=fail:GHC-46537 run=yes}
{-# LANGUAGE TypeFamilies #-}

module Main (main) where

import Prelude (IO, Int, Maybe, String, fromInteger, print, putStrLn, (>>))

type family Elem c where
  Elem [e] = e
  Elem (Maybe e) = Int

firstOf :: [String] -> Elem [String]
firstOf (x : _) = x
firstOf [] = "none"

main :: IO ()
main = putStrLn (firstOf ["a"]) >> print (3 :: Elem (Maybe ()))
```

With the pragma deleted
([TypeFamilies](../flags/extensions/TypeFamilies.md)), the fork reaches the
equations, and reports the unused `e` of the second one.

```{.haskell example=unused-type-pattern variant=halfway staging-options="-XTypeFamilies -Werror=unused-type-patterns" ghc-staged=fail:GHC-40910 fork=fail:GHC-40910 run=yes}
module Main (main) where

import Prelude (IO, Int, Maybe, String, fromInteger, print, putStrLn, (>>))

type family Elem c where
  Elem [e] = e
  Elem (Maybe e) = Int

firstOf :: [String] -> Elem [String]
firstOf (x : _) = x
firstOf [] = "none"

main :: IO ()
main = putStrLn (firstOf ["a"]) >> print (3 :: Elem (Maybe ()))
```

```{.haskell example=unused-type-pattern variant=after staging-options="-XTypeFamilies -Werror=unused-type-patterns" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, Maybe, String, fromInteger, print, putStrLn, (>>))

type family Elem c where
  Elem [e] = e
  Elem (Maybe _) = Int

firstOf :: [String] -> Elem [String]
firstOf (x : _) = x
firstOf [] = "none"

main :: IO ()
main = putStrLn (firstOf ["a"]) >> print (3 :: Elem (Maybe ()))
```

### Staging with GHC

GHC's `-Werror=unused-type-patterns` makes its warning about an unused type
pattern an error with the fork's code, `GHC-40910`, and `-XTypeFamilies`
turns the extension on in every module, as the fork does. GHC accepts the
pragma, so it reports the unused `e` of the *before* variant at once, and
the pragma can then be deleted in any order: GHC no longer needs it, and the
fork rejects it.

## Record wildcards

Under RecordWildCards, a pattern `C {..}` binds a variable for each field
of `C` that the pattern does not name. GHC warns, under
`-Wunused-record-wildcards` (in `-Wall`), when the right-hand side uses
none of them, and under `-Wredundant-record-wildcards` (in `-Wall`) when
the `..` binds none at all; ghc-condensed rejects both, with `GHC-83475`
and `GHC-15932`. The rewrite omits the `..`, which leaves `C {}` when
nothing else is in the braces. Here `isConfig` uses none of the fields.

```{.haskell example=unused-record-wildcard variant=before ghc=ok staging-options="-Werror=unused-record-wildcards" ghc-staged=fail:GHC-83475 fork=fail:GHC-83475 run=yes}
{-# LANGUAGE RecordWildCards #-}

module Main (main) where

import Prelude (IO, Int, String, fromInteger, print, putStrLn, (>>))

data Config = Config {name :: String, level :: Int}

describe :: Config -> String
describe Config {..} = name

isConfig :: Config -> Int
isConfig Config {..} = 1

main :: IO ()
main = putStrLn (describe c) >> print (isConfig c)
  where
    c = Config "a" 2
```

```{.haskell example=unused-record-wildcard variant=after staging-options="-Werror=unused-record-wildcards" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE RecordWildCards #-}

module Main (main) where

import Prelude (IO, Int, String, fromInteger, print, putStrLn, (>>))

data Config = Config {name :: String, level :: Int}

describe :: Config -> String
describe Config {..} = name

isConfig :: Config -> Int
isConfig Config {} = 1

main :: IO ()
main = putStrLn (describe c) >> print (isConfig c)
  where
    c = Config "a" 2
```

A `..` counts as a use of each field that it binds. A field that only the
deleted wildcard used therefore becomes an unused top-level definition
(see above): here `describe` still uses both fields through its own
wildcard, but without it the fork would report `name` and `level`.

A `..` after a pattern that already names every field binds nothing at
all, which is `GHC-15932`; it goes in the same way.

```{.haskell example=redundant-record-wildcard variant=before ghc=ok staging-options="-Werror=redundant-record-wildcards" ghc-staged=fail:GHC-15932 fork=fail:GHC-15932 run=yes}
{-# LANGUAGE RecordWildCards #-}

module Main (main) where

import Prelude (IO, Int, fromInteger, print, (+))

data Point = Point {px :: Int, py :: Int}

total :: Point -> Int
total Point {px = x, py = y, ..} = x + y

main :: IO ()
main = print (total (Point 1 2))
```

```{.haskell example=redundant-record-wildcard variant=after staging-options="-Werror=redundant-record-wildcards" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE RecordWildCards #-}

module Main (main) where

import Prelude (IO, Int, fromInteger, print, (+))

data Point = Point {px :: Int, py :: Int}

total :: Point -> Int
total Point {px = x, py = y} = x + y

main :: IO ()
main = print (total (Point 1 2))
```

### Staging with GHC

GHC's `-Werror=unused-record-wildcards` and
`-Werror=redundant-record-wildcards` make these warnings errors with the
fork's codes, `GHC-83475` and `GHC-15932`.

## Pattern bindings that bind no variable

A pattern binding such as `() = e` or `Just _ = e` binds no variable, so
nothing ever demands it, and as a lazy binding it does nothing at all.
GHC warns about it under `-Wunused-pattern-binds` (in `-W`), and
ghc-condensed rejects it, `GHC-61367`.

```{.haskell example=no-variable-binding variant=before ghc=ok staging-options="-Werror=unused-pattern-binds" ghc-staged=fail:GHC-61367 fork=fail:GHC-61367 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (>>))

check :: Int -> ()
check _ = ()

main :: IO ()
main = do
  let () = check 3
  print (4 :: Int)
```

The binding never ran, so deleting it keeps the program's behaviour.

```{.haskell example=no-variable-binding variant=after staging-options="-Werror=unused-pattern-binds" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print)

main :: IO ()
main = print (4 :: Int)
```

Where the binding was meant as an assertion that should run, a bang
makes it strict, which the fork accepts: `let !() = check 3`. That
changes the program, since `check 3` is now evaluated.

### Staging with GHC

GHC's `-Werror=unused-pattern-binds` makes its warning about such a binding
an error with the fork's code, `GHC-61367`.

## Putting it together

[A second worked port](../second-worked-port.md) takes one program through
the errors of this chapter together with those of the earlier ones, in
the rounds in which the fork reports them.
