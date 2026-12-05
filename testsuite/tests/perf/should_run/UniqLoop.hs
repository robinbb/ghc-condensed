{-# LANGUAGE BangPatterns #-}

module Main where

import Data.Eq ((==))
import Control.Monad ((>>=))
import Prelude (fromInteger)

import Data.Function (($))
import Control.Monad (Monad(return))
import Prelude (Num((-)), seq)

import GHC.Types.Unique.Supply
import GHC.Types.Unique
import Data.Word

-- Generate a lot of uniques
main = do
    us <- mkSplitUniqSupply TvNSTag
    seq (churn us 10000000) (return ())

churn :: UniqSupply -> Word64 -> Word64
churn !us 0 = getKey $ uniqFromSupply us
churn us n =
  let (!_x,!us') = takeUniqFromSupply us
  in churn us' (n-1)
