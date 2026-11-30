{-# LANGUAGE OverloadedLists #-}

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import GHC.IsList (fromList, fromListN, toList)
import Prelude (fromInteger, fromRational, negate)
import Data.List (length)
import Data.Char (Char)
import System.IO (print)
main = print (length (['a',"b"] :: [Char]))
