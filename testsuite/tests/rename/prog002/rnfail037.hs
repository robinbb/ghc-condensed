-- !!! Checking that you can hide a constructor
module ShouldCompile where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Rn037Help hiding( C )
        -- C is the constructor, but we should
        -- still be able to hide it

f x = Rn037Help.C
