---
title: Records
summary: >-
  A record is built with all its fields and updated through fields that
  identify its type: a missing field, an update that only a type
  annotation disambiguates, and a selector or an update that may fail are
  errors.
flags:
  - -Wmissing-fields
  - -Wambiguous-fields
  - -Wincomplete-record-selectors
  - -Wincomplete-record-updates
  - DuplicateRecordFields
  - DisambiguateRecordFields
codes:
  - GHC-20125
  - GHC-02256
  - GHC-46537
  - GHC-17335
  - GHC-86894
  - GHC-62161
  - GHC-40910
---

ghc-condensed lets the types of one module share field names, as GHC does
under DuplicateRecordFields, and in return asks that a construction give
every field and that an update say which type it updates.

## Missing fields

A construction that leaves out a lazy field is reported by GHC under
`-Wmissing-fields`, which is on by default, and the field then fails if the
program ever uses it. In ghc-condensed the construction is an error,
`GHC-20125`; so is `C {}` for a constructor with fields, and `C {..}` where
one of the fields is not in scope. A missing strict field is an error in
both.

```{.haskell example=missing-field variant=before ghc=ok staging-options="-Werror=missing-fields" ghc-staged=fail:GHC-20125 fork=fail:GHC-20125 run=yes}
module Main (main) where

import Prelude (IO, Int, String, putStrLn)

data Config = Config { name :: String, port :: Int }

defaults :: Config
defaults = Config { name = "server" }

main :: IO ()
main = putStrLn (name defaults)
```

Give the field its real value if it has one. If the program relies on the
field never being used, give it what GHC put there, a call of `error`; the
program then behaves as before.

```{.haskell example=missing-field variant=after staging-options="-Werror=missing-fields" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, String, error, putStrLn)

data Config = Config { name :: String, port :: Int }

defaults :: Config
defaults = Config { name = "server", port = error "Config: no port" }

main :: IO ()
main = putStrLn (name defaults)
```

### Staging with GHC

GHC's `-Werror=missing-fields` makes its warning an error with the fork's
code, `GHC-20125`.

## Updates that only a type disambiguates

Under DuplicateRecordFields two types of one module can share a field name.
An update of the shared field alone, `p { name = n }`, does not say which
type it means. GHC looks at the type that the update is checked against, or
at a signature on the record, and warns by default (`-Wambiguous-fields`).
In ghc-condensed the update is an error, `GHC-02256`. The extension itself
is always on, so its pragma goes first (`GHC-46537`).

```{.haskell example=ambiguous-update variant=before ghc=ok staging-options="-XDuplicateRecordFields -Werror=ambiguous-fields" ghc-staged=fail:GHC-02256 fork=fail:GHC-46537 run=yes}
{-# LANGUAGE DuplicateRecordFields #-}
module Main (main) where

import Prelude (IO, Int, Show, String, fromInteger, print, (>>))

data Person = Person { name :: String, age :: Int }
  deriving (Show)

data Pet = Pet { name :: String, owner :: Person }
  deriving (Show)

rename :: String -> Pet -> Pet
rename n p = p { name = n }

main :: IO ()
main = do
  print (rename "Rex" (Pet "Fido" (Person "Ann" 30)))
  print (age (Person "Bo" 4))
```

```{.haskell example=ambiguous-update variant=halfway staging-options="-XDuplicateRecordFields -Werror=ambiguous-fields" ghc-staged=fail:GHC-02256 fork=fail:GHC-02256}
module Main (main) where

import Prelude (IO, Int, Show, String, fromInteger, print, (>>))

data Person = Person { name :: String, age :: Int }
  deriving (Show)

data Pet = Pet { name :: String, owner :: Person }
  deriving (Show)

rename :: String -> Pet -> Pet
rename n p = p { name = n }

main :: IO ()
main = do
  print (rename "Rex" (Pet "Fido" (Person "Ann" 30)))
  print (age (Person "Bo" 4))
```

The rewrite names the constructor. Its pattern takes the fields that the
update keeps, and the construction gives all of them.

```{.haskell example=ambiguous-update variant=after staging-options="-XDuplicateRecordFields -Werror=ambiguous-fields" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, Show, String, fromInteger, print, (>>))

data Person = Person { name :: String, age :: Int }
  deriving (Show)

data Pet = Pet { name :: String, owner :: Person }
  deriving (Show)

rename :: String -> Pet -> Pet
rename n (Pet _ o) = Pet { name = n, owner = o }

main :: IO ()
main = do
  print (rename "Rex" (Pet "Fido" (Person "Ann" 30)))
  print (age (Person "Bo" 4))
```

