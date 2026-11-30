module HamletTestTypes where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool)
import Data.Int (Int)

-- This record is defined outside of the HamletTest module
-- because record wildcards use 'reify' and reify doesn't
-- see types defined in the local module.

data ARecord = ARecord { field1 :: Int, field2 :: Bool }
