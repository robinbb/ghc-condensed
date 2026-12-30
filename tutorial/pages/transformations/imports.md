---
title: Imports and exports
summary: >-
  The Prelude is never imported implicitly, and literals, negation,
  literal patterns and do blocks use the names in scope; each module lists
  what it takes from the Prelude, including the names that its syntax
  needs. Every import is used, every import and export item means what
  it says, pattern synonyms are named with `data`, and no import has a
  level.
flags:
  - ImplicitPrelude
  - RebindableSyntax
  - DataKinds
  - -Wunused-imports
  - -Wdodgy-imports
  - -Wdodgy-exports
  - -Wduplicate-exports
  - -Wpattern-namespace-specifier
  - ExplicitNamespaces
  - ExplicitLevelImports
  - ImplicitStagePersistence
codes:
  - GHC-76037
  - GHC-66111
  - GHC-38856
  - GHC-99623
  - GHC-61689
  - GHC-75356
  - GHC-47854
  - GHC-58481
  - GHC-46537
  - GHC-54721
  - GHC-35373
  - GHC-83865
  - GHC-56753
  - GHC-63397
  - GHC-54201
---

The renamer resolves each name in a module against what the module
defines and imports. ghc-condensed changes what is in scope and which
names a piece of syntax uses, so a ported module imports every name that
it uses, including some that its source never spells out. These errors
come from the renamer, so they are among the first that a port meets
([The porting loop](../porting.md)).

## The Prelude is never imported implicitly

GHC imports the Prelude into every module that does not import it
explicitly. ghc-condensed has no such import (the ImplicitPrelude extension
is deleted and hard-coded off), so a module that relies on it finds none of
the Prelude's names in scope, and the fork reports the first of them with
`GHC-76037`.

```{.haskell example=implicit-prelude variant=before ghc=ok fork=fail:GHC-76037 run=yes}
module Main (main) where

main :: IO ()
main = print (length "abc")
```

The rewrite is an import of the Prelude that lists the names that the
module uses. A list, not a whole `import Prelude`: an import that brings
nothing into use is an error in ghc-condensed, and the list also says which
names a later edit may remove.

```{.haskell example=implicit-prelude variant=after fork=ok run=yes}
module Main (main) where

import Prelude (IO, length, print)

main :: IO ()
main = print (length "abc")
```

### What the list holds

The list names more than the functions that the module calls, and two of
its forms are easy to miss. A data constructor goes under its type,
`Bool (True)`; listed on its own, it is an error, `GHC-35373`. A class
whose instances the module defines goes with the methods that those
instances define, `Show (show)`: an instance defines only methods that
are in scope, and the fork reports any other with `GHC-54721`.

```{.haskell example=instance-methods variant=before ghc=ok staging-options="-XRebindableSyntax" ghc-staged=fail:GHC-76037 fork=fail:GHC-76037 run=yes}
module Main (main) where

data Light = Red | Green

instance Show Light where
  show Red = "red"
  show Green = "green"

main :: IO ()
main = print (Red, True)
```

A list that names the constructor `True` on its own fails at the import,
before anything else in the module is checked.

```{.haskell example=instance-methods variant=wrong ghc-staged=fail:GHC-35373 fork=fail:GHC-35373}
module Main (main) where

import Prelude (IO, Show, True, print)

data Light = Red | Green

instance Show Light where
  show Red = "red"
  show Green = "green"

main :: IO ()
main = print (Red, True)
```

With `True` under its type, the import is valid, and the fork reaches the
instance, whose method `show` the list leaves out.

```{.haskell example=instance-methods variant=halfway ghc-staged=fail:GHC-54721 fork=fail:GHC-54721}
module Main (main) where

import Prelude (Bool (True), IO, Show, print)

data Light = Red | Green

instance Show Light where
  show Red = "red"
  show Green = "green"

main :: IO ()
main = print (Red, True)
```

```{.haskell example=instance-methods variant=after ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (Bool (True), IO, Show (show), print)

data Light = Red | Green

instance Show Light where
  show Red = "red"
  show Green = "green"

main :: IO ()
main = print (Red, True)
```

A type that the module names goes in the list as well, and a missing one
is not always reported as a name out of scope. ghc-condensed promotes every
data constructor to a type (DataKinds is hard-coded on), so where a
constructor of the same name is in scope, a type's name that the list
leaves out means the constructor. The fork then reports a kind error,
`GHC-83865`, at the signature that uses the name.

```{.haskell example=type-or-constructor variant=before ghc=ok staging-options="-XRebindableSyntax" ghc-staged=fail:GHC-76037 fork=fail:GHC-76037 run=yes}
module Main (main) where

data Kind = Number | String

describe :: Kind -> String
describe Number = "a number"
describe String = "a string"

main :: IO ()
main = putStrLn (describe String)
```

```{.haskell example=type-or-constructor variant=wrong ghc-staged=fail:GHC-83865 fork=fail:GHC-83865}
module Main (main) where

import Prelude (IO, putStrLn)

data Kind = Number | String

describe :: Kind -> String
describe Number = "a number"
describe String = "a string"

main :: IO ()
main = putStrLn (describe String)
```

The rewrite is the missing item.

```{.haskell example=type-or-constructor variant=after ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, String, putStrLn)

data Kind = Number | String

describe :: Kind -> String
describe Number = "a number"
describe String = "a string"

main :: IO ()
main = putStrLn (describe String)
```

Within the declaration of the constructor's own type, as in a field of
that type, the same omission is reported as `GHC-56753` instead.

```{.haskell example=type-in-own-declaration variant=before ghc=ok staging-options="-XRebindableSyntax" ghc-staged=fail:GHC-76037 fork=fail:GHC-76037 run=yes}
module Main (main) where

data Token = Number Int | String String

describe :: Token -> String
describe (Number n) = "number " ++ show n
describe (String s) = "string " ++ s

main :: IO ()
main = putStrLn (describe (String "abc"))
```

```{.haskell example=type-in-own-declaration variant=wrong ghc-staged=fail:GHC-56753 fork=fail:GHC-56753}
module Main (main) where

import Prelude (IO, Int, putStrLn, show, (++))

data Token = Number Int | String String

describe :: Token -> String
describe (Number n) = "number " ++ show n
describe (String s) = "string " ++ s

main :: IO ()
main = putStrLn (describe (String "abc"))
```

### A package without Prelude imports

A package written for GHC rarely imports the Prelude, and the fork
reports the names that a module lacks only once the modules that it
imports compile. A port that writes one list per build therefore takes a
round for every layer of the package's modules. The compiler can write
the lists instead:

1. Give each module that does not import the Prelude a whole
   `import Prelude`, after its other imports. The fork accepts a whole
   import that the module uses, and the module's meaning stays. In a
   module that uses none of the Prelude's names, such as one that only
   re-exports other modules, the import is unused, `GHC-66111`: delete it.
