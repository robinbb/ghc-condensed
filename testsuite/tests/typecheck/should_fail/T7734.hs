
module T7734 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

x `f` _y = x x
(&) x _y = x x
