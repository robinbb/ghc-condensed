-- #2409

module ShouldCompile where

 import Data.Bool (Bool(False), otherwise)
 import Data.Int (Int)
 import Prelude (error, seq, undefined)

 f :: Int -> Int
 f _ | () `seq` False = undefined
     | otherwise = error "XXX"

 g :: Int -> Int
 g _ | () `seq` False = undefined
     | otherwise = error "XXX"
