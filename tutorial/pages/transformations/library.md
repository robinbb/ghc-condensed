---
title: Library changes
summary: >-
  The partial list functions head, tail, init and last are gone from the
  Prelude and Data.List; a use is rewritten with Data.List.NonEmpty, with
  a pattern match, or with drop. Files are opened close-on-exec, so a child
  process no longer inherits them.
flags:
  - -Wx-partial
codes:
  - GHC-61689
  - GHC-88464
---

Most of the fork's changes are to the compiler, but a few are to the
libraries that it ships. This chapter treats those.

## `head`, `tail`, `init` and `last`

GHC's Prelude and `Data.List` export `head`, `tail`, `init` and `last`,
which fail at run time on an empty list; GHC warns about uses of all four
under the `x-partial` warning category. ghc-condensed's libraries do not
define the four functions at all: they are absent from `Prelude`,
`Data.List`, `GHC.List` and `GHC.OldList`. An import item that names one is
an error, `GHC-61689` (the module does not export it), and a use under a
whole import is a name not in scope, `GHC-88464`. The functions of the same
names in `Data.List.NonEmpty`, `Data.Text`, `Data.ByteString` and other
libraries are unaffected.

```{.haskell example=head-of-list variant=before ghc=ok staging-options="-Werror=x-partial" ghc-staged=fail:GHC-63394 fork=fail:GHC-61689 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, head, print)

main :: IO ()
main = print (head [1, 2, 3 :: Int])
```

The general rewrite goes through `Data.List.NonEmpty`, whose `head`,
`tail`, `init` and `last` take a list that cannot be empty.
`NE.nonEmpty` returns `Nothing` for an empty list, and `maybe` turns that
case into the error that the old function raised, written out.

```{.haskell example=head-of-list variant=after staging-options="-Werror=x-partial" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import qualified Data.List.NonEmpty as NE
import Prelude (IO, Int, error, fromInteger, maybe, print)

main :: IO ()
main = print (firstOf [1, 2, 3 :: Int])
  where
    firstOf xs =
      maybe (error "Prelude.head: empty list") NE.head (NE.nonEmpty xs)
```

The same shape serves the other three: `NE.tail`, `NE.init` and
`NE.last`, each with its own message.

### The same message on an empty list

All four functions raised an `ErrorCall` whose text names the function in
the Prelude, wherever it was imported from. A program that shows the text
keeps its output when the rewrite's `error` call has the same one. The call
stack is no part of that text, in `show` or in `displayException`; only the
report of an exception that nothing catches prints it, and there it names
the place of the new `error` call.

```{.haskell example=empty-list-message variant=before ghc=ok staging-options="-Werror=x-partial" ghc-staged=fail:GHC-63394 fork=fail:GHC-61689 run=yes}
module Main (main) where

import Control.Exception (ErrorCall, displayException, handle)
import Prelude
  ( IO, Int, head, init, last, length, print, putStrLn, tail, (>>)
  )

attempt :: Int -> IO ()
attempt n =
  handle (\e -> putStrLn (displayException (e :: ErrorCall))) (print n)

none :: [Int]
none = []

main :: IO ()
main = do
  attempt (head none)
  attempt (length (tail none))
  attempt (length (init none))
  attempt (last none)
```

```{.haskell example=empty-list-message variant=after staging-options="-Werror=x-partial" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Control.Exception (ErrorCall, displayException, handle)
import qualified Data.List.NonEmpty as NE
import Prelude
  ( IO, Int, String, error, length, maybe, print, putStrLn, (++), (>>)
  )

attempt :: Int -> IO ()
attempt n =
  handle (\e -> putStrLn (displayException (e :: ErrorCall))) (print n)

none :: [Int]
none = []

partial :: String -> (NE.NonEmpty a -> b) -> [a] -> b
partial name f xs =
  maybe (error ("Prelude." ++ name ++ ": empty list")) f (NE.nonEmpty xs)

main :: IO ()
main = do
  attempt (partial "head" NE.head none)
  attempt (length (partial "tail" NE.tail none))
  attempt (length (partial "init" NE.init none))
  attempt (partial "last" NE.last none)
```