An update that also sets a field which only one of the types has is not
ambiguous, so `p { name = n, owner = owner p }` works too. For a type with
many constructors or fields it is the shorter rewrite. When the types that
share the field come from different modules, a qualified field name,
`p { Pet.name = n }`, says which is meant.

### Staging with GHC

GHC's `-XDuplicateRecordFields` turns the extension on in every module, and
`-Werror=ambiguous-fields` makes the warning an error with the fork's code,
`GHC-02256`. The `DuplicateRecordFields` pragmas can then be deleted at any
point: GHC accepts them, and only the fork rejects them.

## Selectors that may fail

The selector of a field that not every constructor has, such as `radius`
here, fails at run time on the other constructors. GHC warns about its use
under `-Wincomplete-record-selectors` (in `-Wall`); ghc-condensed makes it
an error, `GHC-17335`. A use where the checker can see that the value has
the field is accepted: `side s` in `corner` comes after a clause that takes
the circles. A selector passed as a function, as in `map radius`, is always
reported.

```{.haskell example=partial-selector variant=before ghc=ok staging-options="-Werror=incomplete-record-selectors" ghc-staged=fail:GHC-17335 fork=fail:GHC-17335 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, map, print, sum, (+))

data Shape = Circle { radius :: Int } | Square { side :: Int }

radii :: [Shape] -> [Int]
radii shapes = map radius shapes

corner :: Shape -> Int
corner (Circle _) = 0
corner s = side s

main :: IO ()
main = print (sum (radii [Circle 2, Circle 3]) + corner (Square 4))
```

