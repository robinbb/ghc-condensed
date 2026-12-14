module Main where

import Prelude (fromInteger, maybe, error)

import Data.Eq (Eq((==)))
import System.IO (print)
import Prelude (Num((-)))

import Control.Exception
import Control.Monad
import Data.List (sort)
import System.Mem
import qualified Data.List.NonEmpty as NE

main = do
  let
    testAlloc n = do
      let start = 999999
      setAllocationCounter start
      _ <- evaluate (maybe (error "last: empty list") NE.last (NE.nonEmpty [1..n]))
      c <- getAllocationCounter
      -- print (start - c)
      return (start - c)
  results <- forM [1..1000] testAlloc
  print (sort results == results)
    -- results better be in ascending order
