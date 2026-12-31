---
title: Library changes
summary: >-
  The partial list functions head, tail, init and last are gone from the
  Prelude and Data.List; a use is rewritten with Data.List.NonEmpty, with
  a pattern match, or with drop. Files are opened close-on-exec, so a child
  process no longer inherits them. A script that runghc runs has its output
  buffered, as a compiled program has. The default build is linked against
  musl, so it has no shared Haskell libraries, and some encodings differ.
flags:
  - -Wx-partial
codes:
  - GHC-61689
  - GHC-88464
  - GHC-49917
  - GHC-88719
---

Most of the fork's changes are to the language, but a few are to the
libraries that it ships, one is to `runghc`, and one to the C library
beneath them all. This chapter treats those.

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

### In a pipeline

In `map head . group . sort`, no test stands beside `head`: an earlier stage
of the pipeline is the reason that no list is empty. Where that stage has a
version in `Data.List.NonEmpty`, the version says so in its type, and
`NE.head` needs no error. `NE.group` and `NE.groupBy` are such versions.

```{.haskell example=head-of-groups variant=before ghc=ok staging-options="-Werror=x-partial" ghc-staged=fail:GHC-63394 fork=fail:GHC-61689 run=yes}
module Main (main) where

import Data.List (group, sort)
import Prelude (IO, String, head, map, putStrLn, (.))

letters :: String -> String
letters = map head . group . sort

main :: IO ()
main = putStrLn (letters "mississippi")
```

```{.haskell example=head-of-groups variant=after staging-options="-Werror=x-partial" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.List (sort)
import qualified Data.List.NonEmpty as NE
import Prelude (IO, String, map, putStrLn, (.))

letters :: String -> String
letters = map NE.head . NE.group . sort

main :: IO ()
main = putStrLn (letters "mississippi")
```

Where the earlier stage is a test, such as `takeWhile (not . null)`,
`mapMaybe listToMaybe` does the work of `map head`. It takes the first
element of each list that has one.

```{.haskell example=head-after-filter variant=before ghc=ok staging-options="-Werror=x-partial" ghc-staged=fail:GHC-63394 fork=fail:GHC-61689 run=yes}
module Main (main) where

import Prelude
  ( IO, Int, drop, fromInteger, head, iterate, map, not, null, print
  , takeWhile, (.)
  )

everyNth :: Int -> [a] -> [a]
everyNth n = map head . takeWhile (not . null) . iterate (drop n)

main :: IO ()
main = print (everyNth 3 [1, 2, 3, 4, 5, 6, 7 :: Int])
```

```{.haskell example=head-after-filter variant=after staging-options="-Werror=x-partial" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.Maybe (listToMaybe, mapMaybe)
import Prelude
  ( IO, Int, drop, fromInteger, iterate, not, null, print, takeWhile, (.)
  )

everyNth :: Int -> [a] -> [a]
everyNth n =
  mapMaybe listToMaybe . takeWhile (not . null) . iterate (drop n)

main :: IO ()
main = print (everyNth 3 [1, 2, 3, 4, 5, 6, 7 :: Int])
```

Two things need care:

- **Keep the test.** `mapMaybe listToMaybe` passes over empty lists, so
  `takeWhile (not . null)` can look superfluous. Here it is what ends the
  list: `iterate` never stops, and without the test the program does not
  either. A `filter (not . null)` in its place can go.
- **Be sure that there is a test.** `map head` fails on an empty list, and
  `mapMaybe listToMaybe` leaves it out, so the result is shorter and no
  compiler reports the difference. If an empty list can arrive and must
  fail, map the function with the written-out error instead.

```{.haskell .hidden example=empty-list-in-pipeline fork=ok run=yes}
module Main (main) where

import Control.Exception (ErrorCall, displayException, handle)
import qualified Data.List.NonEmpty as NE
import Data.Maybe (listToMaybe, mapMaybe)
import Prelude
  ( IO, Int, error, filter, fromInteger, map, maybe, not, null, print
  , putStrLn, sum, (.), (>>)
  )

lists :: [[Int]]
lists = [[1, 2], [], [3]]

headOf :: [a] -> a
headOf = maybe (error "Prelude.head: empty list") NE.head . NE.nonEmpty

main :: IO ()
main = do
  print (mapMaybe listToMaybe lists)
  print (mapMaybe listToMaybe (filter (not . null) lists))
  handle (\e -> putStrLn (displayException (e :: ErrorCall)))
    (print (sum (map headOf lists)))
```

