module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.List (foldr, (++), (!!))
import Data.Function (($))
import Data.Int (Int)
import Data.String (String)
import System.IO (print)
import Prelude (undefined)

wrap x = [x]!!0

f :: [Int] -> a
f a = foldr (\b -> \c -> c) (undefined ()) (a ++ a) 0

main = do
  print $ (f [] :: String)
  print $ wrap $ (f [] :: Int)
  print $ wrap $ (f [] :: (Int, Int, Int, Int))
