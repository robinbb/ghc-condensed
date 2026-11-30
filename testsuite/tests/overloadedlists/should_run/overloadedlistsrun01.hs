{-# LANGUAGE OverloadedLists #-}

import Control.Monad ((>>))
import GHC.IsList (fromList, fromListN)
import Prelude (fromInteger)
import Data.List (take)
import Data.Char (Char)
import Data.Int (Int)
import System.IO (print)
main = do print ([] :: [Int])
          print ([1,2,3] :: [Int])
          print ((take 10 [1..]) :: [Int])
          print (['a'..'e'] :: [Char])