2. Port the rest of the package. To see the errors of all the modules of a
   component at once, build it with the fork's cabal-install and
   `-fkeep-going`, which makes GHC continue after a module that fails:

   ```
   cabal build all --ghc-options=-fkeep-going
   ```

   The renamer reports all the names that a module lacks in one pass, and a
   module whose imports fail is skipped until they compile ([The porting
   loop](../porting.md#why-a-fixed-module-reports-new-errors)). Some
   reports come from the whole import itself, and not all of them need a
   repair: see [Reports that the whole import
   causes](#reports-that-the-whole-import-causes).
3. Once everything compiles, compile it once more, in a new build
   directory, with the options that write the lists:

   ```
   mkdir lists
   cabal build all --builddir=dist-lists \
     --ghc-options="-ddump-minimal-imports -dumpdir $PWD/lists"
   ```

   For each module `M`, GHC writes `lists/M.imports`: the module's imports
   as lists of the names that it uses, in the forms that a list needs, a
   method under its class (`Num(fromInteger)`) and a constructor under its
   type (`Bool(True)`).
4. Replace each whole `import Prelude` with the Prelude's import in that
   file, leaving out `ifThenElse` ([Syntax uses the names in
   scope](#syntax-uses-the-names-in-scope)). The [script
   below](#a-script-that-inserts-the-lists) does this. The list of a
   generated module goes in the header of its `.x` or `.y` file.

Three details of step 3 decide whether it writes every list:

- **The directory must exist.** GHC does not create the one that
  `-dumpdir` names, and stops at the first module without it.
- **The build directory must be new.** GHC skips a module that is up to
  date, and then writes no list for it. In the build directory of step 2
  every module is.
- **Each `Main` needs a directory of its own.** The modules `Main` of two
  executables or test suites write the same file, `Main.imports`, and the
  last one stays. Build such components one at a time, with
  `cabal build exe:NAME`, each with its own `--builddir` and `-dumpdir`.
  Test suites are built only with `--enable-tests`.

cabal-install passes the component's own options to GHC: its language, its
extensions, its CPP options, its source directories and its packages. For a
program that you compile with `ghc --make`, give the same options there. Do
not name a package that no module imports, since the fork rejects it,
`GHC-42258` ([Package descriptions](packages.md)).

The order in step 1 matters. Where two whole imports provide the same
name, the list of the earlier one gets it.

```{.haskell example=prelude-from-dump variant=before ghc=ok staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=fail:GHC-76037 fork=fail:GHC-76037 run=yes}
module Main (main) where

import Data.List

longest :: [String] -> Int
longest xs = maximum (0 : map length xs)

main :: IO ()
main = print (longest (sortOn length ["ab", "c", "def"]))
```

With a whole `import Prelude` after `import Data.List`, the module
compiles, and the list that GHC writes for the Prelude names only what the
Prelude alone provides.

```{.haskell example=prelude-from-dump variant=halfway ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.List
import Prelude

longest :: [String] -> Int
longest xs = maximum (0 : map length xs)

main :: IO ()
main = print (longest (sortOn length ["ab", "c", "def"]))
```

With the whole `import Prelude` first, its list names
`length`, `map` and `maximum` as well, which `Data.List` also exports.
Once the Prelude import is a list, the compiler credits those names to
the whole `import Data.List`, and the fork reports the list's items as
redundant, `GHC-38856`.

```{.haskell example=prelude-from-dump variant=wrong ghc-staged=fail:GHC-38856 fork=fail:GHC-38856}
module Main (main) where

import Data.List
import Prelude (Foldable (length, maximum), IO, Int, Num (fromInteger), String, map, print)

longest :: [String] -> Int
longest xs = maximum (0 : map length xs)

main :: IO ()
main = print (longest (sortOn length ["ab", "c", "def"]))
```

The rewrite deletes the redundant items, which leaves the list that GHC
writes when the whole Prelude import comes last.

```{.haskell example=prelude-from-dump variant=after ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.List
import Prelude (IO, Int, Num (fromInteger), String, print)

longest :: [String] -> Int
longest xs = maximum (0 : map length xs)

main :: IO ()
main = print (longest (sortOn length ["ab", "c", "def"]))
```

### Reports that the whole import causes

Between steps 1 and 4, every name of the Prelude is in scope, and the fork
reports three kinds of clash with them. The first two concern names that
the module may never use, and for those the final list removes the clash.

| Report                                                    | Code                       | What to do                                  |
| --------------------------------------------------------- | -------------------------- | ------------------------------------------- |
| A local binding shadows a name of the Prelude             | `GHC-63397`                | Hide the name until the list replaces it    |
| A type variable has the name of a Prelude function        | `GHC-54201`, a warning     | Nothing; read the report again after step 4 |
| An item of another import repeats a name of the Prelude   | `GHC-38856` or `GHC-66111` | Delete the item                             |

GHC's implicit import is a whole import too, so its `-Wall` gives the first
and the third report on the original package. A package that GHC compiles
under `-Wall` without a warning has few of them or none.

**A local binding.** The argument `pred` below is no fault in the finished
module, whose list does not name the Prelude's `pred`.

```{.haskell example=whole-import-shadow variant=before ghc=ok staging-options="-XRebindableSyntax -Werror=unused-imports -Werror=name-shadowing" ghc-staged=fail:GHC-76037 fork=fail:GHC-76037 run=yes}
module Main (main) where

import Data.Char

select :: (Char -> Bool) -> String -> String
select pred s = filter pred s

main :: IO ()
main = putStrLn (select isDigit "a1b2")
```

```{.haskell example=whole-import-shadow variant=halfway staging-options="-XRebindableSyntax -Werror=unused-imports -Werror=name-shadowing" ghc-staged=fail:GHC-63397 fork=fail:GHC-63397}
module Main (main) where

import Data.Char
import Prelude

select :: (Char -> Bool) -> String -> String
select pred s = filter pred s

main :: IO ()
main = putStrLn (select isDigit "a1b2")
```

Shadowing is an error, so the module must compile without it before step 3
can write the list. Do not rename the argument: hide the Prelude's name.

```{.haskell example=whole-import-shadow variant=hiding staging-options="-XRebindableSyntax -Werror=unused-imports -Werror=name-shadowing" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.Char
import Prelude hiding (pred)

select :: (Char -> Bool) -> String -> String
select pred s = filter pred s

main :: IO ()
main = putStrLn (select isDigit "a1b2")
```

GHC writes a plain list for this import as for any other, and the
`hiding` clause goes when the list replaces it.

```{.haskell example=whole-import-shadow variant=after staging-options="-XRebindableSyntax -Werror=unused-imports -Werror=name-shadowing" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.Char
import Prelude (Bool, IO, String, filter, putStrLn)

select :: (Char -> Bool) -> String -> String
select pred s = filter pred s

main :: IO ()
main = putStrLn (select isDigit "a1b2")
```

If the module also uses the Prelude's `pred` elsewhere, the `hiding` clause
shows it: that use is now a name not in scope, `GHC-88464`. The shadowing
is then real and would be reported with the final list too. Remove the name
from the clause and rename the local binding
([Shadowing](bindings.md#shadowing)).

There is one name never to hide: `otherwise`. A report of it comes from a
`case` alternative that begins with `otherwise ->`, which takes `_ ->`
instead ([Unused pattern
variables](bindings.md#unused-pattern-variables)).

**A type variable.** The signature of `ignored` binds a type variable
`null`, which is also a function of the Prelude. The report is a warning in
the fork's `-Wall`, so it stops nothing unless warnings are errors, as they
are in this example. The final list does not name `null`, and the warning
goes.

```{.haskell example=whole-import-capture variant=before ghc=ok ghc-options="-Wall -Werror" staging-options="-XRebindableSyntax -Wterm-variable-capture" ghc-staged=fail:GHC-76037 fork=fail:GHC-76037 run=yes}
module Main (main) where

ignored :: Applicative f => null -> s -> f s
ignored _ s = pure s

main :: IO ()
main = ignored 'x' "s" >>= putStrLn
```

```{.haskell example=whole-import-capture variant=halfway ghc-options="-Wall -Werror" staging-options="-XRebindableSyntax -Wterm-variable-capture" ghc-staged=fail:GHC-54201 fork=fail:GHC-54201}
module Main (main) where

import Prelude

ignored :: Applicative f => null -> s -> f s
ignored _ s = pure s

main :: IO ()
main = ignored 'x' "s" >>= putStrLn
```

```{.haskell example=whole-import-capture variant=after ghc-options="-Wall -Werror" staging-options="-XRebindableSyntax -Wterm-variable-capture" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (Applicative (pure), IO, Monad ((>>=)), putStrLn)

ignored :: Applicative f => null -> s -> f s
ignored _ s = pure s

main :: IO ()
main = ignored 'x' "s" >>= putStrLn
```

Leave `-Werror` out of the options until step 4 is done, and this kind
needs no action. A warning that is still there afterwards is real ([Type
variables named like
terms](bindings.md#type-variables-named-like-terms)).

**An item of another import.** The Prelude exports `liftA2`, so the item
that names it in another import is redundant beside the whole import, and
GHC puts `liftA2` in the Prelude's list.

```{.haskell example=whole-import-item variant=before ghc=ok staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=fail:GHC-76037 fork=fail:GHC-76037 run=yes}
module Main (main) where

import Control.Applicative (liftA2, liftA3)

main :: IO ()
main = do
  print (liftA2 max (Just 'a') (Just 'b'))
  print (liftA3 zip3 (Just "a") (Just "b") (Just "c"))
```

```{.haskell example=whole-import-item variant=halfway staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=fail:GHC-38856 fork=fail:GHC-38856}
module Main (main) where

import Control.Applicative (liftA2, liftA3)
import Prelude

main :: IO ()
main = do
  print (liftA2 max (Just 'a') (Just 'b'))
  print (liftA3 zip3 (Just "a") (Just "b") (Just "c"))
```

This report is no accident of the method. Delete the item at once, and the
import with it if it has no other (`GHC-66111`); the final list then brings
the name in.

```{.haskell example=whole-import-item variant=after staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Control.Applicative (liftA3)
import Prelude
  ( Applicative (liftA2), IO, Maybe (Just), Monad ((>>)), Ord (max), print
  , zip3
  )

main :: IO ()
main = do
  print (liftA2 max (Just 'a') (Just 'b'))
  print (liftA3 zip3 (Just "a") (Just "b") (Just "c"))
```

### A script that inserts the lists

GHC writes each list with one item to a line and in an order of its own.
Only the items count: their order and the layout are yours to choose. This
script does step 4 for a whole package. Save it as `PreludeLists.hs` and
run it with either compiler's `runghc`, naming the directory of the lists
and the source files, those for Alex and Happy included:

```
runghc PreludeLists.hs lists src/Text/Parse.hs src/Lexer.x
```

```{.haskell example=prelude-lists-script variant=before file=PreludeLists.hs ghc=ok fork=ok run=yes}
-- Replaces each whole import of the Prelude by the list that GHC's
-- -ddump-minimal-imports wrote for the module:
--
--   runghc PreludeLists.hs LISTS FILE...
--
-- LISTS is the directory of the .imports files.
module PreludeLists (main) where

import Control.Exception (IOException, try)
import Data.Char (isAlphaNum, isSpace, isUpper)
import Data.List (intercalate, isPrefixOf, stripPrefix)
import Prelude
  ( Bool (False, True), Either (Left, Right), FilePath, IO, Int
  , Maybe (Just, Nothing), String, and, any, drop, dropWhile, elem
  , filter, fromInteger, length, lines, mapM, null, otherwise, pure
  , putStrLn, reverse, take, takeWhile, unlines, unwords, words, (+), (++)
  , (-), (/=), (<=), (==), (>>), (>>=), (&&), (||)
  )
import System.Environment (getArgs)
import System.Exit (die, exitFailure)
import System.IO
  ( IOMode (ReadMode, WriteMode), hGetContents', hPutStr, hSetEncoding, utf8
  , withFile
  )

main :: IO ()
main = do
  args <- getArgs
  case args of
    lists : files@(_ : _) -> do
      results <- mapM (rewrite lists) files
      if and results then pure () else exitFailure
    _ -> die "usage: runghc PreludeLists.hs LISTS FILE..."

-- Rewrites one file and says what it did. The result is False if the file
-- has a whole import of the Prelude but there is no list for it.
rewrite :: FilePath -> FilePath -> IO Bool
rewrite lists file = do
  source <- readUtf8 file
  case splitAtWhole (lines source) of
    Nothing -> say True "has no whole import of the Prelude"
    Just (before, after) -> do
      let path = lists ++ "/" ++ moduleName (lines source) ++ ".imports"
      list <- try (readUtf8 path)
      case list of
        Left e -> say False ("cannot read " ++ path ++ unread e)
        Right text -> case preludeItems (lines text) of
          Nothing -> say False ("found no Prelude list in " ++ path)
          Just items -> do
            writeUtf8 file (unlines (before ++ layout items ++ after))
            say True (if null items then "import deleted" else "list added")
  where
    say result message = putStrLn (file ++ ": " ++ message) >> pure result
    unread :: IOException -> String
    unread _ = " (does the module compile?)"

-- The lines before and after the whole import, with or without `hiding`.
-- An import that has a list already is not a whole import.
splitAtWhole :: [String] -> Maybe ([String], [String])
splitAtWhole [] = Nothing
splitAtWhole (line : rest) = case words (unwords (line : continuation)) of
  ["import", "Prelude"] -> Just ([], rest)
  "import" : "Prelude" : next : _
    | "--" `isPrefixOf` next -> Just ([], rest)
    | "hiding" `isPrefixOf` next ->
        Just ([], drop (length continuation) rest)
  _ -> case splitAtWhole rest of
    Just (before, after) -> Just (line : before, after)
    Nothing -> Nothing
  where
    continuation = indented rest

-- The indented lines that continue a declaration.
indented :: [String] -> [String]
indented = takeWhile (\line -> any isSpace (take 1 line))

-- The name in the module header, which may be inside the braces of an Alex
-- or Happy file; Main without a header.
moduleName :: [String] -> String
moduleName [] = "Main"
moduleName (line : rest) =
  case words (unwords (dropWhile (`elem` "{ ") line : take 1 rest)) of
    "module" : name : _ | any isUpper (take 1 name) -> takeWhile isName name
    _ -> moduleName rest
  where
    isName c = isAlphaNum c || c `elem` "._'"

-- The items of the Prelude's list in a .imports file. An `if` needs no
-- item, so `ifThenElse` is left out.
preludeItems :: [String] -> Maybe [String]
preludeItems [] = Nothing
preludeItems (line : rest) =
  case stripPrefix "import Prelude (" (unwords (words declaration)) of
    Just list -> Just (filter wanted (splitItems 0 "" (dropLast list)))
    Nothing -> preludeItems rest
  where
    declaration = unwords (line : indented rest)
    wanted item = item /= "" && item /= "ifThenElse"
    dropLast list = reverse (drop 1 (reverse list))

-- Splits a list at the commas that are outside parentheses.
splitItems :: Int -> String -> String -> [String]
splitItems _ item [] = [trim (reverse item)]
splitItems depth item (c : cs)
  | c == ',', depth == 0 = trim (reverse item) : splitItems 0 "" cs
  | c == '(' = splitItems (depth + 1) (c : item) cs
  | c == ')' = splitItems (depth - 1) (c : item) cs
  | otherwise = splitItems depth (c : item) cs

trim :: String -> String
trim text = unwords (words text)

-- The import on one line if it fits, otherwise in rows.
layout :: [String] -> [String]
layout [] = []
layout (item : items)
  | length short <= width = [short]
  | otherwise = "import Prelude" : rows ("  ( " ++ item) items
  where
    width = 76
    short = "import Prelude (" ++ intercalate ", " (item : items) ++ ")"
    rows row [] = [row, "  )"]
    rows row (next : others)
      | length longer <= width = rows longer others
      | otherwise = row : rows ("  , " ++ next) others
      where
        longer = row ++ ", " ++ next

readUtf8 :: FilePath -> IO String
readUtf8 path =
  withFile path ReadMode (\h -> hSetEncoding h utf8 >> hGetContents' h)

writeUtf8 :: FilePath -> String -> IO ()
writeUtf8 path text =
  withFile path WriteMode (\h -> hSetEncoding h utf8 >> hPutStr h text)
```

```{.haskell .hidden example=prelude-lists-script variant=before file=Main.hs}
module Main (main) where

import Prelude
  ( FilePath, IO, String, mapM_, putStr, putStrLn, readFile, writeFile, (++)
  , (>>), (>>=)
  )
import qualified PreludeLists
import System.Environment (withArgs)

main :: IO ()
main = do
  mapM_ (\(path, text) -> writeFile path text) inputs
  withArgs [".", "Digits.hs", "Lexer.x"] PreludeLists.main
  show' "Digits.hs"
  show' "Lexer.x"

show' :: FilePath -> IO ()
show' path = do
  putStrLn ("\n" ++ path ++ " now:\n")
  text <- readFile path
  putStr text

inputs :: [(FilePath, String)]
inputs =
  [ ( "Digits.hs"
    , "module Text.Digits (select) where\n\nimport Data.Char\n\
      \import Prelude hiding\n  ( pred\n  )\n\n\
      \select :: (Char -> Bool) -> String -> String\n\
      \select pred s = if null s then s else filter pred s\n" )
  , ( "Text.Digits.imports"
    , "import Data.Char ( Char )\nimport Prelude\n    ( Foldable(null),\n\
      \      Bool,\n      String,\n      ifThenElse,\n      filter )\n" )
  , ( "Lexer.x"
    , "{\nmodule Lexer (Token, lexer) where\n\nimport Prelude\n}\n\n\
      \%wrapper \"basic\"\n" )
  , ( "Lexer.imports"
    , "import Prelude\n    ( seq,\n      otherwise,\n      fromIntegral,\n\
      \      Enum(fromEnum),\n      Num(fromInteger, (+)),\n\
      \      Ord((>=), (<=), (<)),\n      Show,\n      Maybe(..),\n\
      \      ifThenElse,\n      map )\n\
      \import qualified Data.Char ( ord )\n" )
  ]
```

The output above is that of a run on two small files, a module with a
`hiding` clause and an Alex file.

```{.haskell .hidden example=prelude-lists-script variant=expected file=Main.hs fork=ok run=yes}
module Main (main) where

import Prelude (IO, String, mapM_, putStrLn)

main :: IO ()
main = mapM_ putStrLn expected

expected :: [String]
expected =
  [ "Digits.hs: list added"
  , "Lexer.x: list added"
  , ""
  , "Digits.hs now:"
  , ""
  , "module Text.Digits (select) where"
  , ""
  , "import Data.Char"
  , "import Prelude (Foldable(null), Bool, String, filter)"
  , ""
  , "select :: (Char -> Bool) -> String -> String"
  , "select pred s = if null s then s else filter pred s"
  , ""
  , "Lexer.x now:"
  , ""
  , "{"
  , "module Lexer (Token, lexer) where"
  , ""
  , "import Prelude"
  , "  ( seq, otherwise, fromIntegral, Enum(fromEnum), Num(fromInteger, (+))"
  , "  , Ord((>=), (<=), (<)), Show, Maybe(..), map"
  , "  )"
  , "}"
  , ""
  , "%wrapper \"basic\""
  ]
```

The script overwrites the files that it is given, so commit them first. It
leaves an import that has a list already as it is, so a second run changes
nothing. Three cases need a hand:

- **A module with several whole imports of the Prelude**, one for each
  branch of a CPP conditional. The script replaces the first only, and the
  list holds only the names that the branch in use needs ([Imports under
  CPP](#imports-under-cpp)).
- **A file for Alex or Happy.** The generated module has imports of its
  own after those of the header, so the fork may report an item of the
  list as redundant, `GHC-38856`. Delete that item.
- **A literate module.** The script does not see an import behind a `>`.

### Staging with GHC

GHC's `-XRebindableSyntax` turns off the implicit import of the Prelude,
and GHC then rejects each *before* variant of this section with the
fork's code, `GHC-76037`. The faults of a written list are GHC's errors
as well, and GHC reports each *wrong* variant, and the *halfway* variants
that the fork rejects, with the fork's codes: a redundant item under
`-Werror=unused-imports`, shadowing under `-Werror=name-shadowing`, and the
captured name under `-Wterm-variable-capture`.

## Syntax uses the names in scope

ghc-condensed always applies RebindableSyntax: a piece of syntax that GHC
desugars into a call of a Prelude function calls instead the function of
that name that is in scope. GHC calls the Prelude's function whatever is in
scope. So a module whose explicit Prelude import lists only the names that
its source spells out is complete for GHC, but not for the fork, which
reports each missing name with `GHC-76037`, at the syntax that needs it.

| Syntax                                                          | Names it needs in scope  |
| --------------------------------------------------------------- | ------------------------ |
| An integer literal, in an expression or a pattern (`3`)         | `fromInteger`            |
| A fractional literal in an expression (`1.5`)                   | `fromRational`           |
| A negation (`-x`), but not a negative literal (`-1`, `-1.5`)    | `negate`                 |
| A numeric literal in a pattern (`0`)                            | `(==)`, beside the above |
| A bind statement in a `do` block (`x <- e`)                     | `(>>=)`                  |
| A bind statement whose pattern can fail (`Just x <- e`)         | `fail`, beside `(>>=)`   |
| Any other statement of a `do` block but the last or a `let`     | `(>>)`                   |

A negative literal is one literal and needs what the number alone needs;
only a negative zero needs `negate` as well ([Negative
literals](syntax.md#negative-literals)).

A `let` statement, a string literal or a string pattern, an arithmetic
sequence (`[1 .. n]`) and a list comprehension need no name beyond those
that they spell out, and neither does an `if`, unless the module brings a
function named `ifThenElse` into scope, which the `if` then calls. A whole
`import Prelude` does so: the fork's Prelude exports an `ifThenElse` that
chooses as `if` does, so the program's meaning stays. The list that
`-ddump-minimal-imports` writes for such a module names `ifThenElse`;
leave it out, since an `if` needs no item of its own. The overloaded
syntaxes behave like the table's: under OverloadedStrings, for instance,
a string literal needs `fromString` in scope.

### Literals

An integer literal is `fromInteger` applied to the literal's value, so
each one is reported until `fromInteger` is imported.

```{.haskell example=literal-needs-frominteger variant=before ghc=ok staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=fail:GHC-76037 fork=fail:GHC-76037 run=yes}
module Main (main) where

import Prelude (IO, Int, print, (+))

main :: IO ()
main = print (1 + 2 :: Int)
```

The rewrite adds the name to the import list, as the fork's message
suggests.

```{.haskell example=literal-needs-frominteger variant=after staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, (+))

main :: IO ()
main = print (1 + 2 :: Int)
```

A numeric literal in a pattern is compared with the argument by `(==)`,
so a function that matches a literal needs `(==)` too, even when the
module never compares anything itself.

```{.haskell example=literal-pattern-needs-eq variant=before ghc=ok staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=fail:GHC-76037 fork=fail:GHC-76037 run=yes}
module Main (main) where

import Prelude (Bool (False, True), IO, Int, fromInteger, print)

isZero :: Int -> Bool
isZero 0 = True
isZero _ = False

main :: IO ()
main = print (isZero 0)
```

```{.haskell example=literal-pattern-needs-eq variant=after staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (Bool (False, True), IO, Int, fromInteger, print, (==))

isZero :: Int -> Bool
isZero 0 = True
isZero _ = False

main :: IO ()
main = print (isZero 0)
```

### `do` blocks

A `do` block is a chain of `(>>=)` and `(>>)`: a bind statement needs
`(>>=)`, and any other statement but the last or a `let` needs `(>>)`.

```{.haskell example=do-needs-then variant=before ghc=ok staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=fail:GHC-76037 fork=fail:GHC-76037 run=yes}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = do
  putStrLn "one"
  putStrLn "two"
```

```{.haskell example=do-needs-then variant=after staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn, (>>))

main :: IO ()
main = do
  putStrLn "one"
  putStrLn "two"
```

A bind statement whose pattern can fail calls `fail` when the value does
not match, so it needs `fail` beside `(>>=)`. A pattern that cannot fail,
such as a variable or a tuple, needs no `fail`.

```{.haskell example=do-pattern-needs-fail variant=before ghc=ok staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=fail:GHC-76037 fork=fail:GHC-76037 run=yes}
module Main (main) where

import Prelude (IO, Int, Maybe (Just), fromInteger, print, pure, (>>=))

main :: IO ()
main = do
  Just n <- pure (Just (3 :: Int))
  print n
```

```{.haskell example=do-pattern-needs-fail variant=after staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude
  ( IO, Int, Maybe (Just), fail, fromInteger, print, pure, (>>=)
  )

main :: IO ()
main = do
  Just n <- pure (Just (3 :: Int))
  print n
```

### A function of the module's own

No compiler reports the opposite case, in which the module has a function of
one of these names that is not the Prelude's. GHC's syntax ignores it, and
the fork's syntax calls it. If the types fit, the program compiles with both
compilers and does something else. In this example GHC's `do` block stops at
`Nothing`, and the program prints `Just 1`. The fork's goes on with 0, and
the program prints `Just 2`.

```{.haskell example=own-bind-operator variant=before ghc=ok staging-options="-XRebindableSyntax" ghc-staged=ok fork=ok}
module Main (main) where

import Prelude (IO, Int, Maybe (Just, Nothing), fromInteger, print, (+))
import qualified Prelude as P

infixl 1 >>=

-- | Gives 0 to the function when there is no value.
(>>=) :: Maybe Int -> (Int -> Maybe Int) -> Maybe Int
Nothing >>= f = f 0
Just n >>= f = f n

next :: Maybe Int -> Maybe Int
next m = do
  n <- m
  P.pure (n + 1)

main :: IO ()
main = print (next Nothing >>= \n -> Just (n + 1))
```

The rewrite renames the module's function and imports the Prelude's.

```{.haskell example=own-bind-operator variant=after staging-options="-XRebindableSyntax" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude
  (IO, Int, Maybe (Just, Nothing), fromInteger, print, pure, (+), (>>=))

infixl 1 `orZero`

-- | Gives 0 to the function when there is no value.
orZero :: Maybe Int -> (Int -> Maybe Int) -> Maybe Int
orZero Nothing f = f 0
orZero (Just n) f = f n

next :: Maybe Int -> Maybe Int
next m = do
  n <- m
  pure (n + 1)

main :: IO ()
main = print (next Nothing `orZero` \n -> Just (n + 1))
```

```{.haskell .hidden example=own-bind-operator variant=expected staging-options="-XRebindableSyntax" fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "Just 1"
```

```{.haskell .hidden example=own-bind-operator-kept fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, Maybe (Just, Nothing), fromInteger, print, (+))
import qualified Prelude as P

infixl 1 >>=

-- | Gives 0 to the function when there is no value.
(>>=) :: Maybe Int -> (Int -> Maybe Int) -> Maybe Int
Nothing >>= f = f 0
Just n >>= f = f n

next :: Maybe Int -> Maybe Int
next m = do
  n <- m
  P.pure (n + 1)

main :: IO ()
main = print (next Nothing >>= \n -> Just (n + 1))
```

```{.haskell .hidden example=own-bind-operator-kept variant=expected fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "Just 2"
```

A definition in another module does the same when this one imports it.
Search the package, before the port, for modules that define or import a
function named `(>>=)`, `(>>)`, `fail`, `negate`, `fromInteger`,
`fromRational`, `(==)` or `ifThenElse` that is not the Prelude's. If the
Prelude's own function is in scope beside it, the fork reports an ambiguous
name, so the silent cases are the modules that keep the Prelude's out: look
for the word `hiding`, for a qualified import of the Prelude and for a
Prelude import with a list. If the syntax was meant to call the module's
function, as where RebindableSyntax was on, nothing changes.

A `(==)` of the module's own changes the numeric patterns of most types,
such as `Integer` and `Double`, but not those of `Int` and `Word`, which the
compiler compares by itself.

```{.haskell .hidden example=own-equality-in-pattern fork=ok run=yes}
module Main (main) where

import Prelude
  (Bool (False), Double, IO, Int, Integer, String, Word, fromInteger, putStrLn
  , (>>))

(==) :: a -> a -> Bool
_ == _ = False

atInteger :: Integer -> String
atInteger 0 = "zero"
atInteger _ = "other"

atDouble :: Double -> String
atDouble 0 = "zero"
atDouble _ = "other"

atInt :: Int -> String
atInt 0 = "zero"
atInt _ = "other"

atWord :: Word -> String
atWord 0 = "zero"
atWord _ = "other"

main :: IO ()
main = do
  putStrLn (atInteger 0)
  putStrLn (atDouble 0)
  putStrLn (atInt 0)
  putStrLn (atWord 0)
```

```{.haskell .hidden example=own-equality-in-pattern variant=expected fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn, (>>))

main :: IO ()
main = do
  putStrLn "other"
  putStrLn "other"
  putStrLn "zero"
  putStrLn "zero"
```

### Names that GHC calls unused

GHC does not use these names, so with `-Wunused-imports` it reports each
of them as a redundant import. The warning is harmless, and the name must
stay: ghc-condensed needs it.

### Staging with GHC

GHC's `-XRebindableSyntax` makes its syntax use the names in scope, as the
fork's does, and turns off the implicit import of the Prelude with it. Under
it, GHC rejects each *before* variant above with the fork's code,
`GHC-76037`, and accepts each *after* variant even under
`-Werror=unused-imports`: the names that the syntax uses then count as used,
so GHC no longer calls their imports redundant. A `do` block that meets the
module's own `(>>=)` changes under the option as it does in the fork, and as
silently.

## Unused imports

GHC reports an unused import as a warning, under `-Wunused-imports` (in
`-W`). ghc-condensed reports it as an error, under `-w` too: `GHC-66111`
for a whole import from which the module uses nothing, and `GHC-38856`
for the names of an item list that the module does not use. The fork
reports these once the module's names are resolved, and before it checks
the module's patterns.

```{.haskell example=unused-whole-import variant=before ghc=ok staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=fail:GHC-66111 fork=fail:GHC-66111 run=yes}
module Main (main) where

import Data.Char
import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "hi"
```

The rewrite deletes the import.

```{.haskell example=unused-whole-import variant=after staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "hi"
```

An item that the module does not use is deleted from its list, and the
import goes if its list becomes empty.

```{.haskell example=unused-import-item variant=before ghc=ok staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=fail:GHC-38856 fork=fail:GHC-38856 run=yes}
module Main (main) where

import Data.List (nub, sort)
import Prelude (IO, Int, fromInteger, print)

main :: IO ()
main = print (sort [3, 1, 2 :: Int])
```

```{.haskell example=unused-import-item variant=after staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.List (sort)
import Prelude (IO, Int, fromInteger, print)

main :: IO ()
main = print (sort [3, 1, 2 :: Int])
```

### Imports under CPP

A module under CPP is compiled in one configuration at a time, and each
configuration must use every import that it sees. An import that only one
branch of a conditional uses goes inside that branch. An import inside a
branch that an unconditional import of the same module already covers is
unused in every configuration: GHC credits each use to the whole import,
and the fork reports the branch's import, `GHC-66111`.

```{.haskell example=cpp-covered-import variant=before ghc=ok staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=fail:GHC-66111 fork=fail:GHC-66111 run=yes}
{-# LANGUAGE CPP #-}
module Main (main) where

import Data.List
#if MIN_VERSION_base(4,8,0)
import Data.List (foldl')
#endif
import Prelude (IO, Int, fromInteger, print, (+))

main :: IO ()
main = print (foldl' (+) 0 (sort [3, 1, 2 :: Int]))
```

The rewrite deletes the branch's import, and the conditional with it.

```{.haskell example=cpp-covered-import variant=after staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.List
import Prelude (IO, Int, fromInteger, print, (+))

main :: IO ()
main = print (foldl' (+) 0 (sort [3, 1, 2 :: Int]))
```

A Prelude name that only one branch uses is the same case: one item list
that serves both branches names something that each configuration leaves
unused, `GHC-38856`.

```{.haskell example=cpp-branch-names variant=before ghc=ok staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=fail:GHC-38856 fork=fail:GHC-38856 run=yes}
{-# LANGUAGE CPP #-}
module Main (main) where

import Prelude (IO, Int, foldr, fromInteger, print, sum, (+))

total :: [Int] -> Int
#if MIN_VERSION_base(4,8,0)
total xs = sum xs
#else
total xs = foldr (+) 0 xs
#endif

main :: IO ()
main = print (total [1, 2, 3])
```

The rewrite keeps the names that every branch uses in one list, and gives
each branch an import of its own for the rest.

```{.haskell example=cpp-branch-names variant=after staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE CPP #-}
module Main (main) where

import Prelude (IO, Int, fromInteger, print)
#if MIN_VERSION_base(4,8,0)
import Prelude (sum)
#else
import Prelude (foldr, (+))
#endif

total :: [Int] -> Int
#if MIN_VERSION_base(4,8,0)
total xs = sum xs
#else
total xs = foldr (+) 0 xs
#endif

main :: IO ()
main = print (total [1, 2, 3])
```

`check` compiles each example in the configuration that the compilers
take, here the first branch; the other configurations are checked by
building in them.

### A name imported twice

When two imports bring the same entity into scope, GHC counts each use for
one of them only, and the other import's item is unused. It prefers an
unqualified import to a qualified one, a whole import to an item list, a
`T(..)` item to a listed name, and then the earlier import. Here both
lists name `map`, the same function, and the Prelude's comes second.

```{.haskell example=name-imported-twice variant=before ghc=ok staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=fail:GHC-38856 fork=fail:GHC-38856 run=yes}
module Main (main) where

import Data.List (map, sort)
import Prelude (IO, Int, fromInteger, map, print, (+))

main :: IO ()
main = print (sort (map (+ 1) [3, 1, 2 :: Int]))
```

The rewrite deletes the item that the fork reports.

```{.haskell example=name-imported-twice variant=after staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.List (map, sort)
import Prelude (IO, Int, fromInteger, print, (+))

main :: IO ()
main = print (sort (map (+ 1) [3, 1, 2 :: Int]))
```

### Imports kept for their instances

A module imported only for the instances that it defines provides no name
that the module uses, so a whole import of it is unused. An empty item
list imports the instances alone, as the fork's message suggests. Here
`Instances` defines the `Show` instance of `Shape`, which `print` uses.

```{.haskell example=instances-only-import variant=before ghc=ok staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=fail:GHC-66111 fork=fail:GHC-66111 run=yes}
module Shapes (Shape (Circle, Square)) where

import Prelude (Int)

data Shape = Circle Int | Square Int
```

```{.haskell example=instances-only-import variant=before ghc=ok staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=fail:GHC-66111 fork=fail:GHC-66111 run=yes}
module Instances () where

import Prelude (Show (show), (++))
import Shapes (Shape (Circle, Square))

instance Show Shape where
  show (Circle r) = "circle " ++ show r
  show (Square s) = "square " ++ show s
```

```{.haskell example=instances-only-import variant=before ghc=ok staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=fail:GHC-66111 fork=fail:GHC-66111 run=yes}
module Main (main) where

import Instances
import Prelude (IO, fromInteger, print)
import Shapes (Shape (Circle))

main :: IO ()
main = print (Circle 2)
```

```{.haskell .hidden example=instances-only-import variant=after staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=ok fork=ok run=yes}
module Shapes (Shape (Circle, Square)) where

import Prelude (Int)

data Shape = Circle Int | Square Int
```

```{.haskell .hidden example=instances-only-import variant=after staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=ok fork=ok run=yes}
module Instances () where

import Prelude (Show (show), (++))
import Shapes (Shape (Circle, Square))

instance Show Shape where
  show (Circle r) = "circle " ++ show r
  show (Square s) = "square " ++ show s
```

```{.haskell example=instances-only-import variant=after staging-options="-XRebindableSyntax -Werror=unused-imports" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Instances ()
import Prelude (IO, fromInteger, print)
import Shapes (Shape (Circle))

main :: IO ()
main = print (Circle 2)
```

### Staging with GHC

GHC's `-Werror=unused-imports` makes its warnings about unused imports
errors with the fork's codes, `GHC-66111` for a whole import and `GHC-38856`
for an item. Pair it with `-XRebindableSyntax`, as the examples above do, or
GHC reports the imports of `fromInteger` and the other names that the syntax
uses as unused ([Names that GHC calls
unused](#names-that-ghc-calls-unused)).

## Dodgy imports

GHC warns, under `-Wdodgy-imports` (in `-W`), about an import item that
cannot mean what it seems to say; ghc-condensed rejects it, under `-w`
too. `GHC-99623` reports a `T(..)` item for a type that has nothing to
bring along: a type synonym, a type imported abstractly, a class without
methods. `GHC-61689` reports a `hiding` clause that names something the
module does not export, and `GHC-10237` a hidden child that its parent
lacks.

```{.haskell example=synonym-with-dotdot variant=before ghc=ok staging-options="-Werror=dodgy-imports" ghc-staged=fail:GHC-99623 fork=fail:GHC-99623 run=yes}
module Main (main) where

import Prelude (IO, String (..), putStrLn)

greeting :: String
greeting = "hello"

main :: IO ()
main = putStrLn greeting
```

`String` is a synonym, with no constructors to import; the rewrite names
it alone.

```{.haskell example=synonym-with-dotdot variant=after staging-options="-Werror=dodgy-imports" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, String, putStrLn)

greeting :: String
greeting = "hello"

main :: IO ()
main = putStrLn greeting
```

A `hiding` clause often outlives the name that it hid: the Prelude
exported `catch` long ago, and old modules still hide it.

```{.haskell example=hiding-unexported variant=before ghc=ok staging-options="-Werror=dodgy-imports" ghc-staged=fail:GHC-61689 fork=fail:GHC-61689 run=yes}
module Main (main) where

import Prelude hiding (catch)

main :: IO ()
main = print (length "abc")
```

The rewrite deletes the name from the clause, and the clause if it
becomes empty.

```{.haskell example=hiding-unexported variant=after staging-options="-Werror=dodgy-imports" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude

main :: IO ()
main = print (length "abc")
```

### Staging with GHC

GHC's `-Werror=dodgy-imports` makes both warnings errors, with the fork's
codes, `GHC-99623` and `GHC-61689`.

## Exports

The export list has the same two kinds of error. GHC warns, under
`-Wdodgy-exports` (in `-W`), about a `T(..)` item with nothing to export
along with `T`, and, under `-Wduplicate-exports` (on by default), about an
entity that the list exports twice; ghc-condensed rejects both, with
`GHC-75356` and `GHC-47854`, under `-w` too. A `module M` item that
exports nothing, because `M` is imported qualified only or with an empty
list, is an error as well, `GHC-64649`.

```{.haskell example=synonym-export-with-dotdot variant=before ghc=ok staging-options="-Werror=dodgy-exports" ghc-staged=fail:GHC-75356 fork=fail:GHC-75356 run=yes}
module Main (main, Name (..)) where

import Prelude (IO, String, putStrLn)

type Name = String

main :: IO ()
main = putStrLn ("hello" :: Name)
```

```{.haskell example=synonym-export-with-dotdot variant=after staging-options="-Werror=dodgy-exports" ghc-staged=ok fork=ok run=yes}
module Main (main, Name) where

import Prelude (IO, String, putStrLn)

type Name = String

main :: IO ()
main = putStrLn ("hello" :: Name)
```

An entity counts as exported twice when one item names it and another
covers it, as `Pretty (..)` covers the method `pretty`. The rewrite keeps
one of the two.

```{.haskell example=duplicate-export variant=before ghc=ok staging-options="-Werror=duplicate-exports" ghc-staged=fail:GHC-47854 fork=fail:GHC-47854 run=yes}
module Main (main, Pretty (..), pretty) where

import Prelude (Bool (False, True), IO, String, putStrLn)

class Pretty a where
  pretty :: a -> String

instance Pretty Bool where
  pretty True = "yes"
  pretty False = "no"

main :: IO ()
main = putStrLn (pretty True)
```

```{.haskell example=duplicate-export variant=after staging-options="-Werror=duplicate-exports" ghc-staged=ok fork=ok run=yes}
module Main (main, Pretty (..)) where

import Prelude (Bool (False, True), IO, String, putStrLn)

class Pretty a where
  pretty :: a -> String

instance Pretty Bool where
  pretty True = "yes"
  pretty False = "no"

main :: IO ()
main = putStrLn (pretty True)
```

### Staging with GHC

GHC's `-Werror=dodgy-exports` and `-Werror=duplicate-exports` make these
warnings errors, with the fork's codes, `GHC-75356` and `GHC-47854`.

## The `pattern` namespace

GHC accepts the keyword `pattern` before a pattern synonym in an import or
export list, and warns about it under `-Wpattern-namespace-specifier` (in
`-Wcompat`), suggesting `data` instead. ghc-condensed no longer has that
syntax: the keyword is a parse error, `GHC-58481`. `data` takes its place;
the ExplicitNamespaces extension, which allows it, is always on in the
fork.

```{.haskell example=pattern-namespace variant=before ghc=ok staging-options="-Werror=pattern-namespace-specifier" ghc-staged=fail:GHC-68383 fork=fail:GHC-58481 run=yes}
{-# LANGUAGE PatternSynonyms #-}

module Shapes (Shape (Circle), pattern Unit) where

import Prelude (Int, Show, fromInteger, (==))

data Shape = Circle Int
  deriving (Show)

pattern Unit :: Shape
pattern Unit = Circle 1
```

```{.haskell example=pattern-namespace variant=before ghc=ok staging-options="-Werror=pattern-namespace-specifier" ghc-staged=fail:GHC-68383 fork=fail:GHC-58481 run=yes}
{-# LANGUAGE PatternSynonyms #-}

module Main (main) where

import Prelude (IO, print)
import Shapes (pattern Unit)

main :: IO ()
main = print Unit
```

```{.haskell example=pattern-namespace variant=after staging-options="-Werror=pattern-namespace-specifier" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE PatternSynonyms #-}

module Shapes (Shape (Circle), data Unit) where

import Prelude (Int, Show, fromInteger, (==))

data Shape = Circle Int
  deriving (Show)

pattern Unit :: Shape
pattern Unit = Circle 1
```

```{.haskell example=pattern-namespace variant=after staging-options="-Werror=pattern-namespace-specifier" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE PatternSynonyms #-}

module Main (main) where

import Prelude (IO, print)
import Shapes (data Unit)

main :: IO ()
main = print Unit
```

The synonym's definition matches the literal `1`, so `Shapes` imports
`fromInteger` and `(==)` (see "Syntax uses the names in scope" above).

### Staging with GHC

GHC's `-Werror=pattern-namespace-specifier` makes its warning about the
keyword an error. The code differs, `GHC-68383` where the fork reports a
parse error, but the rewrite is the same: GHC accepts `data` under the
option, as the *after* variant's caption shows.

## Level imports

Under ExplicitLevelImports, a module that uses Template Haskell says at each
import whether the names serve in a splice (`import splice Gen`) or in a
quotation (`import quote Gen`). ghc-condensed deletes the extension and both
modifiers. An imported name may be used at any level, as in GHC without the
extension.

```{.haskell example=level-import variant=before ghc=ok staging-options="-XNoExplicitLevelImports" ghc-staged=ok fork=fail:GHC-46537 run=yes}
{-# LANGUAGE TemplateHaskell #-}
module Gen (answer) where

import Language.Haskell.TH (Exp, Q)
import Prelude ((+))

answer :: Q Exp
answer = [| 40 + 2 |]
```

```{.haskell example=level-import variant=before ghc=ok staging-options="-XNoExplicitLevelImports" ghc-staged=ok fork=fail:GHC-46537 run=yes}
{-# LANGUAGE ExplicitLevelImports, TemplateHaskell #-}
module Main (main) where

import splice Gen (answer)
import Prelude (IO, Int, fromInteger, print)

main :: IO ()
main = print ($(answer) :: Int)
```

Without the pragma, the modifier is a parse error in both compilers.

```{.haskell example=level-import variant=halfway staging-options="-XNoExplicitLevelImports" ghc-staged=fail:GHC-58481 fork=fail:GHC-58481}
{-# LANGUAGE TemplateHaskell #-}
module Gen (answer) where

import Language.Haskell.TH (Exp, Q)
import Prelude ((+))

answer :: Q Exp
answer = [| 40 + 2 |]
```

```{.haskell example=level-import variant=halfway staging-options="-XNoExplicitLevelImports" ghc-staged=fail:GHC-58481 fork=fail:GHC-58481}
{-# LANGUAGE TemplateHaskell #-}
module Main (main) where

import splice Gen (answer)
import Prelude (IO, Int, fromInteger, print)

main :: IO ()
main = print ($(answer) :: Int)
```

The rewrite deletes the modifier. When a module imports the same names both
ways, one import is enough, and the second must go, since it is redundant
([A name imported twice](#a-name-imported-twice)).

```{.haskell example=level-import variant=after staging-options="-XNoExplicitLevelImports" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE TemplateHaskell #-}
module Gen (answer) where

import Language.Haskell.TH (Exp, Q)
import Prelude ((+))

answer :: Q Exp
answer = [| 40 + 2 |]
```

```{.haskell example=level-import variant=after staging-options="-XNoExplicitLevelImports" ghc-staged=ok fork=ok run=yes}
{-# LANGUAGE TemplateHaskell #-}
module Main (main) where

import Gen (answer)
import Prelude (IO, Int, fromInteger, print)

main :: IO ()
main = print ($(answer) :: Int)
```

ImplicitStagePersistence is the other half of the same design: it lets a
name be used at any level, and ExplicitLevelImports turned it off.
ghc-condensed has it on for good, so a pragma that names
`NoImplicitStagePersistence` is deleted, and nothing else changes.

### Staging with GHC

ExplicitLevelImports is in no edition, so deleting the pragma makes GHC
reject the modifiers with the fork's code, `GHC-58481`.
`-XNoExplicitLevelImports` serves against an `-X` option of a build tool,
and `-XImplicitStagePersistence` against one that turned that extension off.
