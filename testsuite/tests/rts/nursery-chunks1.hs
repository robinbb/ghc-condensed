-- Test for a bug that provoked the following assertion failure:
-- nursery-chunks1: internal error: ASSERTION FAILED: file rts/sm/Sanity.c, line 903
module Main (main) where

import Prelude (fromInteger)

import Data.List (sum)
import Data.Function (($))
import Data.Functor ((<$>))
import Data.Ord (Ord((>)))
import Text.Read (read)
import Prelude (Integer, fromIntegral)

import Control.Monad
import System.Environment
import GHC.Conc

main = do
  [n,m] <- fmap read <$> getArgs
  forM_ [1..n] $ \n' ->
    when (sum [1.. m::Integer] > 0) $ setNumCapabilities (fromIntegral n')
