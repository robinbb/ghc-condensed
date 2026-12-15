module Main where

import Data.Eq ((==))
import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.Bool (Bool(False, True))
import Data.Word (Word)
import System.IO (print, putStrLn)
import Prelude (Num((+)))
import Prelude (Bounded(maxBound))

f :: Word -> Bool
f n = case n+1 of
       0 -> True
       _ -> False
{-# NOINLINE f #-}

main = do
   putStrLn "Word: wrap (0-1)"
   print (f maxBound)