### When the code already knows that the list is not empty

A use often sits where the code has just tested the list. A pattern
match states the test and the access at once, and needs no error at all.

```{.haskell example=head-by-pattern variant=before ghc=ok staging-options="-Werror=x-partial" ghc-staged=fail:GHC-63394 fork=fail:GHC-61689 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, head, null, print)

firstOr :: Int -> [Int] -> Int
firstOr d xs = if null xs then d else head xs

main :: IO ()
main = print (firstOr 0 [7, 8])
```

```{.haskell example=head-by-pattern variant=after staging-options="-Werror=x-partial" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print)

firstOr :: Int -> [Int] -> Int
firstOr d xs = case xs of
  x : _ -> x
  [] -> d

main :: IO ()
main = print (firstOr 0 [7, 8])
```

A pattern reaches only the front of a list. For `last` and `init` after
such a test, a `case` on `NE.nonEmpty` makes the test and gives the
non-empty list to `NE.last` or `NE.init`.

```{.haskell example=last-after-test variant=before ghc=ok staging-options="-Werror=x-partial" ghc-staged=fail:GHC-63394 fork=fail:GHC-61689 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, last, null, print)

lastOr :: Int -> [Int] -> Int
lastOr d xs = if null xs then d else last xs

main :: IO ()
main = print (lastOr 0 [7, 8])
```

```{.haskell example=last-after-test variant=after staging-options="-Werror=x-partial" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import qualified Data.List.NonEmpty as NE
import Prelude (IO, Int, Maybe (Just, Nothing), fromInteger, print)

lastOr :: Int -> [Int] -> Int
lastOr d xs = case NE.nonEmpty xs of
  Just ys -> NE.last ys
  Nothing -> d

main :: IO ()
main = print (lastOr 0 [7, 8])
```

### Several of the functions on one list

Code that takes a delimited text apart often tests `head`, then drops both
ends with `init (tail w)`. A pattern does the work of `head` and `tail`
together, and only `init`, which looks at the far end, needs `NE.init`.

```{.haskell example=unquote variant=before ghc=ok staging-options="-Werror=x-partial" ghc-staged=fail:GHC-63394 fork=fail:GHC-61689 run=yes}
module Main (main) where

import Control.Exception (ErrorCall, displayException, handle)
import Prelude
  ( Either (Left, Right), IO, String, head, init, mapM_, putStr, putStrLn
  , tail, (==), (>>)
  )

unquote :: String -> Either String String
unquote w =
  if head w == '"' then Right (init (tail w)) else Left "not a string"

report :: String -> IO ()
report w =
  handle (\e -> putStrLn (displayException (e :: ErrorCall)))
    (case unquote w of
      Left message -> putStrLn message
      Right text -> do
        putStr "a string: "
        putStrLn text)

main :: IO ()
main = mapM_ report ["\"abc\"", "abc", "", "\""]
```

```{.haskell example=unquote variant=after staging-options="-Werror=x-partial" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Control.Exception (ErrorCall, displayException, handle)
import qualified Data.List.NonEmpty as NE
import Prelude
  ( Either (Left, Right), IO, String, error, mapM_, maybe, putStr, putStrLn
  , (>>)
  )

unquote :: String -> Either String String
unquote w = case w of
  '"' : rest ->
    Right
      (maybe (error "Prelude.init: empty list") NE.init (NE.nonEmpty rest))
  _ : _ -> Left "not a string"
  [] -> error "Prelude.head: empty list"

report :: String -> IO ()
report w =
  handle (\e -> putStrLn (displayException (e :: ErrorCall)))
    (case unquote w of
      Left message -> putStrLn message
      Right text -> do
        putStr "a string: "
        putStrLn text)

main :: IO ()
main = mapM_ report ["\"abc\"", "abc", "", "\""]
```

