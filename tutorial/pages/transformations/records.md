---
title: Records
summary: >-
  A record is built with all its fields and updated through fields that
  identify its type: a missing field and an update that only a type
  annotation disambiguates are errors.
flags:
  - -Wmissing-fields
  - -Wambiguous-fields
  - DuplicateRecordFields
  - DisambiguateRecordFields
codes:
  - GHC-20125
  - GHC-02256
  - GHC-46537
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

## Putting it together

[A third worked port](../third-worked-port.md) takes one program through
errors of this chapter together with those of its neighbours, in the rounds
in which the fork reports them.
