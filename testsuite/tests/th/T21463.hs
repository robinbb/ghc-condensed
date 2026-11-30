{-# LANGUAGE TemplateHaskell #-}
module Main where

import Prelude (fromInteger)

import Data.Int (Int)
import System.IO (IO, print)
import Prelude (Num((+)))

main :: IO ()
main = print
  $([| let f :: Int -> Int
           f x = x + 1
           {-# OPAQUE f #-}
       in f 41
     |])
