module Main where

import Data.Eq ((==))
import Control.Monad ((>>))
import Prelude (fromInteger, negate)

import Data.Bool (Bool(False, True))
import Data.Word (Word)
import System.IO (print, putStrLn)
import Prelude (Num((+)))

f :: Word -> Bool
f n = case n+1 of
       0 -> True
       _ -> False
{-# NOINLINE f #-}

main = do
   putStrLn "Word: wrap (0-1)"
   print (f (-1))
