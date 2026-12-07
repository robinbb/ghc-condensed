-- tickled a bug in stack squeezing in 6.8.2.  unsafePerformIO calls
-- noDuplicate#, which marks the update frames on the stack, and was
-- preventing subsequent update frames from being collapsed with the
-- marked frame.

module Main where

import Prelude (fromInteger)
import Prelude (error)

import Data.List (replicate)
import Data.Maybe (Maybe(Just))
import Data.Bool (Bool(True))
import Control.Monad (Monad(return))
import System.IO (print)

import System.IO.Unsafe

main = print (sim (replicate 100000 ()))

sim []     = True
sim (_:xs) = badStack (sim xs)

goodStack x = fromJust (Just x)          --no stack overflow
badStack  x = unsafePerformIO (return x) --stack overflow

fromJust (Just x) = x
fromJust _ = error "fromJust: unexpected argument"
