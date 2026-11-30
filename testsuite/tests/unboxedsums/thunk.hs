{-# LANGUAGE UnboxedTuples #-}

import Prelude (fromInteger)
import Data.List (sum, take)
import Data.Int (Int)
import System.IO (IO, print)
{-# NOINLINE f #-}
f :: (# #) -> [Int]
f (# #) = [ 1 .. ]

main :: IO ()
main = print (sum (take 10 (f (# #))))
