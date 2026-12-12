{-# LANGUAGE MagicHash #-}
import Prelude (fromInteger, maybe)
import Data.List (concatMap, length)
import System.IO (print)
import System.Mem
import GHC.Base
import qualified Data.List.NonEmpty as NE

main = do
  let list = concatMap buildThunk [0..10000]
  length list `seq` performGC
  print $ maybe (error "last: empty list") NE.last (NE.nonEmpty list)

buildThunk :: Int -> [Int]
buildThunk (I# k) = [f k]

f :: Int# -> Int
f x = I# x