```{.haskell .hidden example=empty-list-in-pipeline variant=expected fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn, (>>))

main :: IO ()
main = do
  putStrLn "[1,3]"
  putStrLn "[1,3]"
  putStrLn "Prelude.head: empty list"
```

### In a loop

A loop that tests a list and then takes its `head` and `tail` is a `case` on
the list. If the loop also takes the `head` of a list that it builds, which
is never empty because of the value that it starts from, give that list the
type `NonEmpty`. The type then holds what only the caller knew, and neither
list needs an error.

```{.haskell example=head-in-loop variant=before ghc=ok staging-options="-Werror=x-partial" ghc-staged=fail:GHC-63394 fork=fail:GHC-61689 run=yes}
module Main (main) where

import Prelude (IO, Int, fromInteger, head, null, print, tail, (+))

-- | The running sums, the last one first. The second list is not empty.
sums :: [Int] -> [Int] -> [Int]
sums xs done =
  if null xs
    then done
    else sums (tail xs) ((head xs + head done) : done)

main :: IO ()
main = print (sums [1, 2, 3] [0])
```

```{.haskell example=head-in-loop variant=after staging-options="-Werror=x-partial" ghc-staged=ok fork=ok run=yes}
module Main (main) where

import Data.List.NonEmpty (NonEmpty ((:|)), (<|))
import qualified Data.List.NonEmpty as NE
import Prelude (IO, Int, fromInteger, print, (+))

-- | The running sums, the last one first.
sums :: [Int] -> NonEmpty Int -> NonEmpty Int
sums xs done = case xs of
  [] -> done
  x : rest -> sums rest ((x + NE.head done) <| done)

main :: IO ()
main = print (NE.toList (sums [1, 2, 3] (0 :| [])))
```

If other modules call the loop, its type may have to stay. Keep a function
of the old name and type, which converts the list once with `NE.nonEmpty`
and calls the new loop. The case of an empty list is then handled in that
one place. The original failed there only if the first list had an element:
`sums [] []` was the empty list.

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

## `runghc` buffers a script's output

A compiled program writes its standard output to a file or a pipe in
blocks, and to a terminal in lines. A script that GHC's `runghc` runs does
not: each character is written at once. ghc-condensed's `runghc` gives a
script the buffering of a compiled program, and so does its `ghc -e`. The
prompt of GHCi is as it was, without buffering.

No compiler reports this change, and most scripts behave as before, since
the output is written when a script ends, by an exception or `exitWith` too.
A script that starts other programs can show it, because their output does
not wait for the script's:

```{.haskell example=script-buffering variant=before ghc=ok fork=ok}
module Main (main) where

import Prelude (IO, putStrLn, (>>))
import System.Process (callCommand)

main :: IO ()
main = do
  putStrLn "The files:"
  callCommand "echo a.txt b.txt"
```

Under GHC's `runghc`, the title comes first. Under ghc-condensed's, if the
output goes to a file or a pipe, as in a build's log, the title comes last.
The rewrite sets the buffering at the start of the script. `hFlush stdout`
before each `callCommand` does as well.

```{.haskell example=script-buffering variant=after fork=ok run=runghc}
module Main (main) where

import Prelude (IO, putStrLn, (>>))
import System.IO (BufferMode (LineBuffering), hSetBuffering, stdout)
import System.Process (callCommand)

main :: IO ()
main = do
  hSetBuffering stdout LineBuffering
  putStrLn "The files:"
  callCommand "echo a.txt b.txt"
```

```{.haskell .hidden example=script-buffering variant=expected fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn, (>>))

main :: IO ()
main = putStrLn "The files:" >> putStrLn "a.txt b.txt"
```

```{.haskell .hidden example=script-buffering-kept fork=ok run=runghc}
module Main (main) where

import Prelude (IO, putStrLn, (>>))
import System.Process (callCommand)

main :: IO ()
main = do
  putStrLn "The files:"
  callCommand "echo a.txt b.txt"
```

```{.haskell .hidden example=script-buffering-kept variant=expected fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn, (>>))

main :: IO ()
main = putStrLn "a.txt b.txt" >> putStrLn "The files:"
```

A script needs the same care in these places:

- **A question at a terminal.** After `putStr "Name? "`, which does not end
  the line, `getLine` waits before the question appears. Write
  `hFlush stdout` between them.
- **An end that writes nothing out**: `exitImmediately`, or a signal that
  kills the script. What is still in the buffer is lost.
