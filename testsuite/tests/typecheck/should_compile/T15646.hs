module T15646 where

import Data.Eq ((==))
import Prelude (fromInteger, fromRational, negate)

import Data.Int (Int)

f = 1e123456789

g 1e123456789 = 1 :: Int
g 2e123456789 = 2
g (-2e123456789) = 3
