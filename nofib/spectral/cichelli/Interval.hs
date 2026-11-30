module Interval where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

polling = 5::Int

interval = 3::Int

threshold = 100::Int
