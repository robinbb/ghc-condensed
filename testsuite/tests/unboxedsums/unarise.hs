{-# LANGUAGE UnboxedTuples #-}

module Main where

import Data.List ((++))
import Data.String (String)
import System.IO (IO, putStrLn)

{-# NOINLINE f1 #-}
f1 :: (# #) -> (# #) -> String
f1 (# #) (# #) = "o"

{-# NOINLINE f2 #-}
f2 :: (# (# #), (# #) #) -> String
f2 (# (# #), (# #) #) = "k"

main :: IO ()
main = do
    let t = (# (# #), (# #) #)
    case t of
      (# t1, t2 #) -> putStrLn (f1 t1 t2 ++ f2 t)
