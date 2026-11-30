{-# LANGUAGE RecordWildCards #-}

module Interval where

-- | A half-open interval.
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

data Interval
  = Interval { iLower, iUpper :: !Double }

inInterval :: Interval -> Double -> Bool
inInterval (Interval{..}) a = a >= iLower && a < iUpper

