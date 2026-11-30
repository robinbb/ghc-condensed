module Main where

import Prelude (fromInteger)

import Data.Function (id, ($))
import System.IO (print)
import Prelude (Num((+)), seq, undefined)

main = do { let a = \x -> seq undefined (+1)
          ; print $ (a `seq` a [] `seq` id) [0] }
