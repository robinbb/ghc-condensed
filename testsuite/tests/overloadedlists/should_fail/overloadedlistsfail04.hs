{-# LANGUAGE OverloadedLists #-}

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import GHC.IsList (fromList, fromListN, toList)
import Prelude (fromInteger, fromRational, negate)
import Data.String (String)
import System.IO (print)
main = print (["a".."b"] :: [String])
