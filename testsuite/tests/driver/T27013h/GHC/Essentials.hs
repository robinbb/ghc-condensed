
-- Check we get a reasonable error when defining a custom GHC.Essentials
-- that does not define everything we need.
module GHC.Essentials where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

data Q = Q1 | Q2
