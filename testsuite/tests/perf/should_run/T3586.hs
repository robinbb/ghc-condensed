{-# LANGUAGE BangPatterns #-}
{-# OPTIONS -optc-O3 -fexcess-precision #-}

import Control.Monad ((>>=), (>>))
import Prelude (fromInteger, fromRational)
import Data.Bool (otherwise)
import Data.Function (($))
import Control.Monad (Monad(return))
import Data.Ord (Ord((<)))
import Data.Int (Int)
import System.IO (print)
import Prelude (Double, Num((+), (-)))
import Control.Monad.ST
import Data.Array.ST
import Data.Array.Base

main = print $ runST
          (do arr <- newArray (1,2000000) 137.0 :: ST s (STUArray s Int Double)
              go arr 2000000 0.0 )


go :: STUArray s Int Double -> Int -> Double -> ST s Double
go !a i !acc
    | i < 1     = return acc
    | otherwise = do
         -- unsafeRead/unsafeWrite use 0-based index
         b <- unsafeRead a (i-1)
         unsafeWrite a (i-1) (b+3.0)
         c <- unsafeRead a (i-1)
         go a (i-1) (c+acc)
