-- !!! deriving Ord without deriving Eq
--
module ShouldFail where

import Data.Ord (Ord)
import Data.Int (Int)
import Prelude (Double)

data Foo a b
  = C1 a Int
  | C2 b Double
  deriving Ord

