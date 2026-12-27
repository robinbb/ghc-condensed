module Main where

import Prelude (fromInteger)
import Prelude (error)

import Data.Eq (Eq((==)))
import Data.Ord (Ord((>)))
import Data.Int (Int)
import System.IO (IO)
import Prelude (Num((-)))

import Control.Monad
import Control.Monad.Trans.State

solve :: Int -> StateT () [] ()
solve 0 = mzero
solve carry | carry > 0 =
  do guard (0 == carry)
     solve (carry - 1)
solve _ = error "solve: unexpected argument"

main :: IO ()
main = return ()
