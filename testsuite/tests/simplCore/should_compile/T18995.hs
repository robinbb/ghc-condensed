module T18995 where

import Data.Bool (Bool(True))
import System.IO (IO, print)

import GHC.Magic ( noinline )

foo :: IO ()
foo = (noinline print) True
