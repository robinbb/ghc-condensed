module T9580 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Int (Int)
import Prelude (Double)

import T9580a
import Data.Coerce

foo :: Dimensional Int Double -> Double
foo x = coerce x
