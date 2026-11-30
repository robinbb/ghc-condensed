-- !!! ds029: pattern binding with guards (dubious but valid)
--

module ShouldCompile where

import Prelude (fromInteger)

import Data.Bool (Bool(True))
import Data.Ord (Ord((<), (>)))

f x = y
    where (y,z) | y < z     = (0,1)
                | y > z     = (1,2)
                | True      = (2,3)