Two inputs decide whether such a rewrite keeps what the program did:

- **The empty list.** `head w` failed on it, so it has an alternative of
  its own. A single `_ -> Left "not a string"` for both remaining cases
  also compiles, but it turns that failure into an ordinary `Left`, and no
  compiler reports the difference. Merge the two alternatives only where
  the list cannot be empty, as when it comes from a lexer that never
  returns an empty token.
- **The list with one element**, here a lone quotation mark. `tail` gives
  an empty list and `init` fails on it, but only when something uses the
  text: `unquote` itself returns a `Right`. The rewrite keeps this,
  because its `error` call is inside the `Right`. A `case` on
  `NE.nonEmpty rest` outside the `Right` would fail earlier.

### `drop 1` for `tail`

`drop 1` is total: on an empty list it returns the empty list, where
`tail` failed. It is the rewrite of a `tail` whose list cannot be empty,
or whose program is better served by an empty result than by an error.
Elsewhere it changes what the program does, and the `NE.tail` form keeps
the failure.

```{.haskell example=tail-by-drop variant=before ghc=ok staging-options="-Werror=x-partial" ghc-staged=fail:GHC-63394 fork=fail:GHC-61689 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, print, tail)

main :: IO ()
main = print (tail [1, 2, 3 :: Int])
```

```{.haskell example=tail-by-drop variant=after staging-options="-Werror=x-partial" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Prelude (IO, Int, drop, fromInteger, print)

main :: IO ()
main = print (drop 1 [1, 2, 3 :: Int])
```

### Staging with GHC

GHC's `-Werror=x-partial` makes its warning about these four functions an
error, `GHC-63394`. GHC reports each use, where the fork reports the import
item that names the function (`GHC-61689`), or, under a whole import of the
Prelude, the use itself as a name not in scope (`GHC-88464`). The rewrites
are the same, and GHC accepts each *after* variant under the option.

## A file is closed in a child process

On POSIX systems, when a program built by GHC starts another program, the
child inherits the descriptors of the files that `openFile` has open. In
ghc-condensed it does not: `openFile` and its relatives in base and file-io,
and `hDuplicate` and `hDuplicateTo`, set the descriptor's close-on-exec
flag, as base has long done on Windows. A child therefore no longer keeps
open a file that it knows nothing about, which could make a script that its
parent had just written fail to start with "Text file busy". Descriptors 0,
1 and 2, the standard streams, are still inherited.

No compiler reports this change. It breaks a program that passes a file to
a child by the descriptor's number:

```{.haskell example=descriptor-by-number variant=before ghc=ok fork=ok}
module Main (main) where

import Prelude (IO, show, writeFile, (++), (>>), (>>=))
import System.IO (IOMode (ReadMode), openFile)
import System.Posix.IO (closeFd, handleToFd)
import System.Process (callProcess)

main :: IO ()
main = do
  writeFile "greeting.txt" "hello from the parent\n"
  fd <- openFile "greeting.txt" ReadMode >>= handleToFd
  callProcess "cat" ["/dev/fd/" ++ show fd]
  closeFd fd
```

Both compilers accept it. Built by GHC, it prints the file; built by
ghc-condensed, it fails when it runs, because `cat` finds no such
descriptor. The rewrite clears the flag with `setFdOption`, from the unix
package, before it starts the child:

```{.haskell example=descriptor-by-number variant=after fork=ok run=yes}
module Main (main) where

import Prelude (Bool (False), IO, show, writeFile, (++), (>>), (>>=))
import System.IO (IOMode (ReadMode), openFile)
import System.Posix.IO
  ( FdOption (CloseOnExec), closeFd, handleToFd, setFdOption
  )
import System.Process (callProcess)

main :: IO ()
main = do
  writeFile "greeting.txt" "hello from the parent\n"
  fd <- openFile "greeting.txt" ReadMode >>= handleToFd
  setFdOption fd CloseOnExec False
  callProcess "cat" ["/dev/fd/" ++ show fd]
  closeFd fd
```

