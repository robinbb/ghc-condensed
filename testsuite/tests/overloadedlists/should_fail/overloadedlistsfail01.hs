{-# LANGUAGE OverloadedLists #-}

-- This will fail because there is no type defaulting implemented as of yet.

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import GHC.IsList (fromList, fromListN, toList)
import Prelude (fromInteger, fromRational, negate)
import System.IO (print)
main = print [1]