- **Standard error**, which has no buffer. In a log that takes both, its
  lines come before output that was written earlier.
- **A reader that waits**, such as a program at the other end of a pipe. It
  sees nothing until a block is full or the script ends.

```{.haskell .hidden example=script-exit-immediately fork=ok run=runghc}
module Main (main) where

import Prelude (IO, putStrLn, (>>))
import System.Exit (ExitCode (ExitSuccess))
import System.IO (hFlush, stdout)
import System.Posix.Process (exitImmediately)

main :: IO ()
main = do
  putStrLn "flushed"
  hFlush stdout
  putStrLn "lost"
  exitImmediately ExitSuccess
```

```{.haskell .hidden example=script-exit-immediately variant=expected fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "flushed"
```

To find such scripts before a port, search the package for `runghc`,
`runhaskell` and `ghc -e`: in the first lines of scripts, in Makefiles and
in the files of a continuous integration service. A program that also runs
compiled has met the buffering there already.

### Staging with GHC

No GHC option stages this change. Compile the script with GHC and run the
program to see the behaviour that `runghc` has in the fork. The rewrites do
no harm under GHC, so they can be made before the port.

## The C library is musl

GHC on Linux is usually linked against glibc, and so are its programs. Since
2026-12-31, ghc-condensed's default build is linked against another C
library, musl, and is itself a static program. The differences below come
from that build. The fork can still be built against glibc, as its
`README.md` says, and then has none of them.

### No shared Haskell libraries

The default build comes without the shared form of its libraries, so nothing
can be compiled with `-dynamic`, as this program is:

```{.haskell example=dynamic-linking variant=before ghc=ok ghc-options="-dynamic" fork=fail:GHC-49917,GHC-88719}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "hello"
```

The messages speak of a package that is not installed properly, but nothing
is missing that could be installed. The rewrite is to leave out `-dynamic`;
the program itself does not change:

```{.haskell example=dynamic-linking variant=after fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "hello"
```

In a package built with cabal-install, delete `executable-dynamic: True`
from the project file and `--enable-executable-dynamic` from scripts.
`--enable-shared` does no harm: cabal-install builds the library in its
static form alone. A `foreign-library` stanza of the type `native-shared`
cannot be built, so a package whose purpose is such a library needs the
glibc build.

A program links to musl's own shared library unless `-fully-static` (with
cabal-install, `--enable-executable-static`) puts everything into the
program. A fully static program cannot open a shared library while it runs:
`dlopen` fails. A C library that a package names in `extra-libraries` has to
be one that was built for musl.

### A character that the encoding lacks

base has encodings of its own for ASCII, ISO-8859-1 and the UTF encodings
that `System.IO` exports. For any other character set, `mkTextEncoding` uses
the C library's `iconv`. Where the set lacks a character of the text,
glibc's `iconv` reports an error, which base raises as an exception. musl's
writes an asterisk instead, and base takes that for success. So this program
fails when it is built by GHC, and when it is built by the fork writes
`caf*`:

```{.haskell example=missing-character variant=before ghc=ok fork=ok}
module Main (main) where

import Prelude (IO, String, (>>), (>>=))
import System.IO
  ( IOMode (WriteMode), hPutStr, hSetEncoding, mkTextEncoding, withFile
  )

text :: String
text = "café"

main :: IO ()
main = do
  koi8 <- mkTextEncoding "KOI8-R"
  withFile "menu.txt" WriteMode
    (\h -> hSetEncoding h koi8 >> hPutStr h text)
```

No compiler reports this, and the text is lost without a message. Where the
characters are not known to be in the set, convert the text and read it back
before it is written:

```{.haskell example=missing-character variant=after fork=ok run=yes}
module Main (main) where

import GHC.Foreign (peekCStringLen, withCStringLen)
import Prelude (IO, String, putStrLn, (==), (>>), (>>=))
import System.IO
  ( IOMode (WriteMode), hPutStr, hSetEncoding, mkTextEncoding, withFile
  )

text :: String
text = "café"

main :: IO ()
main = do
  koi8 <- mkTextEncoding "KOI8-R"
  converted <- withCStringLen koi8 text (peekCStringLen koi8)
  if converted == text
    then withFile "menu.txt" WriteMode
      (\h -> hSetEncoding h koi8 >> hPutStr h text)
    else putStrLn "KOI8-R lacks a character of the text"
```