The rewrite writes the selector out as a function that covers every
constructor, with a call of `error` where the selector failed. That call
raises `ErrorCall`, where the selector raised `RecSelError`; where a
handler catches the old exception, throw it instead, as [Patterns: Keeping
the exception](patterns.md#keeping-the-exception) shows for a failed match.

```{.haskell example=partial-selector variant=after staging-options="-Werror=incomplete-record-selectors" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, error, fromInteger, map, print, sum, (+))

data Shape = Circle { radius :: Int } | Square { side :: Int }

radiusOf :: Shape -> Int
radiusOf (Circle { radius = r }) = r
radiusOf _ = error "radius: not a circle"

radii :: [Shape] -> [Int]
radii shapes = map radiusOf shapes

corner :: Shape -> Int
corner (Circle _) = 0
corner s = side s

main :: IO ()
main = print (sum (radii [Circle 2, Circle 3]) + corner (Square 4))
```

The pattern names the field, `Circle { radius = r }`, for a reason. With a
positional pattern nothing uses the name `radius` any more, and unless the
module exports the field, that is an error of its own, `GHC-40910`.

```{.haskell example=partial-selector variant=positional staging-options="-Werror=incomplete-record-selectors" ghc-staged=ok fork=fail:GHC-40910}
module Main (main) where

import Prelude (IO, Int, error, fromInteger, map, print, sum, (+))

data Shape = Circle { radius :: Int } | Square { side :: Int }

radiusOf :: Shape -> Int
radiusOf (Circle r) = r
radiusOf _ = error "radius: not a circle"

radii :: [Shape] -> [Int]
radii shapes = map radiusOf shapes

corner :: Shape -> Int
corner (Circle _) = 0
corner s = side s

main :: IO ()
main = print (sum (radii [Circle 2, Circle 3]) + corner (Square 4))
```

Where the value has just been tested, a match in place of the test and the
selector is shorter than a helper.

### A type exported without its constructors

The rewrite above needs the constructors, which a module that exports its
type abstractly, as `Position` here, does not give its clients. Its fields
are exported as functions, and a client can only apply them.

```{.haskell example=abstract-selector variant=before ghc=ok staging-options="-Werror=incomplete-record-selectors" ghc-staged=fail:GHC-17335 fork=fail:GHC-17335 run=yes}
module Position
  (Position, mkPosition, noPosition, posColumn, posRow) where

import Prelude (Int)

data Position
  = Position { posRow :: Int, posColumn :: Int }
  | NoPosition

mkPosition :: Int -> Int -> Position
mkPosition row column = Position row column

noPosition :: Position
noPosition = NoPosition
```

```{.haskell example=abstract-selector variant=before}
module Main (main) where

import Position (mkPosition, posColumn, posRow)
import Prelude (IO, fromInteger, print)

main :: IO ()
main = do
  let p = mkPosition 3 14
  print (posRow p, posColumn p)
```

The fix goes into the module that defines the type: a function for each
field that covers every constructor, exported beside the fields. The
module's interface grows by those functions, and its clients call them in
place of the selectors. When that module belongs to another package, the
change is an edit to that package.

```{.haskell example=abstract-selector variant=after staging-options="-Werror=incomplete-record-selectors" ghc-staged=ok fork=ok run=yes}
module Position
  ( Position, mkPosition, noPosition, posColumn, posRow, positionColumn
  , positionRow
  ) where

import Prelude (Int, error)

data Position
  = Position { posRow :: Int, posColumn :: Int }
  | NoPosition

mkPosition :: Int -> Int -> Position
mkPosition row column = Position row column

noPosition :: Position
noPosition = NoPosition

positionRow :: Position -> Int
positionRow (Position { posRow = r }) = r
positionRow NoPosition = error "posRow: no position"

positionColumn :: Position -> Int
positionColumn (Position { posColumn = c }) = c
positionColumn NoPosition = error "posColumn: no position"
```

```{.haskell example=abstract-selector variant=after}
module Main (main) where

import Position (mkPosition, positionColumn, positionRow)
import Prelude (IO, fromInteger, print)

main :: IO ()
main = do
  let p = mkPosition 3 14
  print (positionRow p, positionColumn p)
```

### A `HasField` constraint

A field reached through a `HasField` constraint, as `getField` does it, is
reported where the constraint is solved, with the typechecker's code,
`GHC-86894`.

```{.haskell example=partial-hasfield variant=before ghc=ok staging-options="-Werror=incomplete-record-selectors" ghc-staged=fail:GHC-86894 fork=fail:GHC-86894 run=yes}
module Main (main) where

import GHC.Records (HasField (getField))
import Prelude (IO, Int, fromInteger, print)

data Shape = Circle { radius :: Int } | Square

measure :: HasField "radius" r Int => r -> Int
measure r = getField @"radius" r

main :: IO ()
main = print [measure (Circle 2)]
```

A function on the type itself replaces the constraint.

```{.haskell example=partial-hasfield variant=after staging-options="-Werror=incomplete-record-selectors" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, error, fromInteger, print)

data Shape = Circle { radius :: Int } | Square

measure :: Shape -> Int
measure (Circle { radius = r }) = r
measure Square = error "radius: not a circle"

main :: IO ()
main = print [measure (Circle 2)]
```

### Staging with GHC

GHC's `-Werror=incomplete-record-selectors` makes both warnings errors with
the fork's codes, `GHC-17335` and `GHC-86894`.

## Updates that may fail

An update of a field that not every constructor has fails at run time on the
others. GHC reports it under `-Wincomplete-record-updates` (in `-Wall`);
ghc-condensed makes it an error with the code of every match that can fail,
`GHC-62161`.

```{.haskell example=partial-update variant=before ghc=ok staging-options="-Werror=incomplete-record-updates" ghc-staged=fail:GHC-62161 fork=fail:GHC-62161 run=yes}
module Main (main) where

import Prelude (IO, Int, Show, fromInteger, print)

data Shape = Circle { radius :: Int } | Dot
  deriving (Show)

resize :: Int -> Shape -> Shape
resize n s = s { radius = n }

main :: IO ()
main = print [resize 5 (Circle 2), Dot]
```

A match before the update takes the other constructors, with a call of
`error` where the update failed. `Circle{}` matches the constructor whatever
its fields.

```{.haskell example=partial-update variant=after staging-options="-Werror=incomplete-record-updates" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, Show, error, fromInteger, print)

data Shape = Circle { radius :: Int } | Dot
  deriving (Show)

resize :: Int -> Shape -> Shape
resize n s@Circle{} = s { radius = n }
resize _ Dot = error "resize: a dot has no radius"

main :: IO ()
main = print [resize 5 (Circle 2), Dot]
```

If such a value should pass through unchanged, `resize _ Dot = Dot` says so;
it is a change to the program.

### Staging with GHC

GHC's `-Werror=incomplete-record-updates` makes its warning an error with
the fork's code, `GHC-62161`.

## Putting it together

[A third worked port](../third-worked-port.md) takes one program through
errors of this chapter together with those of its neighbours, in the rounds
in which the fork reports them, and
[a fourth](../fourth-worked-port.md) does so for the fields that may fail.
