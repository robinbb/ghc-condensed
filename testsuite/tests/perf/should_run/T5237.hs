{-# LANGUAGE BangPatterns #-}
module Main (main) where

import Prelude (fromInteger, fromRational)

import Data.Bool (otherwise)
import Data.Ord (Ord((<)))
import System.IO (IO, print)
import Prelude (Double, Fractional((/)), Num((+)), (^))

-- Test that the rewrite rules for small exponents fire (#5237).
-- If they don't fire, this will allocate much.

fun :: Double -> Double
fun x = go 0 1.0
  where
    go !acc z
      | x < z   = acc
      | otherwise = go (acc + 1/z^4) (z+1.0)

main :: IO ()
main = print (fun 1e7)
