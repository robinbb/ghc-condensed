module T25109 where

import Prelude (fromInteger)

import Data.Int (Int)
import System.IO (IO, print)

data R = R { fld :: Int }

foo :: R -> IO ()
foo r = case fld r of
  !i -> print i

main :: IO ()
main = foo (R 1)