```{.haskell .hidden example=descriptor-by-number variant=expected fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "hello from the parent"
```

Every program that starts after the flag is cleared inherits the
descriptor, whichever thread starts it, so clear the flag just before the
child starts and close the descriptor soon after.

The change concerns only the files that base and file-io open. The
functions of unix that make a descriptor (`openFd`, `dup`, `createPipe`)
and the pipes of process's `createPipe` and `createPipeFd` are as they
were, and a child inherits their descriptors:

| The descriptor comes from                      | A child of ghc-condensed's program |
| ---------------------------------------------- | ---------------------------------- |
| `openFile`, `openTempFile`                     | does not inherit it                |
| `System.File.OsPath.openFile` (file-io)        | does not inherit it                |
| `hDuplicate`                                   | does not inherit it                |
| `openFd`, `dup`, `createPipe` (unix)           | inherits it                        |
| `createPipe`, `createPipeFd` (process)         | inherits it                        |

```{.haskell .hidden example=descriptors-inherited variant=main fork=ok run=yes}
module Main (main) where

import GHC.IO.Handle (hDuplicate)
import Prelude
import System.File.OsPath qualified as OsPath
import System.IO (IOMode (ReadMode), openFile, openTempFile)
import System.OsPath (encodeUtf)
import System.Posix.IO
  ( OpenMode (ReadOnly), createPipe, defaultFileFlags, dup, handleToFd
  , openFd
  )
import System.Process (readProcess)
import System.Process qualified as Process

probe :: Show fd => String -> fd -> IO ()
probe what fd = do
  answer <- readProcess "sh" ["-c", script] ""
  putStr (what ++ ": " ++ answer)
  where
    script = "test -e /dev/fd/" ++ show fd
      ++ " && echo inherited || echo closed"

main :: IO ()
main = do
  writeFile "f.txt" "x\n"
  openFile "f.txt" ReadMode >>= handleToFd >>= probe "openFile"
  openTempFile "." "t.txt" >>= handleToFd . snd >>= probe "openTempFile"
  path <- encodeUtf "f.txt"
  OsPath.openFile path ReadMode >>= handleToFd >>= probe "file-io"
  openFile "f.txt" ReadMode >>= hDuplicate >>= handleToFd
    >>= probe "hDuplicate"
  fd <- openFd "f.txt" ReadOnly defaultFileFlags
  probe "openFd" fd
  dup fd >>= probe "dup"
  createPipe >>= probe "createPipe" . fst
  Process.createPipe >>= handleToFd . fst >>= probe "process createPipe"
  Process.createPipeFd >>= probe "process createPipeFd" . fst
```

```{.haskell .hidden example=descriptors-inherited variant=expected fork=ok run=yes}
module Main (main) where

import Prelude (IO, mapM_, putStrLn)

main :: IO ()
main = mapM_ putStrLn
  [ "openFile: closed"
  , "openTempFile: closed"
  , "file-io: closed"
  , "hDuplicate: closed"
  , "openFd: inherited"
  , "dup: inherited"
  , "createPipe: inherited"
  , "process createPipe: inherited"
  , "process createPipeFd: inherited"
  ]
```

To find such code before a port, search for `handleToFd`, `fdFD`,
`/dev/fd/`, `/proc/self/fd/` and options that take a descriptor's number,
such as gpg's `--passphrase-fd`. Look also for a child that is meant to
keep a file open, or a lock on it, after its parent has closed it.

### Staging with GHC

No GHC option stages this change. The rewrite does the same under GHC,
where the flag is clear already, so it can be made before the port.
