module T9030 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool)
import Prelude (Integral, (^))

bad :: Bool
bad = ()

square :: Integral i => i -> i
square x = x^2
