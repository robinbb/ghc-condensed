
module Main where

import Prelude (fromInteger)

import Data.Int (Int)
import System.IO (print)
import Prelude (error, seq)

data T1         -- No constructors
data T2 = T2 !T1 Int

main = T2 (error "OK") 1 `seq` print 1

-- We should hit the (error "OK") case