```{.haskell .hidden example=missing-character variant=expected fork=ok run=yes}
module Main (main) where

import Prelude (IO, putStrLn)

main :: IO ()
main = putStrLn "KOI8-R lacks a character of the text"
```

```{.haskell .hidden example=missing-character-written variant=main fork=ok run=yes}
module Main (main) where

import Control.Exception (IOException, try)
import Prelude
import System.IO
  ( IOMode (ReadMode, WriteMode), hGetLine, hPutStr, hSetEncoding, latin1
  , mkTextEncoding, withFile
  )

probe :: String -> String -> IO ()
probe name text = do
  opened <- try (mkTextEncoding name)
  case opened of
    Left e -> const (putStrLn (name ++ ": unknown")) (e :: IOException)
    Right encoding -> do
      written <- try
        (withFile "t.txt" WriteMode
          (\h -> hSetEncoding h encoding >> hPutStr h text))
      case written of
        Left e -> const (putStrLn (name ++ ": exception")) (e :: IOException)
        Right () -> do
          line <- withFile "t.txt" ReadMode
            (\h -> hSetEncoding h latin1 >> hGetLine h)
          putStrLn (name ++ ": " ++ show line)

main :: IO ()
main = do
  probe "KOI8-R" "caf\233"
  probe "CP1252" "\1084"
  probe "ASCII" "caf\233"
  probe "ISO-8859-1" "\1084"
  mapM_ (`probe` "x") ["UTF-7", "GB18030", "CP936", "BIG5", "IBM850"]
```

```{.haskell .hidden example=missing-character-written variant=expected fork=ok run=yes}
module Main (main) where

import Prelude (IO, mapM_, putStrLn)

main :: IO ()
main = mapM_ putStrLn
  [ "KOI8-R: \"caf*\""
  , "CP1252: \"*\""
  , "ASCII: exception"
  , "ISO-8859-1: exception"
  , "UTF-7: unknown"
  , "GB18030: unknown"
  , "CP936: unknown"
  , "BIG5: unknown"
  , "IBM850: unknown"
  ]
```

musl also knows fewer character sets. `mkTextEncoding` raises an exception
for `UTF-7`, `GB18030`, `CP936`, `BIG5` and `IBM850`, among others, all of
which glibc has. A program that needs one takes it from a package with
tables of its own.

### The encoding without a locale

A program that sets no encoding uses that of the locale. With `LANG` and its
relatives unset, as in many containers and services, glibc's answer is
ASCII, and the output of `é` raises an exception; musl's is UTF-8, and the
letter is written. With `LANG=C` both say ASCII. musl knows no other
encoding of a locale than these two, so a locale such as
`en_US.ISO-8859-1` means UTF-8 as well.

```{.haskell .hidden example=encoding-without-locale variant=main fork=ok run=yes}
module Main (main) where

import GHC.IO.Encoding (getLocaleEncoding)
import Prelude
import System.Environment (getArgs, getExecutablePath)
import System.Process
  ( CreateProcess (env), proc, readCreateProcess
  )

main :: IO ()
main = getArgs >>= \args -> case args of
  [] -> do
    probe "unset" []
    probe "C" [("LANG", "C")]
    probe "Latin-1" [("LANG", "en_US.ISO-8859-1")]
    probe "UTF-8" [("LANG", "en_US.UTF-8")]
  _ -> getLocaleEncoding >>= print

probe :: String -> [(String, String)] -> IO ()
probe name variables = do
  self <- getExecutablePath
  answer <- readCreateProcess
    ((proc self ["child"]) { env = Just variables }) ""
  putStr (name ++ ": " ++ answer)
```

```{.haskell .hidden example=encoding-without-locale variant=expected fork=ok run=yes}
module Main (main) where

import Prelude (IO, mapM_, putStrLn)

main :: IO ()
main = mapM_ putStrLn
  [ "unset: UTF-8"
  , "C: ASCII"
  , "Latin-1: UTF-8"
  , "UTF-8: UTF-8"
  ]
```

A program whose files or output must have one encoding, wherever it runs,
says so with `hSetEncoding`, or with `setLocaleEncoding` at its start.

To find the places that these two parts concern, search for
`mkTextEncoding` and `setLocaleEncoding`, and for a locale that a script, a
service or a container's description sets.

### Staging with GHC

No GHC option stages these changes, as they come from the C library and not
from the compiler. The rewrites work under GHC too, where the conversion in
the second one raises the exception itself, so they can be made before the
port.
